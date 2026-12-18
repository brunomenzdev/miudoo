using System.Text.Json.Nodes;

static class CommercialChecks
{
    public static void Run(string root, string seed)
    {
        var scratch = Directory.CreateDirectory(Path.Combine(root, "checks", Identity.Id()));
        var catalog = new DemoCatalog(seed, scratch.FullName);
        var raw = catalog.Read();
        void Check(bool ok) { if (!ok) throw new InvalidOperationException("Commercial check failed"); }
        Check(CommercialGate.Simulated(raw));
        var data = JsonNode.Parse(raw)!;
        data["entries"]!.AsArray().RemoveAt(4);
        Check(!CommercialGate.Simulated(data.ToJsonString()));
        catalog.Edit(["suspend", "104"]);
        Check(!CommercialGate.Simulated(catalog.Read()));
        catalog.Edit(["restore", "104"]);
        Check(CommercialGate.Simulated(catalog.Read()));

        var db = new Database(scratch.FullName);
        var now = new DateTimeOffset(2026, 1, 31, 18, 0, 0, TimeSpan.Zero);
        var p = new Purchase(Identity.Id(), Identity.Id(), Identity.Id(), Identity.Id(), 1990, now);
        var gateway = new MonthlySimulator();
        var billing = new Billing(gateway, catalog, 1990);
        db.Run(s =>
        {
            s.Put(p.Family, p);
            s.Put(p.Order, new OrderIndex(p.Family));
            var initial = gateway.Submit(s, p, "approve", now);
            Check(initial.State == "pending" && !billing.Active(s, p.Family, now.AddSeconds(1)));
            var result = billing.Reconcile(s, p, now.AddSeconds(2));
            Check(result.Until == now.AddSeconds(2).AddMonths(1));
            var renewed = billing.Reconcile(s, p, result.Until!.Value);
            Check(renewed.Sequence == 3 && renewed.Until == result.Until.Value.AddMonths(1));
            gateway.Advance(s, p.Order, "cancel", result.Until.Value);
            var end = renewed.Until!.Value;
            Check(billing.Active(s, p.Family, end.AddTicks(-1)));
            Check(!billing.Active(s, p.Family, end) && !billing.Active(s, p.Family, end.AddTicks(1)));
            foreach (var e in s.All<Delivery>().OrderByDescending(e => e.Sequence))
                Check(billing.Callback(s, e, end).State == "expired");
            return true;
        });
        Console.WriteLine("Simulated coverage and provider checks passed. Real sales remain disabled.");
    }
}
