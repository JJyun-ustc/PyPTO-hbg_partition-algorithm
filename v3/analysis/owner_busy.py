"""Separate late production from occupancy of the actual issuing owner.
Use AI CPU intervals for labels only. Replay the observed AI Core order without
shortening any command or changing any MIX spread. No clock alignment.
"""
from common import *
from itertools import permutations
from prep_overlap import Intersections
from prep_replay import shell,colors,deps
import probe,physical,stages,definition,frontier

def categories(q,tasks,units):
    board=physical.scheduler(q,None)
    root=min(x[0] for x in board.values())
    slots=q['metadata']['core_to_thread']
    actors=set(slots)
    slices=defaultdict(list)
    for s in q['scheduler_records']['streams']:
        t=s['scheduler_id']
        if t not in actors:continue
        for r in s['records']:
            if r['kind']=='graph_prepare' and r['tasks_processed']:
                slices[t].append((r['start_cycles'],r['end_cycles']))
    own={t:Intersections(slices[t]) for t in actors}
    other={t:Intersections([s for h in actors if t!=h for s in slices[h]]) for t in actors}
    assert actors=={0,1,2}
    activity={}
    alternative={perm:{} for perm in permutations(range(3)) if perm!=(0,1,2)}
    stats=defaultdict(Counter)
    early=late=root
    for g,tt in tasks.items():
        items=defaultdict(list)
        for v in units[g]:items[v.t].append(v)
        lo=[];hi=[]
        for k,task in enumerate(tt):
            targets=items[k]
            assert len(targets)==task['need']
            floor=max([early]+[lo[i] for i in task['fanin']])
            cap=max([late]+[hi[i] for i in task['fanin']])
            lo.append(max([floor]+[v.posted for v in targets]))
            hi.append(max([cap]+[v.finished for v in targets]))
            for v in targets:
                key=(v.c,v.j)
                assert board[key]==(v.posted,v.finished)
                assert key not in activity
                if v.kind=='Mix':
                    # The owner of a physical slot need not be the writer
                    # of a cohort-wide doorbell. Keep this out of both sets.
                    activity[key]=3
                    for d in alternative.values():d[key]=3
                    continue
                x,y=board[v.c,v.j-1] if v.j>1 else (root,root)
                b=max(x,floor);c=max(y,cap)
                assert b<=c
                h=slots[v.c]
                shifted=tuple(own[i].size(c,v.posted) if c<v.posted else 0 for i in range(3))
                narrow=shifted[h]
                for perm,d in alternative.items():d[key]=1 if shifted[perm[h]] else 3
                broad=own[h].size(b,v.posted) if b<v.posted else 0
                adjacent=other[h].size(c,v.posted) if c<v.posted else 0
                assert 0<=narrow<=broad
                activity[key]=1 if narrow else (2 if broad else 3)
                stats[g].update(dict(commands=1,narrow=int(narrow>0),broad=int(broad>0),
                    other=int(adjacent>0),owner_only=int(narrow>0 and adjacent==0),
                    every=int(min(shifted)>0),any_s=int(max(shifted)>0),
                    narrow_mass=narrow,broad_mass=broad,other_mass=adjacent,
                    narrow_wait=max(0,v.posted-c),broad_wait=max(0,v.posted-b)))
        early=max(lo);late=max(hi)
    assert len(activity)==19200 and sum(v['commands'] for v in stats.values())==16320
    return activity,stats,alternative

