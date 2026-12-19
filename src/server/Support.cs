using System.Text.Json.Serialization;

[JsonUnmappedMemberHandling(JsonUnmappedMemberHandling.Disallow)]
record HelpRequest(string Receipt, string Category, int? Activity, int? Version);
record Ticket(HelpRequest Request, DateTimeOffset Created, string State, DateTimeOffset? Closed = null);

static class Support
{
    public static IResult Receive(Database database, HelpRequest request)
    {
        if (request.Receipt is not { Length: 64 } || !request.Receipt.All(Uri.IsHexDigit)
            || request.Category is not ("content" or "access" or "protection" or "account" or "privacy" or "billing" or "recovery")
            || request.Activity.HasValue != request.Version.HasValue
            || request.Category == "content" && request.Activity is null
            || request.Activity is < 100 or > 131 || request.Version is <= 0)
            return Results.BadRequest();
        return database.Run<IResult>(store =>
        {
            var existing = store.Get<Ticket>(request.Receipt);
            if (existing != null && existing.Request != request) return Results.Conflict();
            var ticket = existing ?? new Ticket(request, DateTimeOffset.UtcNow, "received");
            if (existing == null) store.Put(request.Receipt, ticket);
            return Results.Ok(new { ticket.State, ticket.Created });
        });
    }

    public static int Route(Database database) => database.Run(store =>
    {
        var tickets = store.All<Ticket>().Where(t => t.State == "received").ToList();
        foreach (var ticket in tickets)
        {
            var queue = ticket.Request.Category switch
            {
                "access" or "protection" or "recovery" => "safety",
                "billing" => "payments",
                "content" => "editorial",
                _ => "support"
            };
            store.Put(ticket.Request.Receipt, ticket with { State = queue });
        }
        return tickets.Count;
    });
}
