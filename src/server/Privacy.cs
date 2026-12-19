using System.Text;
using System.Text.Json;

record Evidence(string Owner, string Purpose, int Version, bool Enabled, DateTimeOffset At);
record AuthorizationChoice(string Purpose, int Version, bool Enabled);
record ChangeContact(string Email, string Code, string NewCode);
record PrepareExport(string? Family, string Code);
record Download(string Id);
record ExportPermit(string Owner, string Session, string? Family, string? Epoch, DateTimeOffset Created);

static class Privacy
{
    public static void Map(WebApplication app, Database database)
    {
        void Post<T>(string action, Func<Store, Session, Adult, T, IResult> handler) where T : class
        {
            app.MapPost("/v1/" + action, (HttpRequest http, [Microsoft.AspNetCore.Mvc.FromBody] T input) =>
                database.Run(store =>
                {
                    var session = Identity.Authenticate(store, http);
                    return handler(store, session, store.Get<Adult>(session.Owner)!, input);
                }));
        }

        Post<Empty>("privacy", (s, session, user, _) => Results.Ok(new
        {
            user.Email,
            user.Name,
            user.Declared,
            evidence = Permissions(s, user)
        }));
        Post<AuthorizationChoice>("permission", (s, session, user, r) =>
        {
            if (r.Version != 1 || r.Purpose is not ("terms" or "notice" or "personalization") ||
                !r.Enabled && r.Purpose != "personalization") throw new Denied(400);
            var last = Permissions(s, user).LastOrDefault(p => p.Purpose == r.Purpose);
            if (last == null || last.Enabled != r.Enabled || last.Version != r.Version)
                s.Put(Identity.Id(), new Evidence(user.Id, r.Purpose, r.Version, r.Enabled, DateTimeOffset.UtcNow));
            return Results.Ok(new { evidence = Permissions(s, user) });
        });
        Post<ChangeContact>("contact", (s, session, user, r) =>
        {
            var next = Identity.Address(r.Email);
            if (next == user.Email) throw new Denied(400);
            if (!Identity.Consume(s, user.Email, r.Code) || !Identity.Consume(s, next, r.NewCode))
                return Results.BadRequest();
            if (s.All<Adult>().Any(a => a.Email == next)) return Results.Conflict();
            s.Put(user.Id, user with { Email = next });
            s.RemoveWhere<Session>(other => other.Owner == user.Id && other.Id != session.Id);
            s.RemoveWhere<ExportPermit>(p => p.Owner == user.Id);
            foreach (var f in s.All<Family>())
            {
                var expired = f.Invites.Values.Where(i => i.Email == user.Email).ToList();
                foreach (var invite in expired) f.Invites.Remove(invite.Id);
                if (expired.Count > 0) Retention.Persist(s, f with { Revision = f.Revision + 1 });
            }
            Notices.Send(s, user.Id, "contact");
            return Results.Ok(new { changed = true });
        });
        Post<PrepareExport>("export", (s, session, user, r) =>
        {
            var family = r.Family == null ? null : Family.Load(s, r.Family, user.Id);
            if (family != null && !family.Access(user.Id).Admin) throw new Denied();
            if (!Identity.Consume(s, user.Email, r.Code)) return Results.BadRequest();
            var now = DateTimeOffset.UtcNow;
            s.RemoveWhere<ExportPermit>(p => p.Created.AddHours(24) <= now);
            var id = Identity.Id();
            s.Put(id, new ExportPermit(user.Id, session.Id, r.Family, family?.Access(user.Id).Epoch, now));
            Notices.Send(s, user.Id, "export", family);
            return Results.Ok(new { id, expires = now.AddHours(24) });
        });
        Post<Download>("download", (s, session, user, r) =>
        {
            var permit = s.Get<ExportPermit>(FamilyService.Operation(r.Id));
            var now = DateTimeOffset.UtcNow;
            if (permit == null || permit.Owner != user.Id || permit.Session != session.Id ||
                now < permit.Created || now >= permit.Created.AddHours(24)) throw new Denied();
            var family = permit.Family == null ? null : Family.Load(s, permit.Family, user.Id);
            if (family != null && !family.Access(user.Id).Admin) throw new Denied();
            if (family?.Access(user.Id).Epoch != permit.Epoch) throw new Denied();
            return Results.Ok(Report(s, user, family));
        });
    }

    public static bool Personalized(Store s, string actor) =>
        s.All<Evidence>().Where(p => p.Owner == actor && p.Purpose == "personalization")
            .OrderBy(p => p.At).LastOrDefault() is { Enabled: true, Version: 1 };

    static Evidence[] Permissions(Store s, Adult user) =>
        s.All<Evidence>().Where(p => p.Owner == user.Id).OrderBy(p => p.At).ToArray();

