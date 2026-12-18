using System.Text.Json.Nodes;

// A structural rehearsal only. Neither this gate nor the draft seed authorizes sales.
static class CommercialGate
{
    public static bool Simulated(string raw)
    {
        var data = JsonNode.Parse(raw)!;
        if (data["mode"]!.GetValue<string>() != "synthetic") return false;
        var rows = data["entries"]!.AsArray().Where(e => e!["state"]!.ToString() is "draft" or "ready")
            .Where(e => e!["discipline"]!.ToString() == "english").Select(e => e!).ToList();
        foreach (var phase in new[] { "6-11", "12-23", "24-35", "36-47" })
        {
            var batch = rows.Where(e => e["phaseKey"]!.ToString() == phase).ToList();
            var free = batch.Where(e => e["access"]!.ToString() == "free").ToList();
            var paid = batch.Where(e => e["access"]!.ToString() == "subscription").ToList();
            if (!Complete(free) || !Complete(paid) || free[0]["journey"]!.ToString() == paid[0]["journey"]!.ToString() ||
                paid.All(p => free.Any(f => f["goal"]!.ToString() == p["goal"]!.ToString()))) return false;
        }
        return true;
    }

    static bool Complete(List<JsonNode> entries)
    {
        if (entries.Count < 4 || entries.Select(e => e["journey"]!.ToString()).Distinct().Count() != 1) return false;
        var routines = new HashSet<string>();
        foreach (var chapter in new[] { 0, 1 })
        {
            var group = entries.Where(e => e["chapter"]!.GetValue<int>() == chapter).ToList();
            if (group.Count < 2 || group.Select(e => e["group"]!.ToString()).Distinct().Count() != 1 ||
                group.Select(e => e["routine"]!.ToString()).Distinct().Count() != 1 ||
                !routines.Add(group[0]["routine"]!.ToString()) ||
                !group.Any(e => e["minutes"]!.GetValue<int>() <= 5 && e["materials"]!.ToString() == "Sem materiais") ||
                group.Select(e => e["minutes"]!.GetValue<int>()).Distinct().Count() < 2 ||
                !group.All(e => group.Any(p => p != e && e["equivalents"]!.AsArray().Any(id => id!.ToString() == p["id"]!.ToString()))))
                return false;
        }
        return true;
    }
}
