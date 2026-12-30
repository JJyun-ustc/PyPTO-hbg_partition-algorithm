"""Decompose MIX per owner using only AICore start/end, never scheduler timestamps."""
from common import *
from lanes import owner

def collect_mix(tags):
    obs=[]
    for tag in tags:
        for info,label,p in source(tag):
            data=json.loads(read(p/'trace/chip_swimlane_records.json'))
            team=int(label[-1])-1
            assert data['chip_swimlane_level']==1
            entries=defaultdict(list)
            for c,key,job,b,e,*_ in data['aicore_tasks']:
                if key>>62!=1 or key&0xffffffff:continue
                g=(key>>32)&0x3fffffff
                if g==6:continue  # prologue task 0 is not MIX
                entries[g].append((c,b,e))
            assert sorted(entries)==list(range(7,47))
            for g,work in entries.items():
                assert len(work)==72
                lo=min(b for c,b,e in work)
                hi=max(e for c,b,e in work)
                for s in range(team):
                    xs=[(c,b,e) for c,b,e in work if owner(c,team)==s]
                    assert len(xs)==3*len(range(s,24,team))
                    first=min(b for _,b,e in xs)
                    end=max(e for _,b,e in xs)
                    obs.append(dict(tag=tag,label=label,thread=s,g=g,starts=(first-lo)/50,
                        last_start=(max(b for _,b,e in xs)-lo)/50,
                        active_max=max(e-b for _,b,e in xs)/50,last=(end-lo)/50,slack=(hi-end)/50,
                        final=int(end==hi),count_final=sum(e==hi for _,b,e in xs)))
    write('mix_l1',obs)
    write('mix_l1_mean',summarise([x for x in obs if x['g']!=46],['tag','label','thread'],
          'starts last_start active_max last slack final count_final'.split()))
if __name__=='__main__':collect_mix(sys.argv[1:])