    // Generate on demand, after checking the current grant. Never freeze deleted records in a file.
    static object Report(Store s, Adult user, Family? family)
    {
        var report = new StringBuilder().AppendLine("Miudoo English • Ensaio interno")
            .AppendLine(user.Name).AppendLine(user.Email)
            .AppendLine($"Declarações de maioridade e autoridade em {user.Declared:dd/MM/yyyy}");
        var evidence = Permissions(s, user);
        foreach (var p in evidence)
        {
            var title = p.Purpose switch { "terms" => "Termos", "notice" => "Ciência da política", _ => "Personalização" };
            report.AppendLine($"{title} v{p.Version} • {(p.Enabled ? "sim" : "não")} • {p.At:dd/MM/yyyy}");
        }
        var own = s.All<Family>().Where(f => f.Members.ContainsKey(user.Id))
            .SelectMany(f => f.Children.Values.Where(c => f.Access(user.Id).Allows(c.Id))
                .Select(c => new { Family = f, Child = c })).ToArray();
        var preferences = own.Select(row => s.Get<PersonalOptions>(user.Id + row.Child.Id))
            .OfType<PersonalOptions>().Select(p => new { p.Child, p.Value }).ToArray();
        var ratings = own.SelectMany(row => row.Child.Events.Values
            .Where(e => e.Author == user.Id && e.Data.Assessment != null)
            .Select(e => new { Child = row.Child.Id, e.Data.Day, e.Data.Activity, e.Data.Assessment })).ToArray();
        var schedule = s.Get<Schedule>(user.Id);
        var reminders = schedule == null ? null : new
        {
            schedule.Enabled,
            schedule.Minute,
            schedule.Mask,
            schedule.Offset,
            profiles = schedule.Targets.Where(t => own.Any(r => r.Child.Id == t.Child && r.Family.Id == t.Family &&
                r.Family.Access(user.Id).Epoch == t.Epoch)).Select(t => t.Child).ToArray()
        };
        if (reminders != null) report.AppendLine($"Lembretes • {(reminders.Enabled && reminders.profiles.Length > 0 ? "ativos" : "desativados")} • {reminders.Minute / 60:00}:{reminders.Minute % 60:00}");
        foreach (var p in preferences)
        {
            var support = p.Value.Support switch { "direct" => "Direto", "steps" => "Passo a passo", "expressions" => "Expressões", _ => "Sem preferência" };
            report.AppendLine($"Perfil {p.Child} • apoio {support} • tempo {(p.Value.Minutes == 0 ? "livre" : p.Value.Minutes + " min")}");
        }
        foreach (var r in ratings)
            report.AppendLine($"Avaliação própria • {r.Day:dd/MM/yyyy} • atividade {r.Activity} • nota {r.Assessment!.Score} • participação {r.Assessment.Participation} • condução {r.Assessment.Leading}");
        if (family != null)
        {
            report.AppendLine(family.Name);
            if (family.NoMaterials) report.AppendLine("Sugestões sem materiais");
            foreach (var c in family.Children.Values)
            {
                report.AppendLine($"{c.Name} • {c.Phase} • {c.Events.Count} {(c.Events.Count == 1 ? "prática" : "práticas")}");
                if (c.Routines is { Length: > 0 }) report.AppendLine($"Rotinas • {string.Join(", ", c.Routines)}");
                foreach (var e in c.Events.Values.OrderBy(e => e.Data.Day))
                {
                    var rating = e.Data.Assessment?.Visible(e.Author == user.Id);
                    report.AppendLine($"{e.Data.Day:dd/MM/yyyy} • {e.Title} • {e.Journey} • capítulo {e.Chapter + 1}");
                    if (rating != null) report.AppendLine($"Nota {rating.Score} • participação {rating.Participation} • condução {rating.Leading}");
                }
                foreach (var g in c.Goals) report.AppendLine($"Semana de {g.Week:dd/MM/yyyy} • meta de {g.Days} dias");
            }
        }
        var data = new
        {
            schema = 1,
            user.Email,
            user.Name,
            user.Declared,
            evidence,
            preferences,
            ratings,
            reminders,
            family = family == null ? null : new
            {
                family.Name,
                family.NoMaterials,
                children = family.Children.Values.Select(c => new
                {
                    c.Name,
                    c.Birth,
                    c.Phase,
                    c.Goals,
                    c.Routines,
                    events = c.Events.Values.Select(e => new
                    {
                        e.Title,
                        e.Journey,
                        e.Chapter,
                        e.Group,
                        e.Data.Day,
                        e.Data.Recorded,
                        e.Data.Activity,
                        e.Data.Version,
                        e.Data.Variation,
                        author = family.Members.ContainsKey(e.Author) ? s.Get<Adult>(e.Author)?.Name : null,
                        assessment = e.Data.Assessment?.Visible(e.Author == user.Id)
                    }).ToArray()
                }).ToArray()
            }
        };
        return new { report = report.ToString(), structured = JsonSerializer.Serialize(data, new JsonSerializerOptions(JsonSerializerDefaults.Web) { WriteIndented = true }) };
    }
}
