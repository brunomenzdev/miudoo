using System.Text.Json.Nodes;

// Only a local process can edit the synthetic catalog. No HTTP admin routes.
sealed class DemoCatalog(string seed, string directory)
{
    private readonly string path = Path.Combine(directory, "catalog.json");

    public string Read() => File.ReadAllText(File.Exists(path) ? path : seed);

    public void Edit(string[] args)
    {
        if (args.Length < 2 || !int.TryParse(args[1], out var id) || id is < 100 or > 131)
            throw new ArgumentException("Use suspend|withdraw|restore ID or edit ID NAME");
        using var writer = File.Open(path + ".lock", FileMode.OpenOrCreate, FileAccess.Write, FileShare.None);
        var data = JsonNode.Parse(Read())!;
        var entry = data["entries"]!.AsArray().Single(row => row!["id"]!.GetValue<int>() == id)!;
        switch (args[0])
        {
            case "suspend": entry["state"] = "suspended"; break;
            case "withdraw": entry["state"] = "withdrawn"; break;
            case "restore": entry["state"] = "draft"; break;
            case "edit" when args.Length == 3 && !string.IsNullOrWhiteSpace(args[2]):
                entry["name"] = args[2].Trim();
                break;
            default: throw new ArgumentException("Unknown catalog operation");
        }
        entry["change"] = "Edição local de teste · " + args[0];
        entry["version"] = checked(entry["version"]!.GetValue<int>() + 1);
        data["version"] = checked(data["version"]!.GetValue<int>() + 1);
        File.WriteAllText(path + ".new", data.ToJsonString());
        File.Move(path + ".new", path, true);
        Console.WriteLine($"Catalog v{data["version"]} · #{id} {entry["state"]}");
    }
}
