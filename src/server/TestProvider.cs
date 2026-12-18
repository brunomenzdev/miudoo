// Synthetic monthly channel. No payment credentials, platform SDK or external callbacks.
record ProviderState(string Order, string State, int Sequence, DateTimeOffset? Until,
    bool Renew, string? Next, DateTimeOffset? Due);
record Purchase(string Family, string Payer, string Order, string Intent, int Cents, DateTimeOffset Started);
record Delivery(string Order, int Sequence, string Kind, DateTimeOffset At);

interface ITestProvider
{
    ProviderState Submit(Store s, Purchase purchase, string scenario, DateTimeOffset now);
    ProviderState Read(Store s, string order, DateTimeOffset now);
    ProviderState Advance(Store s, string order, string action, DateTimeOffset now);
}

sealed class MonthlySimulator : ITestProvider
{
    public ProviderState Submit(Store s, Purchase purchase, string scenario, DateTimeOffset now)
    {
        var next = scenario switch
        {
            "approve" => "approve",
            "fail" => "fail",
            "lost" => "approve",
            "pending" or "unknown" => null,
            _ => throw new Denied(400)
        };
        var state = new ProviderState(purchase.Order, scenario == "unknown" ? "unknown" : "pending", 1, null, false, next,
            next == null ? null : scenario == "lost" ? now : now.AddSeconds(2));
        s.Put(state.Order, state);
        s.Put(Identity.Id(), new Delivery(state.Order, state.Sequence, state.State, now));
        return Read(s, state.Order, now);
    }

    public ProviderState Read(Store s, string order, DateTimeOffset now)
    {
        var state = s.Get<ProviderState>(order) ?? throw new Denied();
        if (state.Next != null && state.Due <= now) return Apply(s, state, state.Next, now);
        if (state.Until <= now && state.State is "active" or "cancelled" or "renewalFailed")
        {
            while (state.Until <= now && state.Renew)
                state = Apply(s, state, "renew", state.Until.Value);
            if (state.Until <= now) return Apply(s, state, "expire", now);
        }
        return state;
    }

    public ProviderState Advance(Store s, string order, string action, DateTimeOffset now) =>
        Apply(s, Read(s, order, now), action, now);

    static ProviderState Apply(Store s, ProviderState current, string action, DateTimeOffset now)
    {
        var pending = current.State is "pending" or "unknown";
        var live = current.State is "active" or "cancelled" or "renewalFailed";
        var changed = action switch
        {
            "approve" when pending => current with { State = "active", Until = now.AddMonths(1), Renew = true },
            "fail" when pending => current with { State = "failed" },
            "renew" when current.Renew => current with { Until = current.Until!.Value.AddMonths(1) },
            "decline" when current.Renew => current with { State = "renewalFailed", Renew = false },
            "cancel" when current.State == "cancelled" => current,
            "cancel" when current.Renew => current with { State = "cancelled", Renew = false },
            "expire" when live => current with { State = "expired", Until = now, Renew = false },
            "refund" when live => current with { State = "refunded", Until = now, Renew = false },
            _ => throw new Denied(409, "transition")
        };
        if (changed == current) return current;
        var next = changed with { Sequence = current.Sequence + 1, Next = null, Due = null };
        s.Put(next.Order, next);
        s.Put(Identity.Id(), new Delivery(next.Order, next.Sequence, action, now));
        return next;
    }
}
