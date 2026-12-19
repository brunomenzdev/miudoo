using System.Text.Json.Nodes;

record OrderRef(string Order);
record OrderIndex(string Family);
record PastPurchase(Purchase Purchase);
record StartPlan(string Family, string Intent, bool Confirmed, int Cents, string Scenario);
record ProviderCommand(string Order, string Action, int Sequence);
record Instruction(string Family, int Activity, int Version);

sealed class Billing(ITestProvider provider, DemoCatalog catalog, int cents)
{
    // Callback payloads are never authoritative. Resolve even a stale delivery
    // against the provider and only advance the current order's projection.
    public ProviderState Reconcile(Store s, Purchase purchase, DateTimeOffset now)
    {
        var current = provider.Read(s, purchase.Order, now);
        var prior = s.Get<ProviderProjection>(purchase.Order);
        if (prior == null || prior.Verified.Sequence < current.Sequence)
        {
            s.Put(purchase.Order, new ProviderProjection(current));
            Notices.Send(s, purchase.Payer, "billing");
        }
        return current;
    }

    static bool Live(ProviderState? state, DateTimeOffset now) =>
        state?.Until > now && state.State is "active" or "cancelled" or "renewalFailed";
    public bool Active(Store s, string family, DateTimeOffset now) =>
        s.Get<Purchase>(family) is { } p && Live(Reconcile(s, p, now), now);

    public object View(Store s, Family f, string actor, DateTimeOffset now, bool offer = false)
    {
        var grant = f.Access(actor);
        var purchase = s.Get<Purchase>(f.Id);
        var state = purchase == null ? null : Reconcile(s, purchase, now);
        var mine = purchase?.Payer == actor;
        var active = Live(state, now);
        var uncertain = state?.State is "pending" or "unknown";
        var ready = offer && CommercialGate.Simulated(catalog.Read());
        return new
        {
            simulation = true,
            family = f.Id,
            active,
            state = state?.State ?? "free",
            until = state?.Until,
            renewable = state?.Renew ?? false,
            mine,
            payer = grant.Admin && purchase != null && f.Members.ContainsKey(purchase.Payer) ? s.Get<Adult>(purchase.Payer)?.Name : null,
            order = mine ? purchase?.Order : null,
            sequence = mine ? state?.Sequence : null,
            confirmedAt = now.ToUnixTimeMilliseconds(),
            cents,
            ready,
            canBuy = ready && !active && !uncertain && grant.Admin && !f.Held
        };
    }

    Purchase Buy(Store s, string actor, StartPlan input, DateTimeOffset now)
    {
        var f = Family.Load(s, input.Family, actor);
        f.RequireAdmin(actor);
        if (!input.Confirmed || input.Cents != cents) throw new Denied(400);
        var key = actor + FamilyService.Operation(input.Intent);
        if (s.Get<OrderRef>(key) is { } prior)
        {
            var known = s.Get<Purchase>(f.Id);
            return known?.Order == prior.Order ? known : throw new Denied(409, "stale");
        }
        if (s.Get<Purchase>(f.Id) is { } existing)
        {
            var state = Reconcile(s, existing, now);
            if (Live(state, now) || state.State is "pending" or "unknown") throw new Denied(409, "existing");
            s.Put(existing.Order, new PastPurchase(existing));
        }
        if (!CommercialGate.Simulated(catalog.Read())) throw new Denied(409, "coverage");
        var p = new Purchase(f.Id, actor, Identity.Id(), input.Intent, cents, now);
        s.Put(f.Id, p);
        s.Put(p.Order, new OrderIndex(p.Family));
        s.Put(key, new OrderRef(p.Order));
        provider.Submit(s, p, input.Scenario, now);
        Reconcile(s, p, now);
        return p;
    }

    static Purchase Own(Store s, string actor, string order)
    {
        var index = s.Get<OrderIndex>(FamilyService.Operation(order)) ?? throw new Denied();
        var p = s.Get<Purchase>(index.Family);
        if (p == null || p.Order != order || p.Payer != actor) throw new Denied();
        return p;
    }

