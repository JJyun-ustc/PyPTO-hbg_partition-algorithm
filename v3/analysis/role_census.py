"""Audit six physical pool slots, distinguishing callbacks, owned endpoints and real graph preparation."""
from common import *
from figures import scene
import physical,probe

SUITE={'fxp':['F4','F6'],'i1wp':['ZW26','ZWK6'],'i2kp':['ZKO6'],
       'i2fp':['ZFD34','ZFD36'],'i2dp':['ZWE4','ZWE6','ZWEM26'],'i2mp':['ZWM26']}
def placement(t,arm,src,fs):
    key=(t+'3',arm)
    aff=fs[key]
    assert len(aff['map_sha'])==64
    for z in '12':
        lower=fs[(t+z,arm)]
        for k in 'owners active callbacks drops allowed sched_cores p colocated outer'.split():
            assert lower[k]==aff[k],(arm,k)
    flags=probe.flags(arm)
    assert flags.get('TAIL',0)==0 and flags.get('PREP',0) in (0,5)
    assert not flags.get('PASS',0)&128
    n=int(aff['active'])
    assert n+int(aff['drops'])==int(aff['callbacks'])==6
    own=list(map(int,aff['sched_cores'].split()))
    assert sum(own)==72 and int(aff['p'])==n-1
    f=one([p for _,a,p in ct.records(RAW,t+'3') if a==arm])
    q=tracefile(f)
    # One row per physical command, including all MIX replicas and the eight outer launches.
    mux=q['metadata']['core_to_thread']
    assert sha(bytes(mux))==aff['map_sha'] and Counter(mux)==dict(enumerate(own))
    posts=physical.scheduler(q,key)
    assert set(posts)=={(c,j) for c,k,j,*_ in q['aicore_tasks']}
    commands=Counter(mux[c] for c,j in posts)
    assert set(commands)==set(range(len(own)))
    issue=src['stages_issue_threads'][key]
    drain={int(r['thread']):int(r['commands']) for r in issue if r['kind']=='drain_publish'}
    assert drain=={i:v*40 for i,v in enumerate(own)}
    threads={int(r['thread']):r for r in src['probe_threads'][key]}
    assert set(threads)==set(range(len(own)))|{n-1}
    prep=defaultdict(int)
    for r in src['probe_prep_slices'][key]:
        i=int(r['owner'])
        assert i<len(own)
        prep[i]+=int(r['n'])
    helpers={int(r['tid']):r for r in src['probe_helper_prep'][key]}
    assert sorted(helpers)==probe.prep_owners(arm,flags)
    if helpers:
        assert not prep and all(int(r['slices'])>0 and int(r['tasks'])>0 for r in helpers.values())
    else:
        assert set(prep)<=set(commands) and sum(prep.values())>0
    byrank={int(rank):tid for tid,rank in enumerate(aff['allowed'].split())}
    assert len(byrank)==n
    slots=[]
    for rank in range(6):
        i=byrank.get(rank,-1)
        role='dropped' if i<0 else 'S' if i<len(own) else 'P' if i==n-1 else 'M' if i in helpers else 'no_extra'
        p=threads.get(i,{})
        h=helpers.get(i,{})
        assert (int(p.get('dispatch_n',0))>0)==(role=='S')
        assert (int(p.get('resolve_standalone_n',0))>0)==(role=='P')
        slots.append(dict(tag=key[0],arm=arm,pool_rank=rank,exec_idx=i if i>=0 else '',
                   role=role,endpoints=own[i] if role=='S' else 0,
                   commands=commands[i],mix_commands=drain.get(i,0),
                   s_prepared=prep[i],m_prepared=int(h.get('tasks',0)),
                   s_windows=int(p.get('graph_prepare_n',0)),m_windows=int(h.get('slices',0)),
                   resolve_windows=int(p.get('resolve_standalone_n',0)),map_sha=aff['map_sha']))
    def total(k):return sum(r[k]for r in slots)
    assert total('s_windows')==len(src['probe_prep_slices'][key])
    assert total('mix_commands')==2880 and total('commands')==len(posts)
    assert total('m_prepared')+total('s_prepared')==(12348 if flags.get('CUT')==5 else 11080)
    if helpers:assert total('m_windows')==440
    return slots

def plot(runs):
    h=199+len(runs)*44+106
    line,rect,txt,save=scene(1176,h)
    txt(36,43,'六个回调中，哪些线程承担了稳态工作？',27,'#102d45',700)
    txt(36,76,'每行取自初筛或前两轮的一条 L3 诊断轨迹。横向按允许池相对位置对齐，L1 / L2 复核映射。',16,'#3b556d')
    style={'S':('#d4e9fd','#13457d'),'P':('#ece4ff','#4c3785'),'M':('#cff2e5','#005a45'),
           'no_extra':('#faead0','#864112'),'dropped':('#eff2f4','#5c6f80')}
    for x,k,title in [(36,'S','S  调度端点数'),(234,'P','P  依赖解析'),(417,'M','M  已准备任务数'),(653,'no_extra','无专职  参与启停'),(916,'dropped','未选入  回调退出')]:
        bg,fg=style[k]
        rect(x,98,15,15,bg)
        txt(x+23,112,title,16,fg,600)
    txt(36,156,'版本',16,'#41566a',600)
    for i in range(6):txt(191+i*126,156,'位置 '+str(i),15,'#41566a',600,'middle')
    txt(966,156,'S 准备量',15,'#41566a',600,'end')
    txt(1128,156,'M 准备量',15,'#41566a',600,'end')
    line(34,170,1142,170,'#b9c6cf')
    for r,slots in enumerate(runs):
        y=180+44*r
        arm=slots[0]['arm']
        txt(36,y+23,arm,16,'#122e47',600)
        for s in slots:
            i=s['pool_rank']
            x=191+i*126
            k=s['role']
            bg,fg=style[k]
            label={'dropped':'未选入','S':'S · '+str(s['endpoints']),'P':'P',
                   'M':'M · '+format(s['m_prepared'],','),'no_extra':'无专职'}[k]
            rect(x-60,y,120,34,bg)
            txt(x,y+23,label,16,fg,600,'middle')
        for x,k,fg in [(966,'s_prepared',style['S'][1]),(1128,'m_prepared',style['M'][1])]:
            v=sum(s[k] for s in slots)
            txt(x,y+23,format(v,','),17,fg if v else '#9caab5',600,'end')
    y=h-112
    line(34,y,1142,y,'#b9c6cf')
    txt(36,y+34,'位置编号仅表示本次允许池中的相对顺序。调度端点合计 72 个，右栏按图内准备的任务条目计数。',16)
    txt(36,y+63,'“无专职”表示没有分配独立的调度、解析或准备循环。回调启动和退出仍有成本。',16)
    txt(36,y+92,'L3 计数只核验分工。速度、胜次和累计运行时间请看无探针同卡对照。',15,'#506479')
    save('worker_roles.svg')

def calculate(suite=SUITE,root=OUT):
    src={n:groups(read(n,root),['tag','arm']) for n in
         ['stages_issue_threads','probe_threads','probe_prep_slices','probe_helper_prep']}
    fs=matrix(read('probe_affinity',root),['tag','arm'])
    runs=[placement(t,a,src,fs) for t,arms in suite.items() for a in arms]
    assert len(runs)==len(set(r[0]['arm']for r in runs))
    write('worker_roles',[s for r in runs for s in r])
    plot(runs)
    return runs
if __name__=='__main__':print('L3 slot audits',len(calculate()))
