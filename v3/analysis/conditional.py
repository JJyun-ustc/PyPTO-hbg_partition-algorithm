"""Factorial effects on the very same allocation. A positive interaction need not justify deployment."""
from common import *
from trial_stats import stats,factorial,FIELDS
from ablation_contract import PANELS,BATCH
from figures import scene

LABELS={
    'role':('准备与尾部委托','单 M','尾部 T'),
    'static':('静态与动态调度','静态 A','动态 Y'),
    'assist':('证书与准备者数量','证书 E','单 M 转双 M'),
    'lazy':('图入口与预链接','延迟构造','预链接'),
    'reuse':('跨壳图重用','重录','延迟构造'),
    'pipe':('计算核流水','常驻 A','三缓冲 B'),
    'dispatch':('核内流水与宽度','K1','切到 4T'),
    'projection':('投影与宽度','O 流水','切到 4T')}
def effects(a,b,c,d):
    i=(b-d)-(a-c)
    assert i==(c-d)-(a-b)
    m=min(a,b,c)-d
    return dict(left_alone=a-b,right_alone=a-c,left_after=c-d,right_after=b-d,
                combined=a-d,interaction=i,versus_single=min(b,c)-d,
                versus_alternatives=m,joint=min(i,m))
def check():
    # Compensation for harmful treatments is not a speedup. Nor does a
    # profitable but subadditive pair have a positive interaction.
    a=effects(10,13,14,12)
    assert a['interaction']==5 and a['versus_single']==1 and a['joint']==-2
    a=effects(20,15,15,12)
    assert a['combined']==8 and a['interaction']==-2 and a['versus_alternatives']==3 and a['joint']==-2
    a=effects(20,19,18,14)
    assert a['joint']==3 and a['interaction']==3
    a=effects(20,22,19,19)
    assert a['joint']==0 and a['interaction']==2
def process(raw,refs):
    details=[];summary=[]
    def val(r,k):
        x=float(r[k])*2000
        assert abs(round(x)-x)<1.e-4
        return round(x)
    for (batch,arms,metric),rows in groups(raw,['batch','arms','metric']).items():
        assert len({x['tag'] for x in rows})==len(rows)
        key=dict(batch=batch,kind=rows[0]['kind'],arms=arms,metric=metric)
        items=[]
        for r in rows:
            nums=[val(r,k) for k in ('off','left','right','both')]
            got=effects(*nums)
            for k in ('interaction','left_alone','right_alone','left_after','right_after'):
                assert val(r,k)==got[k]
            # Event that I>0 AND both beats each alternative on this allocation.
            assert (got['joint']>0)==(got['interaction']>0 and nums[-1]<min(nums[:3]))
            items.append({k:v/2000 for k,v in got.items()})
            details.append(dict(**key,tag=r['tag'],**items[-1]))
        for k in items[0]:
            q=stats([z[k] for z in items])
            if k=='interaction':
                existing=refs[batch,arms,metric]
                assert q['wins']==int(existing['wins']) and abs(q['delta']-float(existing['delta']))<1.e-6
            summary.append(dict(**key,effect=k,**q))
    return details,summary

def plot(summary):
    data=matrix([r for r in summary if r['batch'] in LABELS and r['metric']=='device'],['batch','effect'])
    line,rect,txt,save=scene(1248,866)
    txt(36,44,'组合收益与交互效应需要分别核对',28,'#132d42',700)
    txt(36,79,'每行仅取四个程序均实测的分配。用第 6–25 次设备中位数求同卡差，再跨分配取中位数。单位为微秒。',17,'#435d74')
    txt(36,126,'实验与开关顺序',16,'#435d74',600)
    labels=['仅左','仅右','同时开启','交互 I','对其余最优','两项均赢']
    keys=['left_alone','right_alone','combined','interaction','versus_alternatives','joint']
    centers=[399,542,687,832,980,1138]
    for x,label in zip(centers,labels):txt(x,126,label,17,'#385066',600,'middle')
    for i,(k,(title,left,right)) in enumerate(LABELS.items()):
        y=145+i*69
        line(33,y,1214,y,'#e0e6eb')
        txt(36,y+26,title,18,'#16384f',600)
        txt(36,y+51,left+'  ×  '+right,15,'#577288')
        for j,(x,label) in enumerate(zip(centers,keys)):
            q=data[k,label];v=q['delta']
            assert q['rows'] in (2,4)
            if j==5:
                w=q['wins']
                rect(x-47,y+14,94,40,'#daf3e8' if 2*w>q['rows'] else '#f1f4f7')
                txt(x,y+41,str(w)+' / '+str(q['rows']),18,'#11634e' if 2*w>q['rows'] else '#34495c',600,'middle')
                continue
            fg='#006149' if v>0 else '#9d3d20' if v<0 else '#34495c'
            if j in (2,4):rect(x-68,y+14,136,40,'#e1f4ed' if v>0 else '#fceddf' if v<0 else '#f1f4f7')
            txt(x,y+41,format(v,'+,.1f') if v else '0',19,fg,600,'middle')
    line(33,699,1214,699,'#acc2ce')
    txt(36,736,'前三列均相对两个开关都关闭的组合。I 衡量联合收益超过两项单独收益之和的部分。',17)
    txt(36,769,'“对其余最优”逐行比较两项同时开启与其余三项中的最快者。“两项均赢”要求同一行 I 和该差值均为正。',17)
    txt(36,802,'最后两组从 6T 切换至 4T 是右开关。短测只作效应诊断，不据此宣称显著。',17)
    txt(36,835,'仅使用初筛及前两轮的实测。最后两项为事后重排。跨壳放行与末组切分分别列示。',15,'#577288')
    save('conditional.svg')
def run():
    check()
    procs=groups(read('trial_process_us'),['batch','tag'])
    known=matrix(read('trial_interactions'),['batch','arms','metric'])
    data=[];refs={}
    for axis in LABELS:
        arms=PANELS[axis][0];a=arms.split();batch=BATCH[axis]
        joints=[]
        for (g,t),rs in procs.items():
            if g!=batch or not set(a)<={r['arm']for r in rs}:continue
            joints.append({r['arm']:dict(tag=t,**{k:float(r[k])for k in FIELDS})for r in rs})
        assert len(joints)==(4 if axis in ('reuse','pipe')else 2)
        raw,fits=factorial(joints,a)
        for q in fits:
            key=(batch,arms,q['metric'])
            if axis not in ('projection','dispatch'):
                r=known[key]
                assert int(r['wins'])==q['wins'] and abs(float(r['delta'])-q['delta'])<1e-6
            else:assert key not in known
            refs[axis,arms,q['metric']]=q
        for r in raw:data.append(dict(batch=axis,kind='screen',arms=arms,**r))
    rows,summary=process(data,refs)
    for r in rows+summary:
        r['axis']=r['batch'];r['batch']=BATCH[r['axis']]
    write('conditional_rows',rows)
    write('conditional_effects',summary)
    plot([dict(r,batch=r['axis'])for r in summary])
    print('Factorial effects',len(rows),len(summary))
if __name__=='__main__':run()
