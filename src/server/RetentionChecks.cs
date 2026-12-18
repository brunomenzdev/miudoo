static class RetentionChecks
{
    public static void Run(string directory)
    {
        var scratch=Directory.CreateDirectory(Path.Combine(directory,"checks",Identity.Id()));
        var db=new Database(scratch.FullName);
        var now=DateTimeOffset.UtcNow;
        var actor=Identity.Id();
        var other=Identity.Id();
        var id=Identity.Id();
        var family=new Family(id,"Bosque",new(){[actor]=new Grant(true,[],Identity.Id()),[other]=new Grant(true,[],Identity.Id())},
            new(),new(),1,now);
        void Assert(bool ok){if(!ok)throw new InvalidOperationException("Retention check failed");}
        void Sweep(DateTimeOffset at,bool active=false)=>db.Run(store=>{Retention.Sweep(store,at,_=>active);return true;});
        T? Read<T>() where T:class =>db.Run(store=>store.Get<T>(id));
        db.Run(s=>{
            Retention.Persist(s,family);
            var stale=s.Get<FamilyCopy>(id)!;
            Governance.Detach(s,family,other);
            var latest=s.Get<FamilyCopy>(id)!;
            s.Remove<Family>(id);
            s.Put(id,stale);
            Assert(!Retention.Recover(s,id,now.AddMinutes(1)));
            s.Put(id,latest);
            Assert(Retention.Recover(s,id,now.AddMinutes(1)));
            Assert(!s.Get<Family>(id)!.Members.ContainsKey(other));
            Governance.Close(s,s.Get<Family>(id)!);
            s.Put(id,latest);
            Assert(!Retention.Recover(s,id,now.AddMinutes(1)));
            s.Remove<FamilyCopy>(id);
            return true;
        });
        var activeFamily=family with { Id=Identity.Id(), Active=now };
        id=activeFamily.Id;
        db.Run(s=>{
            Retention.Persist(s,activeFamily,now);
            s.Put(id,new ExportPermit(actor,"test",id,"epoch",now));
            s.Put(id,new Ticket(new HelpRequest("test","privacy",null,null),now,"closed",now));
            s.Put(id,new AccessAudit(id,"test",now));
            return true;
        });
        Sweep(now.AddHours(24).AddTicks(-1));
        Assert(Read<ExportPermit>()!=null);
        Sweep(now.AddHours(24));
        Assert(Read<ExportPermit>()==null);
        Sweep(now.AddDays(90));
        Assert(Read<Ticket>()==null && Read<FamilyCopy>()==null);
        Sweep(now.AddMonths(12));
        Assert(Read<AccessAudit>()==null);
        var start=now.AddMonths(24);
        Sweep(start.AddTicks(-1));
        Assert(Read<ReminderStage>()==null);
        Sweep(start);
        Assert(Read<ReminderStage>()?.Stage=="first");
        db.Run(s=>Family.Load(s,id,actor).View(s,actor));
        Sweep(start.AddDays(30));
        Assert(Read<ReminderStage>()?.Stage=="last");
        db.Run(s=>{Retention.Continue(s,s.Get<Family>(id)!,start.AddDays(31));return true;});
        Sweep(start.AddDays(60));
        Assert(Read<Family>()!=null && Read<ReminderStage>()==null);
        start=start.AddDays(31).AddMonths(24);
        Sweep(start);
        Sweep(start.AddDays(30));
        Sweep(start.AddDays(60),true);
        Assert(Read<ReminderStage>()?.Stage=="review");
        db.Run(s=>{s.Put(id,new Conservation(id,start.AddDays(62)));return true;});
        Sweep(start.AddDays(61));
        Assert(Read<Family>()!=null);
        Sweep(start.AddDays(62));
        Assert(Read<Family>()==null);
        Console.WriteLine("Isolated retention and recovery checks passed.");
    }
}
