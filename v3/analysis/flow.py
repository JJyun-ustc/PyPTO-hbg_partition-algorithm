"""Align the interiors of F and D2 periods by actual kernel role and physical execution."""
from common import *
def roles():
    f={}
    def label(xs,k):
        for x in xs:
            assert x not in f
            f[x]=k
    label([1,2,3,5,6],'Seed')
    label([4,7,8],'QKV');label([9],'MIX')
    label(range(11,38),'O')
    label(range(38,43),'Cast');label([43],'Join')
    label([i for i in range(44,64) if i%4 in (2,3)]+list(range(64,174)),'GateUp')
    label(range(174,191),'SiLU');label(range(191,276),'Down');label([276],'DCR')
    d={}
    for t,r in enumerate(ct.make(2,1)):
        x=ct.ROLES[r['head'][1]]
        d[t]='QKV' if x in ('Q','K','V') else 'Seed' if x.startswith(('Init','Seed','Rms')) else 'GateUp' if x in ('Gate','Up') else x
    return f,d
def fill(q,key,rmap,detail,roll):
    core=q['aicore_tasks']
    # For F the pre-projection is in the *next* numbered graph. For D2 it is in the same graph.
    F=key['arm'][0]=='F'
    rec=defaultdict(lambda:defaultdict(list))
    for c,k,j,b,e,*_ in core:
        if k>>62!=1:continue
        g=(k>>32)&0x3fffffff;t=k&0xffffffff
        if g<6+int(not F) or g>45+int(not F):continue
        if (not F) and g==46 and t:continue
        x=rmap[t]
        shift=F and t<9
        rec[g-int(shift)][x].append((c,b,e))
    for j in range(39):
        i=j+6+int(not F);h=rec[i]
        row=dict(**key,layer=j)
        assert {x:len(r) for x,r in h.items()}==dict(MIX=72,QKV=70,Seed=5,Join=1,O=50,Cast=5,GateUp=170,SiLU=17,Down=85,DCR=5),h.keys()
        u=max(e for c,b,e in h['MIX']);start=min(b for c,b,e in h['MIX'])
        nxt=min(b for c,b,e in rec[i+1]['MIX'])
        def a(x):return min(b for c,b,e in h[x])
        def z(x):return max(e for c,b,e in h[x])
        def y(x):return min(e for c,b,e in h[x])
        end=max(z(x) for x in h)
        assert end<=nxt and all(u<=a(x) for x in h if x!='MIX')
        if F:assert a('DCR')>=z('Down') and a('QKV')>=z('DCR')
        for x,hs in sorted(h.items()):
            detail.append(dict(**row,role=x,n=len(hs),start=(a(x)-u)/50,first=(y(x)-u)/50,
                finish=(z(x)-u)/50,work=sum(e-b for c,b,e in hs)/50,mean=mean((e-b)/50 for c,b,e in hs)))
        path=[start,u,a('O'),a('GateUp'),a('SiLU'),a('Down'),z('Down'),z('DCR'),end,nxt]
        assert path==sorted(path),path
        cols='mix to_O O_to_G G_to_S S_to_D Down finish_DCR after_DCR switch'.split()
        seg={k:(b-a)/50 for k,a,b in zip(cols,path,path[1:])}
        assert abs(sum(seg.values())-(nxt-start)/50)<1e-6
        roll.append(dict(**row,**seg,period=(nxt-start)/50,qbefore=sum(b<z('DCR') for c,b,e in h['QKV']),
            q_start_minus_dcr=(a('QKV')-z('DCR'))/50,q_start_minus_dn=(a('QKV')-z('Down'))/50,
            q_span=(z('QKV')-a('QKV'))/50,dcr_begin_minus_dn=(a('DCR')-z('Down'))/50,
            all_after_dn=(end-z('Down'))/50,q_last=int(z('QKV')==end)))
def run():
    detail=[];roll=[]
    f,d=roles()
    for r in read('bridge_calls'):
        label=r['arm'];root=one((RAW/r['tag']).glob('*_'+label))/('probe'+r['i'])
        q=tracefile(root);key=dict(tag=r['tag'],arm=label,inv=r['i'])
        fill(q,key,f if label[0]=='F' else d,detail,roll)
    assert len(roll)==2496
    write('flow_pieces',detail)
    write('flow_cuts',roll)
    write('flow_summary',summarize(roll,['arm'],[k for k in roll[0] if k not in ('tag','inv','layer','arm')]))
    write('flow_role',summarize(detail,['arm','role'],'n start first finish work mean'.split()))
    print('role spans',len(detail))
if __name__=='__main__':run()
