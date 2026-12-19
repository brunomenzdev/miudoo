record ReminderStage(string Family, DateTimeOffset Activity, string Stage, DateTimeOffset Sent);
record FamilyCopy(Family Data, DateTimeOffset Created);
record ActiveRevision(int Revision, DateTimeOffset Activity);
record Conservation(string Family, DateTimeOffset Until);

static class Retention
{
    // Recovery is limited to a missing primary row. Never import a stale grant,
    // replace a later revision or restore a family without a live marker.
    public static void Persist(Store store, Family f, DateTimeOffset? created = null)
    {
        store.Put(f.Id, f);
        store.Put(f.Id, new ActiveRevision(f.Revision, f.Active));
        store.Put(f.Id, new FamilyCopy(f, created ?? DateTimeOffset.UtcNow));
        store.Remove<ReminderStage>(f.Id);
    }

    public static bool Recover(Store store, string id, DateTimeOffset now)
    {
        var copy = store.Get<FamilyCopy>(id);
        var marker = store.Get<ActiveRevision>(id);
        if (copy == null || marker == null || copy.Data.Id != id || copy.Created > now || copy.Created.AddDays(90) <= now ||
            marker.Revision != copy.Data.Revision || marker.Activity != copy.Data.Active || store.Get<Family>(id) != null)
            return false;
        store.Put(id, copy.Data);
        return true;
    }

    public static void Continue(Store store, Family f, DateTimeOffset now)
    {
        if (now < f.Active) return;
        Persist(store, f with { Active = now }, now);
    }

    public static void Sweep(Store store, DateTimeOffset now, Func<Family, bool> subscribed)
    {
        store.RemoveWhere<ExportPermit>(p => now >= p.Created.AddHours(24));
        store.RemoveWhere<Notice>(n => now >= n.Created.AddDays(30));
        store.RemoveWhere<FamilyCopy>(p => now >= p.Created.AddDays(90));
        store.RemoveWhere<PrivateVisit>(p => now >= p.At.AddDays(90));
        store.RemoveWhere<AccessAudit>(p => now >= p.At.AddMonths(12));
        store.RemoveWhere<Challenge>(p => now >= p.Issued.AddMinutes(10));
        store.RemoveWhere<Session>(p => now >= p.Expires);
        store.RemoveWhere<Ticket>(p => p.Closed != null && now >= p.Closed.Value.AddDays(90));
        store.RemoveWhere<Conservation>(p => now >= p.Until);
        foreach (var f in store.All<Family>())
        {
            var expired = f.Invites.Values.Where(i => i.Expires <= now).ToList();
            foreach (var i in expired) f.Invites.Remove(i.Id);
            if (expired.Count > 0)
            {
                store.Put(f.Id, f);
                store.Remove<FamilyCopy>(f.Id);
            }
            var start = f.Active.AddMonths(24);
            if (now < start) continue;
            var notice = store.Get<ReminderStage>(f.Id);
            if (notice == null || notice.Activity != f.Active)
            {
                store.Put(f.Id, new ReminderStage(f.Id, f.Active, "first", now));
                continue;
            }
            if (now < notice.Sent.AddDays(30)) continue;
            if (notice.Stage == "first")
            {
                store.Put(f.Id, notice with { Stage = "last" });
                continue;
            }
            if (now < notice.Sent.AddDays(60)) continue;
            if (f.Held || subscribed(f) || store.Get<Conservation>(f.Id) != null)
            {
                store.Put(f.Id, notice with { Stage = "review" });
                continue;
            }
            Governance.Close(store, f);
        }
    }

    public static void Map(WebApplication app, Database db)
    {
        app.MapPost("/v1/open", (HttpRequest http, FamilyRef r) => db.Run(store =>
        {
            var actor = Identity.Authenticate(store, http).Owner;
            var family = Family.Load(store, r.Family, actor);
            Continue(store, family, DateTimeOffset.UtcNow);
            return Results.Ok(new { active = true });
        }));
    }
}
