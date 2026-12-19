using System.Net;
using System.Security.Cryptography;
using System.Security.Cryptography.X509Certificates;

var root = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "../../../../"));
var seed = Path.Combine(root, "mobile/android/app/src/debug/assets/internal.json");
var directory = Path.GetFullPath(Path.Combine(root, "../.scratch/astra-server"));
Directory.CreateDirectory(directory);
var catalog = new DemoCatalog(seed, directory);
if (args is ["commercial-check"])
{
    CommercialChecks.Run(directory, seed);
    return;
}
if (args is ["retention-check"])
{
    RetentionChecks.Run(directory);
    return;
}
var database = new Database(directory);
var price = int.TryParse(Environment.GetEnvironmentVariable("MIUDOO_TEST_CENTS"), out var value) && value > 0 ? value : 1990;
var billing = new Billing(new MonthlySimulator(), catalog, price);
if (args is ["maintenance"])
{
    database.Run(store => { Retention.Sweep(store, DateTimeOffset.UtcNow, f => billing.Active(store, f.Id, DateTimeOffset.UtcNow)); return true; });
    return;
}
if (args is ["mailbox"] && Console.IsInputRedirected && Console.IsOutputRedirected)
{
    Console.Write(Identity.ReadCode(database, Console.ReadLine() ?? ""));
    return;
}
if (args is ["triage"])
{
    Console.WriteLine($"Test tickets routed: {Support.Route(database)}");
    return;
}
if (args.Length > 0)
{
    catalog.Edit(args);
    return;
}

// The private key lives only for this process. Pair again after a restart.
using var key = RSA.Create(3072);
var request = new CertificateRequest("CN=Miudoo internal", key, HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
var names = new SubjectAlternativeNameBuilder();
names.AddIpAddress(IPAddress.Loopback);
request.CertificateExtensions.Add(names.Build());
request.CertificateExtensions.Add(new X509BasicConstraintsExtension(false, false, 0, true));
using var generated = request.CreateSelfSigned(DateTimeOffset.UtcNow.AddMinutes(-2), DateTimeOffset.UtcNow.AddDays(30));
// Schannel requires a key container. Do not install the certificate or persist the key.
using var certificate = new X509Certificate2(generated.Export(X509ContentType.Pfx));

var builder = WebApplication.CreateBuilder();
builder.Services.ConfigureHttpJsonOptions(options =>
    options.SerializerOptions.UnmappedMemberHandling = System.Text.Json.Serialization.JsonUnmappedMemberHandling.Disallow);
builder.Logging.ClearProviders();
builder.WebHost.ConfigureKestrel(options =>
{
    options.AddServerHeader = false;
    options.Limits.MaxRequestBodySize = 256 * 1024;
    options.Listen(IPAddress.Loopback, 17843, endpoint => endpoint.UseHttps(certificate));
});
var app = builder.Build();
app.Use(async (context, next) =>
{
    context.Response.Headers.CacheControl = "no-store";
    try { await next(); }
    catch (Denied denied)
    {
        context.Response.StatusCode = denied.Status;
        await context.Response.WriteAsJsonAsync(new { error = denied.Reason });
    }
});
Identity.Map(app, database);
Notices.Map(app, database);
Privacy.Map(app, database);
billing.Map(app, database);
Governance.Map(app, database, billing);
Retention.Map(app, database);
Reminders.Map(app, database);
new FamilyService(catalog, billing).Map(app, database);
app.MapPost("/v1/help", (HelpRequest request) => Support.Receive(database, request));
app.MapGet("/health", () => Results.Ok(new { mode = "synthetic" }));
app.MapGet("/v1/catalog", (string challenge, HttpResponse response) =>
{
    if (challenge.Length != 32 || !challenge.All(Uri.IsHexDigit)) return Results.BadRequest();
    response.Headers.CacheControl = "no-store";
    var raw = catalog.Read();
    return Results.Ok(new { challenge, verified = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds(), raw });
});
await app.StartAsync();
File.WriteAllText(Path.Combine(directory, "public.pem"), certificate.ExportCertificatePem());
Console.WriteLine("Miudoo internal service ready on https://127.0.0.1:17843");
using var ticker = new PeriodicTimer(TimeSpan.FromMinutes(1));
var stopping = app.Lifetime.ApplicationStopping;
try
{
    var nextSweep = DateTimeOffset.MinValue;
    do
    {
        var now = DateTimeOffset.UtcNow;
        database.Run(store =>
        {
            billing.Tick(store, now);
            if (now >= nextSweep) Retention.Sweep(store, now, f => billing.Active(store, f.Id, now));
            Reminders.Tick(store, now);
            return true;
        });
        if (now >= nextSweep) nextSweep = now.AddHours(1);
    } while (await ticker.WaitForNextTickAsync(stopping));
}
catch (OperationCanceledException) when (stopping.IsCancellationRequested) { }
await app.WaitForShutdownAsync();
