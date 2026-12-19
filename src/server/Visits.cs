using System.Text.Json.Nodes;

record VisitMoment(int? Minutes, string? Routine, bool NoMaterials, bool Ready, bool Simpler, bool Variety, bool Deferred, int[] Discarded,
    [property: System.Text.Json.Serialization.JsonIgnore(Condition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingDefault)] bool HasMaterials = false);
record VisitState(DateTimeOffset Day, int? Shown, int? Previous, string Prompt, string? Answer, VisitMoment Moment, VisitMoment? Undo, int? UndoId);
record VisitUpdate(string Family, string Child, string Epoch, string Operation, int Revision, VisitState Value);
record PrivateVisit(string Owner, string Family, string Child, string Epoch, int Revision, VisitState Value, DateTimeOffset At);

sealed partial class FamilyService
{
    static bool ValidItem(int? id) => id is null or >= 100 and <= 131;

    object Visit(Store s, string actor, VisitUpdate r)
    {
        var f = Family.Load(s, r.Family, actor);
        var child = f.Child(actor, r.Child);
        if (f.Access(actor).Epoch != r.Epoch) throw new Denied();
        var v = r.Value ?? throw new Denied(400);
        var now = DateTimeOffset.UtcNow;
        if (v.Day.Offset != TimeSpan.Zero || v.Day.TimeOfDay != TimeSpan.Zero || v.Day > now.AddHours(14) || v.Day <= now.AddDays(-90) ||
            !ValidItem(v.Shown) || !ValidItem(v.Previous) || !ValidItem(v.UndoId) ||
            v.Prompt is not ("none" or "yesterday" or "planning") ||
            v.Answer is not (null or "completed" or "declined" or "skipped" or "continued" or "reviewed" or "replanned") ||
            v.Moment == null) throw new Denied(400);
        var names = JsonNode.Parse(catalog.Read())!["entries"]!.AsArray().Select(e => e!["routine"]!.ToString()).ToHashSet();
        foreach (var m in new[] { v.Moment, v.Undo })
        {
            if (m != null && (m.Minutes is not (null or 0 or 1 or 5 or 10 or 15 or 30) ||
               !string.IsNullOrEmpty(m.Routine) && !names.Contains(m.Routine) ||
               m.Discarded == null || m.Discarded.Length > 128 || m.Discarded.Any(x => !ValidItem(x)))) throw new Denied(400);
        }
        var key = actor + child.Id;
        var last = FindVisit(s, actor, child.Id, r.Epoch);
        if (Repeated(s, actor, r.Operation, r)) return new { applied = true };
        if ((last?.Revision ?? 0) != r.Revision) throw new Denied(409, "visit");
        s.Put(key, new PrivateVisit(actor, f.Id, r.Child, r.Epoch, r.Revision + 1, v, now));
        return new { applied = true };
    }
    public static PrivateVisit? FindVisit(Store s, string actor, string child, string epoch)
    {
        var visit = s.Get<PrivateVisit>(actor + child);
        return visit?.Epoch == epoch && visit.At.AddDays(90) > DateTimeOffset.UtcNow ? visit : null;
    }
}
