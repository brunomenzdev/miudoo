record ProtectedRequest(string Action, string Code, bool Confirmed, string? Family, int? Revision,
    string? Child, string? Member, string[]? Children);
record Approval(string Family, int Revision, string Action, string? Child, string? Member, HashSet<string> Votes);
record AccessAudit(string Family, string Action, DateTimeOffset At);
record Review(string Family, string Ticket, DateTimeOffset Opened);

static class Governance
{
    static void Audit(Store store, string family, string action) =>
        store.Put(Identity.Id(), new AccessAudit(family, action, DateTimeOffset.UtcNow));

    public static void Map(WebApplication app, Database db, Billing billing)
    {
        app.MapPost("/v1/govern", IResult (HttpRequest http, ProtectedRequest r) =>
        {
            if (!r.Confirmed) throw new Denied(400);
            var verified = db.Run(s =>
            {
                var user = s.Get<Adult>(Identity.Authenticate(s, http).Owner)!;
                return Identity.Consume(s, user.Email, r.Code) ? user.Email : null;
            });
            if (verified == null) return Results.BadRequest();
            return db.Run<IResult>(s => Apply(s, Identity.Authenticate(s, http).Owner, verified, r, billing));
        });
    }

    static IResult Apply(Store s, string actor, string verified, ProtectedRequest r, Billing billing)
    {
        var user = s.Get<Adult>(actor)!;
        if (user.Email != verified) throw new Denied();
        // A rejected authorization must still consume a valid challenge. Validate
        // every affected membership before mutating the first one.
        if (r.Action == "account")
        {
            var spaces = s.All<Family>().Where(f => f.Members.ContainsKey(actor)).ToList();
            if (spaces.Any(f => !CanLeave(f, actor))) return Results.Conflict(new { error = "protected" });
            foreach (var space in spaces) Detach(s, space, actor, billing);
            foreach (var space in s.All<Family>())
            {
                var expired = space.Invites.Values.Where(i => i.Email == user.Email).ToList();
                foreach (var i in expired) space.Invites.Remove(i.Id);
                if (expired.Count > 0) Retention.Persist(s, space with { Revision = space.Revision + 1 });
            }
            s.RemoveWhere<Session>(x => x.Owner == actor);
            s.RemoveWhere<Evidence>(x => x.Owner == actor);
            s.RemoveWhere<ExportPermit>(x => x.Owner == actor);
            s.Remove<Schedule>(actor);
            s.RemoveWhere<Notice>(n => n.Owner == actor);
            s.RemoveWhere<PersonalOptions>(p => p.Owner == actor);
            s.RemoveWhere<PrivateVisit>(p => p.Owner == actor);
            s.Remove<Adult>(actor);
            return Results.Ok(new { state = "account" });
        }
        var f = Family.Load(s, r.Family ?? "", actor);
        var grant = f.Access(actor);
        if (r.Revision != f.Revision) return Results.Conflict(new { error = "conflict" });
        if (r.Action == "dispute")
        {
            var review = s.Get<Review>(f.Id);
            if (review == null)
            {
                var key = Identity.Id() + Identity.Id();
                review = new Review(f.Id, key, DateTimeOffset.UtcNow);
                s.Put(f.Id, review);
                s.Put(key, new Ticket(new HelpRequest(key, "protection", null, null), review.Opened, "received"));
                (f with { Held = true }).Save(s);
            }
            return Results.Ok(new { state = "held", receipt = review.Ticket });
        }
        if (f.Held) return Results.Conflict(new { error = "protected" });
        if (r.Action == "leave")
        {
            if (!CanLeave(f, actor)) return Results.Conflict(new { error = "protected" });
            Detach(s, f, actor, billing);
            return Results.Ok(new { state = "left" });
        }
        f.RequireAdmin(actor);
        if (r.Action == "grants")
        {
            var member = r.Member ?? "";
            if (f.Access(member).Admin || r.Children is not { Length: > 0 } ||
                r.Children.Any(id => string.IsNullOrEmpty(id) || !f.Children.ContainsKey(id))) throw new Denied();
            s.RemoveWhere<HistoryRequest>(p => p.Family == f.Id && p.Author == member);
            s.RemoveWhere<PersonalOptions>(p => p.Family == f.Id && p.Owner == member && !r.Children.Contains(p.Child));
            s.RemoveWhere<PrivateVisit>(p => p.Family == f.Id && p.Owner == member && !r.Children.Contains(p.Child));
            f.Members[member] = new Grant(false, r.Children.Distinct().ToArray(), Identity.Id());
            Notices.Send(s, member, "access", f);
            f.Save(s);
            Audit(s, f.Id, r.Action);
            return Results.Ok(new { state = "updated" });
        }
        if (r.Action == "promote")
        {
            var member = r.Member ?? "";
            if (f.Access(member).Admin) throw new Denied();
            s.RemoveWhere<HistoryRequest>(p => p.Family == f.Id && p.Author == member);
            f.Members[member] = new Grant(true, [], Identity.Id());
            Notices.Send(s, member, "access", f);
            f.Save(s);
            Audit(s, f.Id, r.Action);
            return Results.Ok(new { state = "updated" });
        }
        if (r.Action is not ("child" or "family" or "removeAdmin")) throw new Denied(400);
        if (r.Action == "child") f.Child(actor, r.Child ?? "");
        if (r.Action == "removeAdmin" && (!f.Access(r.Member ?? "").Admin || f.Members.Count(m => m.Value.Admin) < 2))
            return Results.Conflict(new { error = "protected" });
        var vote = s.Get<Approval>(f.Id);
        if (vote == null || vote.Revision != f.Revision)
            vote = new Approval(f.Id, f.Revision, r.Action, r.Child, r.Member, []);
        if (vote.Action != r.Action || vote.Child != r.Child || vote.Member != r.Member)
            return Results.Conflict(new { error = "pending" });
        vote.Votes.Add(actor);
        if (f.Members.Any(m => m.Value.Admin && !vote.Votes.Contains(m.Key)))
        {
            s.Put(f.Id, vote);
            return Results.Ok(new { state = "waiting" });
        }
        s.Remove<Approval>(f.Id);
        if (r.Action == "family")
        {
            foreach (var member in f.Members.Keys) billing.Depart(s, f.Id, member);
            Close(s, f);
        }
        else if (r.Action == "removeAdmin") Detach(s, f, r.Member!, billing);
        else
        {
            var id = r.Child!;
            f.Children.Remove(id);
            s.RemoveWhere<HistoryRequest>(p => p.Child == id);
            s.RemoveWhere<PersonalOptions>(p => p.Child == id);
            s.RemoveWhere<PrivateVisit>(p => p.Child == id);
            // Keep the opaque receipt to reject a delayed transfer retry after deletion.
            foreach (var invite in f.Invites.Values.Where(i => i.Children.Contains(id)).ToList())
                f.Invites.Remove(invite.Id);
            foreach (var pair in f.Members.Where(m => !m.Value.Admin && m.Value.Children.Contains(id)).ToList())
            {
                var ids = pair.Value.Children.Where(k => k != id).ToArray();
                if (ids.Length == 0) f.Members.Remove(pair.Key);
                else f.Members[pair.Key] = new Grant(false, ids, Identity.Id());
            }
            f.Save(s);
            Audit(s, f.Id, "child");
        }
        return Results.Ok(new { state = "removed" });
    }

