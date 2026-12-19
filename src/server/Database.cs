using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.Data.Sqlite;

// Only synthetic data in a dedicated local database. The encrypted row format
// binds the type and key, so swapping ciphertext between rows fails closed.
sealed class Database
{
    readonly string connectionString;
    readonly IDataProtectionProvider protection;

    public Database(string directory)
    {
        if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException("Windows test environment required");
        SQLitePCL.raw.SetProvider(new SQLitePCL.SQLite3Provider_winsqlite3());
        var keys = Directory.CreateDirectory(Path.Combine(directory, "keys"));
        protection = DataProtectionProvider.Create(keys, b =>
        {
            if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException();
            b.SetApplicationName("Miudoo.Astra").ProtectKeysWithDpapi();
        });
        var path = Path.Combine(directory, "synthetic.sqlite");
        var fresh = !File.Exists(path);
        connectionString = new SqliteConnectionStringBuilder
        {
            DataSource = path,
            Mode = fresh ? SqliteOpenMode.ReadWriteCreate : SqliteOpenMode.ReadWrite,
            ForeignKeys = true
        }.ToString();
        using var db = new SqliteConnection(connectionString);
        db.Open();
        using var tx = db.BeginTransaction();
        using var cmd = db.CreateCommand();
        cmd.Transaction = tx;
        if (fresh)
        {
            cmd.CommandText = """
                PRAGMA application_id = 1296647492;
                CREATE TABLE records (
                    kind TEXT NOT NULL,
                    id TEXT NOT NULL,
                    body BLOB NOT NULL CHECK(length(body)>0),
                    PRIMARY KEY (kind, id)
                ) WITHOUT ROWID;
                PRAGMA user_version = 1;
                """;
            cmd.ExecuteNonQuery();
        }
        cmd.CommandText = "PRAGMA application_id";
        if ((long)cmd.ExecuteScalar()! != 1296647492) throw new InvalidDataException("Unrecognized database");
        cmd.CommandText = "PRAGMA user_version";
        if ((long)cmd.ExecuteScalar()! != 1) throw new InvalidDataException("Unsupported version");
        tx.Commit();
    }

    public T Run<T>(Func<Store, T> operation)
    {
        using var db = new SqliteConnection(connectionString);
        db.Open();
        using var tx = db.BeginTransaction(deferred: false);
        var result = operation(new Store(db, tx, protection));
        tx.Commit();
        return result;
    }
}

sealed class Store(SqliteConnection db, SqliteTransaction tx, IDataProtectionProvider protection)
{
    static string Digest(string id) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(id)));
    IDataProtector Protector<T>(string digest) => protection.CreateProtector("v1", typeof(T).Name, digest);
    SqliteCommand Command<T>(string sql, string? digest = null)
    {
        var cmd = db.CreateCommand();
        cmd.Transaction = tx;
        cmd.CommandText = sql;
        cmd.Parameters.AddWithValue("$kind", typeof(T).Name);
        if (digest != null) cmd.Parameters.AddWithValue("$id", digest);
        return cmd;
    }

    public T? Get<T>(string id) where T : class
    {
        var digest = Digest(id);
        using var cmd = Command<T>("SELECT body FROM records WHERE kind=$kind AND id=$id", digest);
        return cmd.ExecuteScalar() is byte[] bytes ? JsonSerializer.Deserialize<T>(Protector<T>(digest).Unprotect(bytes)) : null;
    }

    public List<T> All<T>()
    {
        using var cmd = Command<T>("SELECT id,body FROM records WHERE kind=$kind");
        using var reader = cmd.ExecuteReader();
        var rows = new List<T>();
        while (reader.Read())
            rows.Add(JsonSerializer.Deserialize<T>(Protector<T>(reader.GetString(0)).Unprotect((byte[])reader[1]))!);
        return rows;
    }

    public void Put<T>(string id, T value)
    {
        var digest = Digest(id);
        using var cmd = Command<T>("INSERT INTO records VALUES ($kind,$id,$body) ON CONFLICT(kind,id) DO UPDATE SET body=excluded.body", digest);
        cmd.Parameters.AddWithValue("$body", Protector<T>(digest).Protect(JsonSerializer.SerializeToUtf8Bytes(value)));
        cmd.ExecuteNonQuery();
    }

    public void Remove<T>(string id)
    {
        using var cmd = Command<T>("DELETE FROM records WHERE kind=$kind AND id=$id", Digest(id));
        cmd.ExecuteNonQuery();
    }

    public void RemoveWhere<T>(Func<T, bool> predicate)
    {
        var matches = new List<string>();
        using (var cmd = Command<T>("SELECT id,body FROM records WHERE kind=$kind"))
        using (var reader = cmd.ExecuteReader())
        {
            while (reader.Read())
            {
                var digest = reader.GetString(0);
                var value = JsonSerializer.Deserialize<T>(Protector<T>(digest).Unprotect((byte[])reader[1]))!;
                if (predicate(value)) matches.Add(digest);
            }
        }
        foreach (var digest in matches)
        {
            using var cmd = Command<T>("DELETE FROM records WHERE kind=$kind AND id=$id", digest);
            cmd.ExecuteNonQuery();
        }
    }
}
