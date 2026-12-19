using System.Text.Json.Nodes;

record Grant(bool Admin, string[] Children, string Epoch)
{
    public bool Allows(string child) => Admin || Children.Contains(child);
}
record Rating(int? Score, int? Participation, int? Leading, bool? Useful, bool? Fun)
{
    public Rating? Visible(bool own) => own ? this : Score == null && Participation == null ? null :
        new Rating(Score, Participation, null, null, null);

    public void Validate()
    {
        if (Score is < 1 or > 5 || Participation is < 1 or > 6 || Leading is < 1 or > 5)
            throw new Denied(400);
    }
}
record Goal(DateOnly Week, int Days, int ProtectedDays);
record EventInput(string Intent, int Activity, int Version, DateOnly Day, DateTimeOffset Recorded, bool Variation, Rating? Assessment);
record EntryRecord(EventInput Data, string Author, string Journey, int Chapter, string Group, string Title, int Revision);
record Learner(string Id, string Name, string Phase, string? Birth, Dictionary<string, EntryRecord> Events,
    List<Goal> Goals, int Revision, string[]? Routines = null);
record Invite(string Id, string Email, string Sender, bool Admin, string[] Children, DateTimeOffset Expires);
record Family(string Id, string Name, Dictionary<string, Grant> Members, Dictionary<string, Learner> Children,
    Dictionary<string, Invite> Invites, int Revision, DateTimeOffset Active, bool Held = false, bool NoMaterials = false, int MaterialsRevision = 0)
{
    public bool CanReply(Invite invite, Adult user, DateTimeOffset now) =>
        invite.Email == user.Email && invite.Expires > now &&
        Members.TryGetValue(invite.Sender, out var sender) && sender.Admin &&
        invite.Children.All(Children.ContainsKey) && !Members.ContainsKey(user.Id);

    public Grant Access(string actor)
    {
        if (!Members.TryGetValue(actor, out var grant)) throw new Denied();
        return grant;
    }

    public Learner Child(string actor, string id)
    {
        if (string.IsNullOrEmpty(id) || !Access(actor).Allows(id) || !Children.TryGetValue(id, out var child))
            throw new Denied();
        return child;
    }

    public void RequireAdmin(string actor)
    {
        if (!Access(actor).Admin) throw new Denied();
        if (Held) throw new Denied(409, "protected");
    }

    public void Save(Store store) => Retention.Persist(store, this with { Revision = Revision + 1, Active = DateTimeOffset.UtcNow });

    public static Family Load(Store store, string id, string actor)
    {
        var family = !string.IsNullOrEmpty(id) ? store.Get<Family>(id) : null;
        if (family == null) throw new Denied();
        family.Access(actor);
        return family;
    }

    public object View(Store store, string actor, Billing? billing = null)
    {
        var grant = Access(actor);
        var now = DateTimeOffset.UtcNow;
        var vote = store.Get<Approval>(Id);
        return new
        {
            Id,
            Name,
            Revision,
            grant.Admin,
            grant.Epoch,
            Held,
            NoMaterials,
            MaterialsRevision,
            decision = grant.Admin && vote?.Revision == Revision ?
                new { vote.Action, vote.Child, vote.Member, approved = vote.Votes.Contains(actor) } : null,
            review = Held ? store.Get<Ticket>(store.Get<Review>(Id)!.Ticket)?.State : null,
            requests = FamilyService.Requests(store, this, actor),
            plan = billing?.View(store, this, actor, now),
            personalized = Privacy.Personalized(store, actor),
            inactivity = grant.Admin ? store.Get<ReminderStage>(Id)?.Stage : null,
            validated = now.ToUnixTimeMilliseconds(),
            children = Children.Values.Where(c => grant.Allows(c.Id)).Select(c => new
            {
                c.Id,
                c.Name,
                c.Phase,
                c.Revision,
                birth = grant.Admin ? c.Birth : null,
                c.Goals,
                c.Routines,
                visit = FamilyService.FindVisit(store, actor, c.Id, grant.Epoch)?.Value,
                visitRevision = FamilyService.FindVisit(store, actor, c.Id, grant.Epoch)?.Revision ?? 0,
                options = store.Get<PersonalOptions>(actor + c.Id)?.Value,
                optionsRevision = store.Get<PersonalOptions>(actor + c.Id)?.Revision ?? 0,
                events = c.Events.Values.Select(e => new
                {
                    e.Data.Intent,
                    e.Data.Activity,
                    e.Data.Version,
                    e.Data.Day,
                    e.Data.Recorded,
                    e.Data.Variation,
                    assessment = e.Data.Assessment?.Visible(e.Author == actor),
                    e.Journey,
                    e.Chapter,
                    e.Group,
                    e.Title,
                    e.Revision,
                    mine = e.Author == actor,
                    author = Members.ContainsKey(e.Author) ? store.Get<Adult>(e.Author)?.Name : null
                }).ToArray()
            }).ToArray(),
            members = Members.Where(m => grant.Admin || m.Key == actor).Select(m => new
            {
                id = m.Key,
                mine = m.Key == actor,
                name = store.Get<Adult>(m.Key)?.Name,
                m.Value.Admin,
                m.Value.Children
            }).ToArray(),
            invites = Invites.Values.Where(i => grant.Admin && i.Expires > now)
                .Select(i => new { i.Id, i.Email, i.Admin, i.Children, i.Expires }).ToArray()
        };
    }
}

