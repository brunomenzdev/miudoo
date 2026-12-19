record ReminderTarget(string Family, string Child, string Epoch);
record ReminderSelection(string Family, string Child);
record Schedule(string Owner, bool Enabled, int Minute, int Mask, int Offset, ReminderTarget[] Targets,
    DateOnly? Delivered, ReminderTarget[] Included);
record ConfigureReminder(bool Enabled, int Minute, int Mask, int Offset, ReminderSelection[] Targets);
record ReminderQuery(int Offset);

static class Reminders
{
    static Dictionary<ReminderTarget, Learner> Allowed(Store s, string actor) =>
        s.All<Family>().Where(f => f.Members.ContainsKey(actor)).SelectMany(f =>
        {
            var grant = f.Access(actor);
            return f.Children.Values.Where(c => grant.Allows(c.Id)).Select(c =>
                KeyValuePair.Create(new ReminderTarget(f.Id, c.Id, grant.Epoch), c));
        }).ToDictionary();

    public static Schedule Evaluate(Schedule plan, DateTimeOffset now, Dictionary<ReminderTarget, Learner> allowed)
    {
        var local = now.ToOffset(TimeSpan.FromMinutes(plan.Offset));
        var day = DateOnly.FromDateTime(local.DateTime);
        var minute = local.Hour * 60 + local.Minute;
        var weekday = ((int)local.DayOfWeek + 6) % 7;
        var targets = plan.Targets.Where(allowed.ContainsKey).ToArray();
        var waiting = targets.Where(t => !allowed[t].Events.Values.Any(e => e.Data.Day == day)).ToArray();
        var enabled = plan.Enabled && targets.Length != 0;
        var due = enabled && waiting.Length > 0 && (plan.Delivered == null || day > plan.Delivered) &&
            (plan.Mask & (1 << weekday)) != 0 && minute is >= 420 and < 1260 &&
            minute - plan.Minute is >= 0 and < 30;
        return plan with
        {
            Enabled = enabled,
            Targets = targets,
            Delivered = due ? day : plan.Delivered,
            Included = due ? waiting : enabled && plan.Delivered == day ? plan.Included.Intersect(waiting).ToArray() : []
        };
    }

    static object Visit(Store s, string actor, int offset, ConfigureReminder? input)
    {
        if (offset is < -720 or > 840) throw new Denied(400);
        var allowed = Allowed(s, actor);
        var plan = s.Get<Schedule>(actor) ?? new Schedule(actor, false, 1080, 127, offset, [], null, []);
        if (input != null)
        {
            if (input.Minute is < 420 or >= 1260 || input.Mask is < 1 or > 127 || input.Targets == null ||
                input.Enabled && (input.Targets.Length == 0 || !allowed.Values.Any(c => c.Events.Count != 0)))
                throw new Denied(400);
            var selected = input.Targets.Select(row => allowed.Keys.SingleOrDefault(k => k.Family == row?.Family && k.Child == row?.Child)
                ?? throw new Denied()).Distinct().ToArray();
            plan = plan with { Enabled = input.Enabled, Minute = input.Minute, Mask = input.Mask, Targets = selected };
        }
        plan = Evaluate(plan with { Offset = offset }, DateTimeOffset.UtcNow, allowed);
        if (input != null || s.Get<Schedule>(actor) != null) s.Put(actor, plan);
        return new
        {
            plan.Enabled,
            plan.Minute,
            plan.Mask,
            delivered = plan.Included.Length > 0,
            profiles = allowed.Select(p => new
            {
                p.Key.Family,
                p.Key.Child,
                p.Value.Name,
                space = s.Get<Family>(p.Key.Family)!.Name,
                selected = plan.Targets.Contains(p.Key),
                included = plan.Included.Contains(p.Key)
            }).ToArray()
        };
    }

    public static void Tick(Store s, DateTimeOffset now)
    {
        foreach (var plan in s.All<Schedule>().Where(p => p.Enabled))
        {
            var next = Evaluate(plan, now, Allowed(s, plan.Owner));
            if (next.Delivered != plan.Delivered || !next.Included.SequenceEqual(plan.Included) ||
                !next.Targets.SequenceEqual(plan.Targets)) s.Put(plan.Owner, next);
        }
    }

    public static void Map(WebApplication app, Database db)
    {
        app.MapPost("/v1/reminders", (HttpRequest http, ReminderQuery query) => db.Run(s =>
            Results.Ok(Visit(s, Identity.Authenticate(s, http).Owner, query.Offset, null))));
        app.MapPost("/v1/schedule", (HttpRequest http, ConfigureReminder changes) => db.Run(s =>
            Results.Ok(Visit(s, Identity.Authenticate(s, http).Owner, changes.Offset, changes))));
    }
}
