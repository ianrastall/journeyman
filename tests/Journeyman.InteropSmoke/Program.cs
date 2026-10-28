using Journeyman.Interop;
using Journeyman.Protocol;
using Operation=Journeyman.Protocol.Request.Types.Operation;

var directory=Path.Combine(Path.GetTempPath(),"journeyman-interop-"+Guid.NewGuid().ToString("N"));
Directory.CreateDirectory(directory);
var path=Path.Combine(directory,"campaign.sqlite");
Request Query(Operation op) => new() { Operation=op,Path=path,Seed=42 };
async Task<Response> Good(CoreClient core, Request q) {
    var r=await core.CallAsync(q); if(r.Error.Length>0) throw new Exception(r.Error); return r;
}
try {
    using(var core=new CoreClient()) {
        var snapshot=(await Good(core,Query(Operation.Create))).Snapshot;
        foreach(var label in new[]{"Ask Keeper","to hall","Unlock","to dome","Take the survey","to hall","to courtyard","Return the survey"}) {
            var q=Query(Operation.Execute); q.Actor=snapshot.Actor; q.Revision=snapshot.Revision;
            q.ActionId=snapshot.Actions.Single(a=>a.Description.Contains(label)).Id;
            snapshot=(await Good(core,q)).Snapshot;
        }
        if(!snapshot.Complete || snapshot.Revision!=8 || snapshot.Journal.Count!=8) throw new Exception("Incomplete managed/native playthrough.");
    }
    using(var resumed=new CoreClient()) {
        var snapshot=(await Good(resumed,Query(Operation.Query))).Snapshot;
        if(!snapshot.Complete || snapshot.Journal.Count!=8) throw new Exception("Resume lost receipts.");
    }
    Console.WriteLine("Managed/native ABI 1: eight actions, receipts and independent-session resume passed.");
} finally { Directory.Delete(directory,true); }