def evaluate(tag,a,p,graphs,out):
    f=probe.flags(a)
    q=tracefile(p)
    units=defaultdict(list)
    for v in stages.decode(q,f).values():units[v.g].append(v)
    tasks={g:graphs[frontier.schema(a,f,graphs,g)]['tasks'] for g in range(6,47)}
    picked=colors(q,units,tasks)
    occ,counts,alternate=categories(q,tasks,units)
    dedicated=int(bool(probe.prep_owners(a,f)))
    if dedicated:assert all(k==3 for k in occ.values())
    if not picked:
        assert dedicated and f['DIAG']!=7
        return
    assert set(occ)==set(picked)
    combined={u:1 if picked[u]<=2 or occ[u]==1 else occ[u] for u in picked}
    rows=[]
    last=min(v.start for v in units[6])
    for g,tt in tasks.items():
        predecessors=deps(tt)
        order=sorted(units[g],key=lambda x:x.start)
        c=counts[g]
        by_late,_=shell(last,order,predecessors,picked)
        by_occ,_=shell(last,order,predecessors,occ)
        both,_=shell(last,order,predecessors,combined)
        assert by_late[0]==by_occ[0]==both[0] and by_late[3]==by_occ[3]==both[3]
        observed=by_occ[0]
        perm_costs={}
        for order3,marks in alternate.items():
            # Preserve all lane assignments and dependency arcs. Only relabel which
            # of the three existing preparation calendars a command is checked against.
            if dedicated:save=0
            else:
                cc,_=shell(last,order,predecessors,marks)
                assert cc[0]==observed and cc[3]==both[3] and cc[1]==cc[2]
                save=observed-cc[1]
            perm_costs['map'+''.join(map(str,order3))]=save/50
        lx=observed-by_late[2]
        ax,bx=observed-by_occ[1],observed-by_occ[2]
        mix,wide=observed-both[1],observed-both[2]
        assert ax<=bx and max(ax,lx)<=mix<=wide and max(lx,bx)<=wide
        # Two-player Shapley allocation. Only the possible late set L and
        # the narrow owner set A enter this allocation.
        role2=ax+mix-lx
        timing2=lx+mix-ax
        assert min(role2,timing2)>=0 and role2+timing2==2*mix
        if dedicated:assert ax==bx==0 and mix==wide==lx
        assert c['owner_only']+c['other']==c['any_s'] and c['every']<=c['narrow']
        item={k:(v if k in ('commands','narrow','broad','other','owner_only','every','any_s') else v/50) for k,v in c.items()}
        item.update(late=lx/50,owner=ax/50,outer_owner=bx/50,union=mix/50,outer_union=wide/50,
                    owner_share=role2/100,late_share=timing2/100,joint=(mix-lx-ax)/50,
                    additional=(mix-lx)/50,outer_additional=(wide-lx)/50)
        item.update(perm_costs)
        row=dict(tag=tag,arm=a,g=g,dedicated=dedicated,**item)
        rows.append(row)
        last=observed
    out['graph']+=rows
    for label,group in [('all',rows),('first2',rows[:2]),('body',rows[2:])]:
        data={k:(sum(x[k] for x in group) if isinstance(item[k],int)
                else round(sum(x[k] for x in group),5)) for k in item}
        assert abs(data['owner_share']+data['late_share']-data['union'])<1e-6
        rotated=[data['map120'],data['map201']]
        allvalues=[data[k] for k in perm_costs]
        true=data['owner']
        data.update(relabel_min=min(allvalues),relabel_max=max(allvalues),ahead=sum(true>x for x in allvalues),
                behind=sum(true<x for x in allvalues),own_minus_rotated=round(true-mean(rotated),5))
        out['windows'].append(dict(tag=tag,arm=a,dedicated=dedicated,period=label,**data))

def run(tags=None):
    if not tags:tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
        if j.get('status')=='completed (exit=0)' and ' V3 trace3 ' in j['lex']]
    graphs=definition.load()
    out=defaultdict(list)
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            if probe.flags(a).get('CUT')==5:evaluate(tag,a,p,graphs,out)
    assert out['graph'] and len(out['graph'])*3==len(out['windows'])*41
    for k,items in out.items():write('occupation_'+k,items)
    print('Owner occupancy windows',len(out['windows']))
if __name__=='__main__':run(sys.argv[1:] or None)