record FamilyRef(string Family);
record PersonalOptions(string Owner, string Family, string Child, int Revision, Options Value);
record UpdateOptions(string Family, string Epoch, string Child, int Revision, string Operation, Options Value);
record Options(string? Support, int Minutes, bool Reduced, string[] Routines, int[] Suspended, DateTimeOffset? ResetAt);
record LearnerInput(string Name, string Phase, string? Birth, EventInput[] Events, Goal[]? Goals, Options? Options = null);
record CreateFamily(string Intent, string Name, LearnerInput Child, bool Confirmed);
record AddChild(string Intent, string Family, LearnerInput Child, bool Confirmed);
record Receipt(string Family, string Child, string Hash);
record InviteInput(string Family, string Email, bool Admin, string[] Children);
record Reply(string Family, string Invite, bool Accept);
record ManageMember(string Family, string Member);
record WritePractice(string Family, string Epoch, string[] Children, EventInput Event, bool Separate);
record ChangePractice(string Family, string Epoch, string Child, string Intent, int Revision, DateOnly? Day, Rating? Assessment, string Action, string? Operation = null);
record DeletedEvent(string Intent);
record MutationReceipt(string Hash);
record SetTarget(string Family, string Epoch, string Child, int Revision, DateOnly Week, int Days, string Operation);
record UpdateProfile(string Family, string Epoch, string Child, int Revision, string Name, string Phase, string? Birth, string Operation,
    [property: System.Text.Json.Serialization.JsonIgnore(Condition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull)] string[]? Routines = null);
record HomeMaterials(string Family, string Epoch, string Child, int Revision, bool NoMaterials, string Operation);

sealed partial class FamilyService(DemoCatalog catalog, Billing billing)
{
    public static string Operation(string? id) =>
        id is { Length: 32 } && id.All(Uri.IsHexDigit) ? id : throw new Denied(400, "intent");

    private static void CheckDay(DateOnly day)
    {
        if (day == default || day > DateOnly.FromDateTime(DateTime.UtcNow.AddHours(14))) throw new Denied(400, "day");
    }

    private EntryRecord Record(EventInput input, string author, bool migration, bool additional = false)
    {
        Operation(input.Intent);
        CheckDay(input.Day);
        input.Assessment?.Validate();
        var item = JsonNode.Parse(catalog.Read())!["entries"]!.AsArray().SingleOrDefault(row => row!["id"]!.GetValue<int>() == input.Activity);
        if (item == null || input.Version < 1 || item["version"]!.GetValue<int>() < input.Version ||
            input.Recorded == default || input.Recorded > DateTimeOffset.UtcNow.AddMinutes(2)) throw new Denied(400, "event");
        if (item["access"]!.GetValue<string>() != "free" && !additional) throw new Denied();
        if (!migration && (item["state"]!.GetValue<string>() is "withdrawn" or "suspended" ||
            item["version"]!.GetValue<int>() != input.Version)) throw new Denied(409, "catalog");
        return new EntryRecord(input, author, item["journey"]!.GetValue<string>(), item["chapter"]!.GetValue<int>(),
            item["group"]!.GetValue<string>(), item["name"]!.GetValue<string>(), 1);
    }

    private void Validate(Options? options)
    {
        if (options == null || options.Support is not (null or "direct" or "steps" or "expressions") ||
           options.Minutes is not (0 or 5 or 10 or 15 or 30) || options.Routines == null || options.Suspended == null ||
           options.Suspended.Any(id => id is < 100 or > 131) || options.ResetAt > DateTimeOffset.UtcNow.AddMinutes(2)) throw new Denied(400);
        ValidateRoutines(options.Routines);
    }