    object Manage(Store s, string actor, ProviderCommand cmd, DateTimeOffset now)
    {
        var p = Own(s, actor, cmd.Order);
        var state = Reconcile(s, p, now);
        var member = s.Get<Family>(p.Family)?.Members.ContainsKey(actor) == true;
        if (cmd.Action is not ("cancel" or "refund" or "expire" or "replay") && !member) throw new Denied();
        if (cmd.Action == "replay")
        {
            var delivery = s.All<Delivery>().FirstOrDefault(e => e.Order == cmd.Order && e.Sequence == cmd.Sequence)
                ?? throw new Denied(409, "missing");
            state = Callback(s, delivery, now);
        }
        else
        {
            if (cmd.Sequence != state.Sequence) throw new Denied(409, "stale");
            provider.Advance(s, p.Order, cmd.Action, now);
            state = Callback(s, s.All<Delivery>().Where(e => e.Order == cmd.Order).MaxBy(e => e.Sequence)!, now);
        }
        return new { state.Sequence, state.State, state.Renew, state.Until };
    }

    public ProviderState Callback(Store s, Delivery delivery, DateTimeOffset now)
    {
        var index = s.Get<OrderIndex>(delivery.Order) ?? throw new Denied();
        var current = s.Get<Purchase>(index.Family) ?? throw new Denied();
        // Late events from a prior purchase may only refresh the present state.
        return Reconcile(s, current, now);
    }

    public void Tick(Store s, DateTimeOffset now)
    {
        foreach (var p in s.All<Purchase>().DistinctBy(p => p.Order))
            Reconcile(s, p, now);
    }

    public void Depart(Store s, string family, string actor)
    {
        if (s.Get<Purchase>(family) is not { } p || p.Payer != actor) return;
        var now = DateTimeOffset.UtcNow;
        var state = Reconcile(s, p, now);
        if (state.Renew) provider.Advance(s, p.Order, "cancel", now);
        if (state.State is "pending" or "unknown") provider.Advance(s, p.Order, "fail", now);
        Reconcile(s, p, now);
    }

    public void Map(WebApplication app, Database db)
    {
        void Post<T>(string route, Func<Store, string, T, DateTimeOffset, object> action) where T : class
        {
            app.MapPost("/v1/" + route, (HttpRequest http, [Microsoft.AspNetCore.Mvc.FromBody] T r) => db.Run(s =>
                Results.Ok(action(s, Identity.Authenticate(s, http).Owner, r, DateTimeOffset.UtcNow))));
        }
        foreach (var name in new[] { "plan", "restore" })
            Post<FamilyRef>(name, (s, a, r, now) => View(s, Family.Load(s, r.Family, a), a, now, true));
        app.MapPost("/v1/buy", (HttpContext http, StartPlan r) =>
        {
            var result = db.Run(s =>
            {
                var actor = Identity.Authenticate(s, http.Request).Owner;
                var now = DateTimeOffset.UtcNow;
                var p = Buy(s, actor, r, now);
                return View(s, Family.Load(s, p.Family, actor), actor, now, true);
            });
            if (r.Scenario == "lost") http.Abort();
            return Results.Ok(result);
        });
        Post<ProviderCommand>("simulate", Manage);
        Post<Empty>("payments", (s, actor, _, now) => new
        {
            payments = s.All<Purchase>().Concat(s.All<PastPurchase>().Select(row => row.Purchase)).Where(p => p.Payer == actor).OrderByDescending(p => p.Started).Select(p =>
            {
                var state = Reconcile(s, p, now);
                return new { p.Order, p.Cents, p.Started, state.Sequence, state.State, state.Until, state.Renew };
            }).ToArray()
        });
        Post<Instruction>("instruction", (s, a, r, now) =>
        {
            var f = Family.Load(s, r.Family, a);
            var row = JsonNode.Parse(catalog.Read())!["entries"]!.AsArray().SingleOrDefault(e => e!["id"]!.GetValue<int>() == r.Activity);
            if (row == null || row["version"]!.GetValue<int>() != r.Version || row["state"]!.ToString() is not ("draft" or "ready"))
                throw new Denied(409, "catalog");
            if (row["access"]!.ToString() != "free" && !Active(s, f.Id, now)) throw new Denied();
            return new { activity = r.Activity, version = r.Version, allowed = true };
        });
    }
}
record ProviderProjection(ProviderState Verified);
