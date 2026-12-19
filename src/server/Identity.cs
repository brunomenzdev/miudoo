using System.Security.Cryptography;
using System.Text.RegularExpressions;

record Adult(string Id, string Email, string Name, DateTimeOffset Declared);
record Challenge(string Pin, DateTimeOffset Issued, int Attempts);
record Session(string Id, string Owner, DateTimeOffset Issued, DateTimeOffset Expires);
record RequestCode(string Email);
record Verify(string Email, string Code, bool Adult, bool Authority, string? Name);
record EndSession(string Id);
record Empty();
sealed class Denied(int status = 403, string reason = "forbidden") : Exception
{
    public int Status => status;
    public string Reason => reason;
}

static class Identity
{
    public static string Id() => Guid.NewGuid().ToString("N");
    public static string Address(string? email)
    {
        var normalized = email?.Trim().ToLowerInvariant() ?? "";
        if (!Regex.IsMatch(normalized, @"^[a-z0-9][a-z0-9._-]{0,47}@example\.test$"))
            throw new Denied(400, "address");
        return normalized;
    }

    public static string Label(string? text)
    {
        if (string.IsNullOrWhiteSpace(text) || text.Length > 48 || text.Any(char.IsControl))
            throw new Denied(400, "name");
        return text.Trim();
    }

    public static Session Authenticate(Store store, HttpRequest http)
    {
        var header = http.Headers.Authorization.ToString();
        if (!header.StartsWith("Bearer ", StringComparison.Ordinal) || header.Length != 71)
            throw new Denied(401);
        var session = store.Get<Session>(header[7..]);
        if (session == null || session.Expires <= DateTimeOffset.UtcNow || store.Get<Adult>(session.Owner) == null)
            throw new Denied(401);
        return session;
    }

    public static bool Consume(Store store, string email, string code)
    {
        var now = DateTimeOffset.UtcNow;
        var challenge = store.Get<Challenge>(email);
        if (challenge == null || challenge.Issued > now || now >= challenge.Issued.AddMinutes(10) || challenge.Attempts >= 5)
            return false;
        if (challenge.Pin != code)
        {
            store.Put(email, challenge with { Attempts = challenge.Attempts + 1 });
            return false;
        }
        store.Remove<Challenge>(email);
        return true;
    }

    public static void Map(WebApplication app, Database database)
    {
        app.MapPost("/v1/code", (RequestCode input) => database.Run<IResult>(store =>
        {
            var email = Address(input.Email);
            var now = DateTimeOffset.UtcNow;
            var old = store.Get<Challenge>(email);
            if (old != null && now < old.Issued.AddSeconds(30)) return Results.StatusCode(429);
            var pin = RandomNumberGenerator.GetInt32(1_000_000).ToString("D6");
            store.Put(email, new Challenge(pin, now, 0));
            return Results.Ok(new { expiresIn = 600 });
        }));
        app.MapPost("/v1/login", (Verify input) => database.Run<IResult>(store =>
        {
            var email = Address(input.Email);
            if (!input.Adult || !input.Authority) throw new Denied(400, "declarations");
            var now = DateTimeOffset.UtcNow;
            if (!Consume(store, email, input.Code)) return Results.Unauthorized();
            var user = store.All<Adult>().SingleOrDefault(a => a.Email == email);
            user ??= new Adult(Id(), email, string.IsNullOrWhiteSpace(input.Name) ? "Adulto" : Label(input.Name), now);
            store.Put(user.Id, user);
            var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
            var session = new Session(Id(), user.Id, now, now.AddDays(30));
            store.Put(token, session);
            Notices.Send(store, user.Id, "login");
            return Results.Ok(new { token, user.Id, user.Name, session = session.Id, session.Expires });
        }));
        app.MapPost("/v1/sessions", (HttpRequest http, Empty _) => database.Run(store =>
        {
            var session = Authenticate(store, http);
            return Results.Ok(new
            {
                sessions = store.All<Session>().Where(s => s.Owner == session.Owner && s.Expires > DateTimeOffset.UtcNow)
                .Select(s => new { s.Id, s.Issued, current = s.Id == session.Id })
            });
        }));
        app.MapPost("/v1/logout", (HttpRequest http, EndSession input) => database.Run(store =>
        {
            var session = Authenticate(store, http);
            store.RemoveWhere<Session>(s => s.Owner == session.Owner && (input.Id == "all" || input.Id == s.Id));
            return Results.Ok(new { closed = true });
        }));
    }

    // Host-only test mailbox. Never expose through HTTP or server logging.
    public static string ReadCode(Database db, string email) => db.Run(store =>
    {
        var code = store.Get<Challenge>(Address(email));
        return code != null && code.Attempts < 5 && DateTimeOffset.UtcNow < code.Issued.AddMinutes(10) ? code.Pin : "";
    });
}
