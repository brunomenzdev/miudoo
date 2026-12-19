record SubmitHistory(string Family, string Child, string Epoch, string Operation, EventInput[] Events, bool Confirmed);
record DecideHistory(string Family, string Child, string Epoch, string Operation, string Request, int Revision, string[] Include, bool Confirmed);
record HistoryRequest(string Id, string Family, string Child, string Author, string Epoch, EntryRecord[] Entries, DateTimeOffset Created);

sealed partial class FamilyService
{
    object Propose(Store s, string actor, SubmitHistory r)
    {
        var f = Family.Load(s, r.Family, actor);
        var child = f.Child(actor, r.Child);
        if (!r.Confirmed || f.Held || f.Access(actor).Epoch != r.Epoch) throw new Denied();
        if (r.Events is not { Length: > 0 } || r.Events.Any(e => e == null) || r.Events.Select(e => e.Intent).Distinct().Count() != r.Events.Length)
            throw new Denied(400);
        if (Repeated(s, actor, r.Operation, r)) return new { submitted = true };
        if (s.All<HistoryRequest>().Any(p => p.Author == actor && p.Child == r.Child && p.Epoch == r.Epoch))
            throw new Denied(409, "pending");
        var entries = r.Events.Where(e => !child.Events.ContainsKey(e.Intent) &&
            s.Get<DeletedEvent>(f.Id + child.Id + Operation(e.Intent)) == null).Select(e => Record(e, actor, true)).ToArray();
        if (entries.Length == 0) throw new Denied(409, "already");
        var request = new HistoryRequest(Identity.Id(), f.Id, child.Id, actor, r.Epoch, entries, DateTimeOffset.UtcNow);
        s.Put(request.Id, request);
        return new { submitted = true };
    }

    static bool Visible(HistoryRequest request, Family f) =>
        request.Family == f.Id && f.Members.TryGetValue(request.Author, out var grant) && grant.Epoch == request.Epoch &&
        grant.Allows(request.Child) && f.Children.ContainsKey(request.Child);

    public static object[] Requests(Store s, Family f, string actor)
    {
        var grant = f.Access(actor);
        return s.All<HistoryRequest>().Where(p => Visible(p, f) && (grant.Admin || p.Author == actor))
            .Select(p => (object)new
            {
                p.Id,
                p.Child,
                author = s.Get<Adult>(p.Author)?.Name,
                mine = p.Author == actor,
                events = p.Entries.Select(e => new
                {
                    e.Title,
                    e.Data.Day,
                    e.Data.Intent,
                    possible = f.Children[p.Child].Events.Values.Any(existing =>
                        existing.Data.Activity == e.Data.Activity && existing.Data.Day == e.Data.Day)
                }).ToArray()
            }).ToArray();
    }

    static object Decide(Store s, string actor, DecideHistory r)
    {
        var f = Family.Load(s, r.Family, actor);
        f.RequireAdmin(actor);
        var child = f.Child(actor, r.Child);
        if (!r.Confirmed || f.Access(actor).Epoch != r.Epoch || r.Include == null) throw new Denied();
        if (Repeated(s, actor, r.Operation, r)) return new { reviewed = true };
        var p = s.Get<HistoryRequest>(Operation(r.Request)) ?? throw new Denied(409, "removed");
        if (!Visible(p, f) || p.Child != child.Id) throw new Denied();
        if (r.Revision != f.Revision) throw new Denied(409, "conflict");
        if (r.Include.Distinct().Count() != r.Include.Length) throw new Denied(400);
        foreach (var id in r.Include)
        {
            var e = p.Entries.SingleOrDefault(row => row.Data.Intent == id) ?? throw new Denied(400);
            if (child.Events.ContainsKey(id) || s.Get<DeletedEvent>(f.Id + child.Id + id) != null) throw new Denied(409, "conflict");
            child.Events.Add(id, e);
        }
        s.Remove<HistoryRequest>(p.Id);
        f.Save(s);
        return new { reviewed = true };
    }
}
