"""Reconcile the kernel table with every recorded task family and its command counts."""
from common import *
import probe,frontier,definition,stages
def graph_plan(a,graphs):
    f=probe.flags(a);u=f.get('SPLIT',0);cut=f.get('CUT',0)
    physical=Counter();dispatch=Counter();kinds={}
    for g in range(6,47 if cut>=2 else 46):
        label=frontier.schema(a,f,graphs,g)
        graph=graphs[label]
        for t in graph['tasks']:
            mask=t['mask']
            if mask==0:
                assert t['need']==0
                continue
            assert t['blocks']*bin(mask).count('1')==t['need']
            for j,k in enumerate(t['ks']):
                if not mask&(1<<j):assert k==-1;continue
                kind,seen,layer,*_=stages.name(f,g,t['i'],24 if j else 0)
                if seen<0:
                    assert kind=='control' and k in (3,4,5,7,8),(label,t,k)
                    continue
                assert seen==k and 0<=layer<40,(label,t,seen)
                assert kinds.setdefault(k,kind)==kind
                physical[k]+=t['blocks']
                dispatch[k]+=1
    gu=set(range(31 if u else 21,33))
    assert {k for k,v in kinds.items() if v=='GU'}==gu
    assert sum(physical[k] for k in gu)==40*170
    assert physical[34]==40*85 and physical[11]==40*24 and physical[12]==40*48
    assert sum(physical[k] for k in (6,9,10))==40*70 and physical[13]+physical[14]==40*50
    for k,number in [(0,1),(1,1),(2,5),(36,1)]:
        assert k not in physical
        physical[k]=number;dispatch[k]=1;kinds[k]='outer'
    return physical,dispatch,kinds
def run(preview=False):
    graphs=definition.load(preview)
    binaries={r['arm']:r for r in read('build_images')}
    changes=defaultdict(set)
    for r in read('build_incore'):
        if int(r['diff_F']):changes[r['arm']].add(int(r['id']))
    out=[];rates=[]
    for arm in sorted(k for k in binaries if k[0]=='Z' or k=='F'):
        label=arm+'6'
        f=probe.flags(label)
        physical,dispatch,kinds=graph_plan(label,graphs)
        parts=set()
        if f.get('PIPE',0)&7:parts.update(('GU','Down'))
        if f.get('PIPE',0)&8:parts.add('O')
        if f.get('PIPE',0)&16:parts.update(('Q','K','V'))
        expected={k for k,v in kinds.items() if v in parts}
        tune=f.get('TUNE',0)
        if tune&12:expected.add(0)
        if tune&13 or f.get('DIAG')==9:expected.update((11,12))
        elif tune&2:expected.add(12)
        assert expected==changes[arm],(arm,expected,changes[arm])
        assert expected<=set(physical)
        for k in sorted(physical):
            out.append(dict(build=arm,kernel=k,kind=kinds[k],commands=physical[k],dispatch_fields=dispatch[k],
                            changed=int(k in expected)))
        rates.append(dict(build=arm,split=f.get('SPLIT',0),cut=f.get('CUT',0),pipe=f.get('PIPE',0),tune=tune,
            diff=len(expected),altered_commands=sum(physical[k] for k in expected),
            coded_pairs=' '.join(str(k)+'='+str(physical[k]) for k in sorted(expected))))
    ctr=matrix(out,['build','kernel'])
    audited=[]
    extra=[dict(v,n=v['commands'],kind='outer') for v in read('stages_outer')]
    for key,rows in groups(read('stages_units')+extra,['tag','arm','level']).items():
        tag,a,_=key
        b=a[:-1]
        assert b in binaries
        active=0
        assert len(rows)==len({r['kernel'] for r in rows})==sum(k==b for k,n in ctr)
        for r in rows:
            ref=ctr[b,int(r['kernel'])]
            assert ref['kind']==r['kind'] and ref['commands']==int(r['n']),(tag,a,r,ref)
            if ref['changed']:active+=int(r['n'])
        audited.append(dict(tag=tag,arm=a,level=key[2],build=b,kernels=len(rows),changed_commands=active))
    write('kernel_footprints',out)
    write('kernel_effects',rates)
    write('kernel_trace_check',audited)
    print('Kernel coverage',len(rates),'builds',len(audited),'measured command ledgers')
if __name__=='__main__':run('--preview' in sys.argv)
