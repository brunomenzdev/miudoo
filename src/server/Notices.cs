record Notice(string Id, string Owner, string Kind, DateTimeOffset Created, string? Family, string? Epoch, bool Read = false);
record OpenNotice(string Id);

static class Notices
{
    public static void Send(Store s, string actor, string kind, Family? family = null)
    {
        if (s.Get<Adult>(actor) == null) return;
        var id = Identity.Id();
        s.Put(id, new Notice(id, actor, kind, DateTimeOffset.UtcNow, family?.Id, family?.Access(actor).Epoch));
    }

    static bool Visible(Store s, string actor, Notice n) =>
        n.Owner == actor && n.Created.AddDays(30) > DateTimeOffset.UtcNow &&
        (n.Family == null || s.Get<Family>(n.Family)?.Members.GetValueOrDefault(actor)?.Epoch == n.Epoch);

    public static void Map(WebApplication app, Database db)
    {
        app.MapPost("/v1/notices", (HttpRequest http, Empty _) => db.Run(s =>
        {
            var actor = Identity.Authenticate(s, http).Owner;
            var items = s.All<Notice>().Where(n => Visible(s, actor, n))
                .OrderBy(n => n.Read).ThenByDescending(n => n.Created)
                .Select(n => new { n.Id, n.Created, n.Kind, n.Read }).ToArray();
            return Results.Ok(new { items });
        }));
        app.MapPost("/v1/notice", (HttpRequest http, OpenNotice request) => db.Run(s =>
        {
            var actor = Identity.Authenticate(s, http).Owner;
            var item = s.Get<Notice>(FamilyService.Operation(request.Id));
            if (item == null || !Visible(s, actor, item)) throw new Denied();
            if (!item.Read) s.Put(item.Id, item with { Read = true });
            return Results.Ok(new { item.Kind, item.Family });
        }));
    }
}