    static bool CanLeave(Family f, string actor) =>
        !f.Held && (!f.Access(actor).Admin || f.Members.Any(m => m.Key != actor && m.Value.Admin));

    public static void Detach(Store s, Family f, string actor, Billing? billing = null)
    {
        billing?.Depart(s, f.Id, actor);
        f.Members.Remove(actor);
        s.RemoveWhere<Notice>(n => n.Owner == actor && n.Family == f.Id);
        s.RemoveWhere<HistoryRequest>(p => p.Family == f.Id && p.Author == actor);
        s.RemoveWhere<PersonalOptions>(p => p.Family == f.Id && p.Owner == actor);
        s.RemoveWhere<PrivateVisit>(p => p.Family == f.Id && p.Owner == actor);
        foreach (var i in f.Invites.Values.Where(i => i.Sender == actor).ToList()) f.Invites.Remove(i.Id);
        foreach (var c in f.Children.Values)
        {
            foreach (var pair in c.Events.Where(p => p.Value.Author == actor).ToList())
            {
                var e = pair.Value;
                c.Events[pair.Key] = e with { Author = "", Data = e.Data with { Assessment = e.Data.Assessment?.Visible(false) } };
            }
        }
        s.RemoveWhere<ExportPermit>(p => p.Family == f.Id && p.Owner == actor);
        f.Save(s);
        Audit(s, f.Id, "detached");
    }

    public static void Close(Store s, Family f)
    {
        // Receipt lookup rechecks the live family and never recreates it.
        s.RemoveWhere<ExportPermit>(r => r.Family == f.Id);
        s.Remove<Approval>(f.Id);
        s.Remove<Family>(f.Id);
        s.RemoveWhere<Notice>(n => n.Family == f.Id);
        s.RemoveWhere<HistoryRequest>(p => p.Family == f.Id);
        s.RemoveWhere<PersonalOptions>(p => p.Family == f.Id);
        s.RemoveWhere<PrivateVisit>(p => p.Family == f.Id);
        s.Remove<FamilyCopy>(f.Id);
        s.Remove<ReminderStage>(f.Id);
        s.Remove<ActiveRevision>(f.Id);
        Audit(s, f.Id, "closed");
    }
}