    private void ValidateRoutines(string[] routines)
    {
        var names = JsonNode.Parse(catalog.Read())!["entries"]!.AsArray().Select(e => e!["routine"]!.ToString()).ToHashSet();
        if (routines.Distinct().Count() != routines.Length || routines.Any(name => !names.Contains(name))) throw new Denied(400);
    }

    private Learner Import(LearnerInput input, string owner)
    {
        if (input == null || input.Events == null || input.Phase is not ("6-11" or "12-23" or "24-35" or "36-47" or "outside"))
            throw new Denied(400);
        if (input.Birth != null && (!DateTime.TryParseExact("01/" + input.Birth, "dd/MM/yyyy",
            System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out var month)
            || month > DateTime.UtcNow.AddHours(14))) throw new Denied(400);
        var events = new Dictionary<string, EntryRecord>();
        foreach (var item in input.Events)
            if (item == null || !events.TryAdd(Operation(item.Intent), Record(item, owner, true))) throw new Denied(409);
        var goals = input.Goals ?? [];
        if (goals.Any(g => g == null || g.Week.DayOfWeek != DayOfWeek.Monday || g.Days is < 0 or > 7 || g.ProtectedDays is < 0 or > 7)
            || goals.Select(g => g.Week).Distinct().Count() != goals.Length) throw new Denied(400);
        return new Learner(Identity.Id(), Identity.Label(input.Name), input.Phase, input.Birth, events, goals.OrderBy(g => g.Week).ToList(), 1);
    }

