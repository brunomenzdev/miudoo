static class RetentionChecks
{
    // The first family payload predates protection holds and material preferences.
    static class Previous
    {
        public record Family(string Id, string Name, Dictionary<string, Grant> Members,
            Dictionary<string, Learner> Children, Dictionary<string, Invite> Invites,
            int Revision, DateTimeOffset Active);
    }

    public static void Run(string directory)
    {
        var scratch = Directory.CreateDirectory(Path.Combine(directory, "checks", Identity.Id()));
        var db = new Database(scratch.FullName);
        var now = DateTimeOffset.UtcNow;
        var actor = Identity.Id();
        var other = Identity.Id();
        var id = Identity.Id();
        var family = new Family(id, "Bosque", new() { [actor] = new Grant(true, [], Identity.Id()), [other] = new Grant(true, [], Identity.Id()) },
            new(), new(), 1, now);
        void Assert(bool ok) { if (!ok) throw new InvalidOperationException("Retention check failed"); }
        void Sweep(DateTimeOffset at, bool active = false) => db.Run(store => { Retention.Sweep(store, at, _ => active); return true; });
        T? Read<T>() where T : class => db.Run(store => store.Get<T>(id));
        db.Run(store =>
        {
            Assert(store.All<Family>().Count == 0);
            store.Put(id, new Previous.Family(id, family.Name, family.Members, new(), new(), 1, now));
            return true;
        });
        db = new Database(scratch.FullName);
        var upgraded = Read<Family>()!;
        Assert(upgraded.Name == family.Name && upgraded.Access(actor).Admin && upgraded.Access(other).Admin);
        Assert(!upgraded.Held && !upgraded.NoMaterials && upgraded.MaterialsRevision == 0);
        var recipient = new Adult(Identity.Id(), "invite@example.test", "Sol", now);
        var deadline = now.AddDays(7);
        var invitation = new Invite(Identity.Id(), recipient.Email, actor, true, [], deadline);
        Assert(family.CanReply(invitation, recipient, deadline.AddTicks(-1)));
        Assert(!family.CanReply(invitation, recipient, deadline));
        Assert(!family.CanReply(invitation, recipient, deadline.AddTicks(1)));
        Assert(!family.CanReply(invitation, recipient with { Email = "other@example.test" }, now));
        Assert(!family.CanReply(invitation with { Children = ["missing"] }, recipient, now));
        db.Run(s =>
        {
            Retention.Persist(s, family);
            var stale = s.Get<FamilyCopy>(id)!;
            Governance.Detach(s, family, other);
            var latest = s.Get<FamilyCopy>(id)!;
            s.Remove<Family>(id);
            s.Put(id, stale);
            Assert(!Retention.Recover(s, id, now.AddMinutes(1)));
            s.Put(id, latest);
            Assert(Retention.Recover(s, id, now.AddMinutes(1)));
            Assert(!s.Get<Family>(id)!.Members.ContainsKey(other));
            Governance.Close(s, s.Get<Family>(id)!);
            s.Put(id, latest);
            Assert(!Retention.Recover(s, id, now.AddMinutes(1)));
            s.Remove<FamilyCopy>(id);
            return true;
        });
        var activeFamily = family with { Id = Identity.Id(), Active = now };
        id = activeFamily.Id;
        db.Run(s =>
        {
            Retention.Persist(s, activeFamily, now);
            s.Put(id, new ExportPermit(actor, "test", id, "epoch", now));
            s.Put(id, new Ticket(new HelpRequest("test", "privacy", null, null), now, "closed", now));
            s.Put(id, new AccessAudit(id, "test", now));
            return true;
        });
        Sweep(now.AddHours(24).AddTicks(-1));
        Assert(Read<ExportPermit>() != null);
        Sweep(now.AddHours(24));
        Assert(Read<ExportPermit>() == null);
        Sweep(now.AddDays(90));
        Assert(Read<Ticket>() == null && Read<FamilyCopy>() == null);
        Sweep(now.AddMonths(12));
        Assert(Read<AccessAudit>() == null);
        var start = now.AddMonths(24);
        Sweep(start.AddTicks(-1));
        Assert(Read<ReminderStage>() == null);
        Sweep(start);
        Assert(Read<ReminderStage>()?.Stage == "first");
        db.Run(s => Family.Load(s, id, actor).View(s, actor));
        Sweep(start.AddDays(30));
        Assert(Read<ReminderStage>()?.Stage == "last");
        db.Run(s => { Retention.Continue(s, s.Get<Family>(id)!, start.AddDays(31)); return true; });
        Sweep(start.AddDays(60));
        Assert(Read<Family>() != null && Read<ReminderStage>() == null);
        start = start.AddDays(31).AddMonths(24);
        Sweep(start);
        Sweep(start.AddDays(30));
        Sweep(start.AddDays(60), true);
        Assert(Read<ReminderStage>()?.Stage == "review");
        db.Run(s => { s.Put(id, new Conservation(id, start.AddDays(62))); return true; });
        Sweep(start.AddDays(61));
        Assert(Read<Family>() != null);
        Sweep(start.AddDays(62));
        Assert(Read<Family>() == null);
        var first = new ReminderTarget("a", "1", "alpha");
        var second = new ReminderTarget("b", "2", "beta");
        var local = new DateTimeOffset(2026, 12, 18, 18, 0, 0, TimeSpan.FromHours(-3));
        var plan = new Schedule(actor, true, 1080, 127, -180, [first, second], null, []);
        var profiles = new Dictionary<ReminderTarget, Learner>
        {
            [first] = new Learner("1", "Lua", "6-11", null, new(), [], 1),
            [second] = new Learner("2", "Sol", "12-23", null, new(), [], 1)
        };
        Assert(Reminders.Evaluate(plan, local.AddMinutes(-1), profiles).Delivered == null);
        Assert(Reminders.Evaluate(plan, local.AddMinutes(30), profiles).Delivered == null);
        Assert(Reminders.Evaluate(plan with { Enabled = false }, local, profiles).Delivered == null);
        Assert(Reminders.Evaluate(plan with { Mask = 1 }, local, profiles).Delivered == null);
        Assert(Reminders.Evaluate(plan with { Minute = 1260 }, local.AddHours(3), profiles).Delivered == null);
        Assert(Reminders.Evaluate(plan, local, profiles).Included.Length == 2);
        var practice = new EntryRecord(new EventInput(Identity.Id(), 100, 1, DateOnly.FromDateTime(local.DateTime), local, false, null),
            other, "J", 0, "G", "A", 1);
        profiles[first].Events.Add("x", practice);
        var delivered = Reminders.Evaluate(plan, local, profiles);
        Assert(delivered.Included.Single() == second);
        profiles[second].Events.Add("x", practice);
        Assert(Reminders.Evaluate(plan, local, profiles).Delivered == null);
        var updated = Reminders.Evaluate(delivered, local, profiles);
        profiles[first].Events.Clear();
        Assert(Reminders.Evaluate(updated, local, profiles).Included.Length == 0);
        profiles.Remove(second);
        Assert(Reminders.Evaluate(delivered, local, profiles).Included.Length == 0);
        Console.WriteLine("Isolated retention, recovery and reminder checks passed.");
    }
}
