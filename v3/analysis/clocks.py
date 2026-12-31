"""Timer schemas for independent diagnostics. Keep a fixed nonzero epoch for sentinels."""
from common import *
SPEC={
    "counts": {
        "boot": "entry booted startClass endClass released quit joined bad",
        "owner": "graphs reuse full routes nonempty routeSkip steps routeTry routed",
        "transfer": "donePut donePoll doneGet hintOps hintWrite seals drop sealsSkip sealsNone",
        "choice": "roots offered enterED staleED failED queuedED outerED torn",
        "queue": "peek attempts headRead seqRead qCas qDone qLost blocked emptyQ",
        "scan": "check hung revisit sent terminal stepsED readsED attemptED casED",
        "cost": "groupGate groupPlain ordinary low ordinaryBatches published tracked eligible chunks",
        "pub": "orEd orMx releases exchanges zeroEmpty byR byLate lateTry lateWon lateLost",
        "bells": "lateTrips gatedRuns withdraw promote tryRing casMiss won pollMask notRunning notReady",
        "waitQ": "checks sClock sTicks pauseSum p50 p95 pmax over sample idlePause",
        "wake": "wakeScan wakeTry wakeCas wakeLost tasksVisible readUpper countUpper"
    },
    "graph": {
        "wave": "ready start fill firstcmd tailcmd staged running winner bell0 bellN finish",
        "outer": "firstsink lastsink certificate exposed ext retire syncTry",
        "meter": "gated plain batches words terms parts blocks promoted seen cas lost"
    },
    "indices": "root cast castEnd gu guEnd down downEnd end"
}
SHIFT=100_000_000
def chiptime(path):
    return SHIFT if (ROOT/'evidence/PUBLIC.json').is_file() else min(a[3] for a in tracefile(path)['aicore_tasks'])
TAGS={'boot':set(SPEC['counts']['boot'].split())-{'bad'},
      'wave':set(SPEC['graph']['wave'].split()),'outer':set(SPEC['graph']['outer'].split()),
      'point':set(SPEC['indices'].split())}
def replace_stamps(line,shift):
    measure=re.match(r'^\[V3-measure-(\w+)\]',line)
    def change(n):
        return shift(int(n)) if int(n) else 0
    if measure and measure.group(1) in TAGS:
        names=TAGS[measure.group(1)]
        return re.sub(r'(\w+)=(\d+)',lambda m:m[1]+'='+str(change(m[2])) if m[1] in names else m[0],line)
    if line.startswith('[V3-opening]') or line.startswith('[V3-claim]'):
        tag,g,k,*values=line.split()
        packed=tag=='[V3-claim]'
        assert len(values)==(5 if packed else 2),line
        ls=[(change(v>>3)<<3)|(v&7) if packed else change(v) for v in map(int,values)]
        return ' '.join([tag,g,k,*map(str,ls)])
    return line
def relative(lines,path):
    # Guard runs do not have a swimlane. Their timers are only used as receipts.
    if not any(l.startswith(('[V3-measure-','[V3-opening]','[V3-claim]')) for l in lines):return lines
    q=path/'trace/chip_swimlane_records.json'
    if q.is_file() or (os.environ.get('V3_COMPACT')=='1' and q.with_suffix('.json.z').is_file()):ticks=chiptime(path)
    else:
        used=[]
        for line in lines:replace_stamps(line,lambda t:used.append(t) or t)
        ticks=min(used,default=0)
    def shift(t):
        v=t-ticks+SHIFT
        assert v>0,t
        return v
    return [replace_stamps(l,shift) for l in lines]