    private object Transfer(Store store, string actor, string intent, string? target, string? name, LearnerInput child, bool confirmed)
    {
        if (!confirmed) throw new Denied(400);
        var key = actor + Operation(intent);
        var hash = Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(
            System.Text.Json.JsonSerializer.SerializeToUtf8Bytes(new { target, name, child })));
        var receipt = store.Get<Receipt>(key);
        if (receipt != null)
        {
            var current = Family.Load(store, receipt.Family, actor);
            current.RequireAdmin(actor);
            current.Child(actor, receipt.Child);
            if (receipt.Hash != hash) throw new Denied(409);
            return new { family = receipt.Family, child = receipt.Child };
        }
        var family = target == null ? new Family(Identity.Id(), Identity.Label(name),
            new() { [actor] = new Grant(true, [], Identity.Id()) }, new(), new(), 0, DateTimeOffset.UtcNow)
            : Family.Load(store, target, actor);
        family.RequireAdmin(actor);
        var profile = Import(child, actor);
        if (child.Options != null)
        {
            Validate(child.Options);
            store.Put(actor + profile.Id, new PersonalOptions(actor, family.Id, profile.Id, 1, child.Options));
        }
        family.Children.Add(profile.Id, profile);
        family.Save(store);
        store.Put(key, new Receipt(family.Id, profile.Id, hash));
        return new { family = family.Id, child = profile.Id };
    }

    public void Map(WebApplication app, Database database)
    {
        void Post<T>(string action, Func<Store, string, T, object> handler) where T : class
        {
            app.MapPost("/v1/" + action, (HttpRequest http, [Microsoft.AspNetCore.Mvc.FromBody] T input) =>
                database.Run(store => Results.Ok(handler(store, Identity.Authenticate(store, http).Owner, input))));
        }
        Post<CreateFamily>("create", (s, a, r) => Transfer(s, a, r.Intent, null, r.Name, r.Child, r.Confirmed));
        Post<AddChild>("add", (s, a, r) => Transfer(s, a, r.Intent, r.Family ?? throw new Denied(), null, r.Child, r.Confirmed));
        Post<FamilyRef>("family", (s, a, r) => Family.Load(s, r.Family, a).View(s, a, billing));
        Post<Empty>("list", (s, a, _) =>
        {
            var user = s.Get<Adult>(a)!;
            var all = s.All<Family>();
            return new
            {
                families = all.Where(f => f.Members.ContainsKey(a)).Select(f => new
                {
                    f.Id,
                    f.Name,
                    admin = f.Access(a).Admin,
                    inactivity = f.Access(a).Admin ? s.Get<ReminderStage>(f.Id)?.Stage : null
                }).ToArray(),
                invitations = all.SelectMany(f => f.Invites.Values.Where(i => f.CanReply(i, user, DateTimeOffset.UtcNow))
                    .Select(i => new { family = f.Id, f.Name, i.Id, i.Admin, i.Expires, count = i.Children.Length, sender = s.Get<Adult>(i.Sender)?.Name })).ToArray()
            };
        });
        Post<InviteInput>("invite", (s, a, r) =>
        {
            var f = Family.Load(s, r.Family, a);
            f.RequireAdmin(a);
            var email = Identity.Address(r.Email);
            if (r.Children == null || !r.Admin && r.Children.Length == 0 ||
                r.Children.Any(id => string.IsNullOrEmpty(id) || !f.Children.ContainsKey(id)) ||
                f.Members.Keys.Any(id => s.Get<Adult>(id)?.Email == email)) throw new Denied(400);
            foreach (var prior in f.Invites.Values.Where(i => i.Email == email).ToList()) f.Invites.Remove(prior.Id);
            var invite = new Invite(Identity.Id(), email, a, r.Admin, r.Admin ? [] : r.Children.Distinct().ToArray(), DateTimeOffset.UtcNow.AddDays(7));
            f.Invites.Add(invite.Id, invite);
            f.Save(s);
            return new { invite.Id };
        });
        Post<Reply>("cancel", (s, a, r) =>
        {
            var f = Family.Load(s, r.Family, a);
            f.RequireAdmin(a);
            if (!f.Invites.Remove(r.Invite)) throw new Denied();
            f.Save(s);
            return new { cancelled = true };
        });
        Post<Reply>("reply", (s, a, r) =>
        {
            var f = s.Get<Family>(r.Family) ?? throw new Denied();
            if (f.Held) throw new Denied(409, "protected");
            if (!f.Invites.TryGetValue(r.Invite, out var i) || !f.CanReply(i, s.Get<Adult>(a)!, DateTimeOffset.UtcNow))
                throw new Denied();
            f.Invites.Remove(i.Id);
            if (r.Accept)
            {
                f.Members.Add(a, new Grant(i.Admin, i.Children, Identity.Id()));
                Notices.Send(s, a, "access", f);
                Notices.Send(s, i.Sender, "joined", f);
            }
            f.Save(s);
            return new { accepted = r.Accept };
        });
        Post<ManageMember>("revoke", (s, a, r) =>
        {
            var f = Family.Load(s, r.Family, a);
            f.RequireAdmin(a);
            if (f.Access(r.Member).Admin) throw new Denied(409, "protected");
            Governance.Detach(s, f, r.Member, billing);
            return new { revoked = true };
        });
        Post<VisitUpdate>("visit", Visit);
        Post<SubmitHistory>("propose", Propose);
        Post<DecideHistory>("decide", Decide);
        Post<WritePractice>("practice", Write);
        Post<ChangePractice>("change", Change);
        Post<UpdateOptions>("options", (s, a, r) =>
        {
            var f = Family.Load(s, r.Family, a);
            var profile = f.Child(a, r.Child);
            if (f.Access(a).Epoch != r.Epoch) throw new Denied();
            Validate(r.Value);
            if (Repeated(s, a, r.Operation, r)) return new { applied = true };
            var current = s.Get<PersonalOptions>(a + profile.Id);
            if ((current?.Revision ?? 0) != r.Revision) throw new Denied(409, "conflict");
            s.Put(a + profile.Id, new PersonalOptions(a, f.Id, profile.Id, r.Revision + 1, r.Value));
            return new { applied = true };
        });
        Post<SetTarget>("target", (s, a, r) =>
        {
            var f = Family.Load(s, r.Family, a);
            f.RequireAdmin(a);
            var c = f.Child(a, r.Child);
            if (f.Access(a).Epoch != r.Epoch) throw new Denied();
            if (Repeated(s, a, r.Operation, r)) return new { applied = true };
            if (c.Revision != r.Revision) throw new Denied(409, "conflict");
            CheckDay(r.Week);
            if (r.Week.DayOfWeek != DayOfWeek.Monday || r.Days is < 0 or > 7 ||
                c.Goals.Any(g => g.Week > r.Week)) throw new Denied(400);
            var previous = c.Goals.LastOrDefault();
            var limit = previous?.Days ?? 2;
            if (previous?.Week == r.Week && previous.ProtectedDays > 0)
                limit = limit == 0 ? previous.ProtectedDays : Math.Min(limit, previous.ProtectedDays);
            var days = c.Events.Values.Select(e => e.Data.Day).Distinct().Count(d => d >= r.Week && d < r.Week.AddDays(7));
            var goals = c.Goals.Where(g => g.Week < r.Week).ToList();
            goals.Add(new Goal(r.Week, r.Days, days >= limit ? limit : 0));
            f.Children[c.Id] = c with { Goals = goals, Revision = c.Revision + 1 };
            f.Save(s);
            return new { applied = true };
        });
        Post<HomeMaterials>("materials", (s, a, r) =>
        {
            var f = Family.Load(s, r.Family, a);
            f.RequireAdmin(a);
            f.Child(a, r.Child);
            if (f.Access(a).Epoch != r.Epoch) throw new Denied();
            if (Repeated(s, a, r.Operation, r)) return new { applied = true };
            if (r.Revision != f.MaterialsRevision) throw new Denied(409, "conflict");
            (f with { NoMaterials = r.NoMaterials, MaterialsRevision = r.Revision + 1 }).Save(s);
            return new { applied = true };
        });
        Post<UpdateProfile>("profile", (s, a, r) =>
        {
            var f = Family.Load(s, r.Family, a);
            f.RequireAdmin(a);
            var c = f.Child(a, r.Child);
            if (f.Access(a).Epoch != r.Epoch) throw new Denied();
            if (Repeated(s, a, r.Operation, r)) return new { applied = true };
            if (c.Revision != r.Revision) throw new Denied(409, "conflict");
            var clean = Import(new LearnerInput(r.Name, r.Phase, r.Birth, [], []), a);
            if (r.Routines != null) ValidateRoutines(r.Routines);
            f.Children[c.Id] = c with
            {
                Name = clean.Name,
                Phase = clean.Phase,
                Birth = clean.Birth,
                Routines = r.Routines ?? c.Routines,
                Revision = c.Revision + 1
            };
            f.Save(s);
            return new { applied = true };
        });
    }

    static bool Repeated(Store store, string actor, string operation, object request)
    {
        var key = actor + Operation(operation);
        var hash = Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(
            System.Text.Json.JsonSerializer.SerializeToUtf8Bytes(request)));
        var receipt = store.Get<MutationReceipt>(key);
        if (receipt != null && receipt.Hash != hash) throw new Denied(409, "conflict");
        if (receipt == null) store.Put(key, new MutationReceipt(hash));
        return receipt != null;
    }

    object Write(Store store, string actor, WritePractice request)
    {
        var f = Family.Load(store, request.Family, actor);
        if (f.Access(actor).Epoch != request.Epoch || request.Children == null || request.Children.Length == 0 ||
            request.Children.Distinct().Count() != request.Children.Length || request.Event == null) throw new Denied();
        var children = request.Children.Select(id => f.Child(actor, id)).ToArray();
        var incoming = request.Event;
        var key = Operation(incoming.Intent);
        var existing = children.Where(c => c.Events.ContainsKey(key)).ToArray();
        if (existing.Length > 0)
        {
            if (existing.Length != children.Length || existing.Any(c => c.Events[key].Author != actor || c.Events[key].Data != incoming))
                throw new Denied(409, "conflict");
            return new { applied = true };
        }
        var record = Record(incoming, actor, false, billing.Active(store, f.Id, DateTimeOffset.UtcNow));
        foreach (var child in children)
        {
            if (store.Get<DeletedEvent>(f.Id + child.Id + key) != null) throw new Denied(409, "removed");
            if (!request.Separate && child.Events.Values.Any(e => e.Author != actor && e.Data.Activity == incoming.Activity && e.Data.Day == incoming.Day))
                throw new Denied(409, "duplicate");
            child.Events.Add(key, record);
        }
        f.Save(store);
        return new { applied = true };
    }

    static object Change(Store store, string actor, ChangePractice request)
    {
        var f = Family.Load(store, request.Family, actor);
        var grant = f.Access(actor);
        var child = f.Child(actor, request.Child);
        var id = Operation(request.Intent);
        if (grant.Epoch != request.Epoch) throw new Denied();
        if (f.Held && request.Action == "delete") throw new Denied(409, "protected");
        if (request.Operation != null && Repeated(store, actor, request.Operation, request)) return new { applied = true };
        if (!child.Events.TryGetValue(id, out var e) ||
            e.Author != actor && (!grant.Admin || request.Action == "assess")) throw new Denied();
        if (request.Revision != e.Revision) throw new Denied(409, "conflict");
        switch (request.Action)
        {
            case "delete":
                child.Events.Remove(id);
                store.Put(f.Id + child.Id + id, new DeletedEvent(id));
                break;
            case "assess":
                request.Assessment?.Validate();
                child.Events[id] = e with { Revision = e.Revision + 1, Data = e.Data with { Assessment = request.Assessment } };
                break;
            case "date":
                var day = request.Day ?? throw new Denied(400);
                CheckDay(day);
                child.Events[id] = e with { Revision = e.Revision + 1, Data = e.Data with { Day = day } };
                break;
            default: throw new Denied(400);
        }
        f.Save(store);
        return new { applied = true };
    }
}
