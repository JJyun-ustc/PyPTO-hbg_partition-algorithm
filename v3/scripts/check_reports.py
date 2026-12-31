"""Read printed timing cells back from the report. Check orientation, units, wins and rounding."""
import csv,re,statistics
from decimal import Decimal as D
from collections import defaultdict
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
GROUPS={'11.1':'final','11.2':'final','12.4':'direct','12.7':'direct','13.2':'upstream','13.3':'separate'}
HEAD='device device_p95 wall bind1 wall1 total'.split()
METRICS='device wall total bind1'.split()

def approx(cell,v):
    number=cell.strip().replace('−','-')
    assert re.fullmatch(r'[+-]?\d+\.\d+',number),cell
    # Differences in round-to-nearest tie conventions affect a final displayed digit.
    tol=D(5)*D(10)**(D(number).as_tuple().exponent-1)
    assert abs(D(number)-v)<=tol+D('1e-8'),(cell,v,tol)
def audit(sources=None,selected=None):
    md=(ROOT/'03_v3_experiment_report.md').read_text(encoding='utf-8')
    lookup=defaultdict(dict)
    wider=defaultdict(dict)
    def rows(k):
        for p in sources or [ROOT/'tables']:
            with (p/(k+'.csv')).open(encoding='utf-8',newline='') as f:
                yield from csv.DictReader(f)
    for r in rows('trial_process_us'):
        g,a=r['batch'],r['arm']
        key=g,a
        assert r['tag'] not in lookup[key],(key,r['tag'])
        lookup[key][r['tag']]={m:D(r[m]) for m in HEAD}
    for k in ['setup_exposure_summary','span_summary']:
        for r in rows(k):
            g=r.get('group',r.get('batch'))
            if g!='direct':continue
            wider[g,r['base'],r['candidate']][r.get('coverage','span')]=r
    current=None;panel=None
    centers=set();observed=set();nc=nw=0
    for lineno,line in enumerate(md.splitlines(),1):
        if line.startswith('### '):
            current=GROUPS.get(line.split()[1]);panel=None
        if not current or (selected and current not in selected):continue
        if not line.startswith('|'):
            panel=None
            continue
        c=[x.strip() for x in line.strip('|').split('|')]
        if line.startswith('|---'):continue
        if c[0]=='版本' and c[1].startswith('热设备'):
            panel='center';continue
        if c[0] in ['基准 → 候选','对照 → 候选']:
            panel='coverage' if c[1]=='105 次调用之和' else 'pair'
            continue
        if not panel:continue
        try:
            if panel=='center':
                assert len(c)==len(HEAD)+1
                observations=lookup[current,c[0]].values()
                assert len(observations)>=4
                assert (current,c[0]) not in centers
                centers.add((current,c[0]))
                for field,cell in zip(HEAD,c[1:]):
                    approx(cell,statistics.median(row[field]for row in observations)/1000);nc+=1
            else:
                a,b=c[0].split(' → ')
                assert len(c)==5 and (current,panel,a,b) not in observed
                observed.add((current,panel,a,b))
                x=lookup[current,a];y=lookup[current,b]
                assert x.keys()==y.keys() and len(x)>=4
                if panel=='pair':
                    for field,cell in zip(METRICS,c[1:]):
                        u,w,n=re.fullmatch(r'(.+) \((\d+)/(\d+)\)',cell).groups()
                        d=[x[t][field]-y[t][field]for t in x]
                        assert int(w)==sum(v>0 for v in d) and int(n)==len(x)
                        approx(u,statistics.median(d)/(1000 if field=='total' else 1));nc+=1;nw+=1
                else:
                    assert panel=='coverage'
                    for field,cell in zip(('total','span','with_cache','with_setup'),c[1:]):
                        row=wider[current,a,b][field]
                        u,w=re.fullmatch(r'(.+) \((\d+)\)',cell).groups()
                        assert w==row['wins']
                        approx(u,D(row['median_ms']));nc+=1;nw+=1
        except Exception as e:raise RuntimeError((lineno,current,panel,line)) from e
    batches=set(selected or GROUPS.values())
    assert {key[0]for key in centers}==batches
    assert {key[0]for key in observed if key[1]=='pair'}==batches
    assert centers=={k for k in lookup if k[0]in batches}
    if 'direct' in batches:assert sum(k[1]=='coverage' for k in observed)==7
    print('Checked printed timing cells',nc,'win counts',nw,'arms',len(centers),'paired rows',len(observed))
def readmore(folder,name):
    with (folder/(name+'.csv')).open(encoding='utf8',newline='')as f:
        return list(csv.DictReader(f))

def cell(x,scale=1,p=2,sign=True):
    value=D(str(x))/D(scale)
    return format(value,('+'if sign else '')+'.'+str(p)+'f')

def table(headers,rows):
    assert rows and all(len(r)==len(headers)for r in rows)
    return '| '+' | '.join(headers)+' |'+'\n|---|'+'---:|'*(len(headers)-1)+'\n'+'\n'.join('| '+' | '.join(x)+' |'for x in rows)

def transfer(folder):
    data=readmore(folder,'transfer65_paired')
    pool={(q['base'],q['candidate'],q['shape'],q['metric']):q for q in data}
    assert len(data)==len(pool)==240
    experiments=['F4:ZFD36 F6:ZFD36 C4:ZFD36 C6:ZFD36 D4:ZFD36 D6:ZFD36 F4:ZFD34 ZFD34:ZFD36',
                 'O4:ZFD36 O4:ZKO4 F4:ZKO4 ZKO4:ZFD36 F4:ZW24 F4:ZW26 ZW24:ZW26 ZW24:ZKO4 ZW26:ZFD36']
    sections=[]
    for k,unit,scale,p in [('device','热设备 µs',1,2),('wall','热完整调用 µs',1,2),('total','65 次累计 ms',1000,2)]:
        lines=[]
        for j,qs in enumerate(experiments):
            for v in qs.split():
                a,b=v.split(':')
                if k!='device' and a in ('C4','C6','D4','D6','O4','ZW24','ZW26') and b not in ('ZW26',):continue
                row=[a+' → '+b]
                for shape in 'ms':
                    r=pool[a,b,shape,k]
                    assert r['batch']==(['final','direct'][j]if shape=='m'else ['cross','transfer'][j]+shape)
                    row.append(cell(r['delta'],scale,p)+' ('+r['wins']+'/'+r['rows']+')')
                lines.append(row)
        sections.append(table(['同卡差，'+unit,'m','s'],lines))
    return sections

def factorial(folder):
    rows=readmore(folder,'conditional_effects')
    p={(r['axis'],r['metric'],r['effect']):r for r in rows if r['axis']in
       'role static assist lazy reuse pipe dispatch projection'.split()}
    names='role static assist lazy reuse pipe dispatch projection'.split()
    out=[]
    for metric,unit,s in [('device','设备 µs',1),('wall','热完整调用 µs',1),('total','累计 ms',1000),('bind1','首绑 µs',1)]:
        vals=[]
        for label in names:
            if metric=='bind1'and label not in ('assist','lazy','reuse'):continue
            v=[label]
            for e in ['left_alone','right_alone','combined','interaction','versus_alternatives','joint']:
                r=p[label,metric,e]
                assert r['rows'] in ('2','4')
                wins=r['wins']+'/'+r['rows']
                v.append((cell(r['delta'],s) if e!='joint' else '')+(' ('+wins+')' if e in ('interaction','versus_alternatives') else wins if e=='joint' else ''))
            vals.append(v)
        out.append(table([unit,'左','右','双开','交互 I','对其余最优 G','同赢'],vals))
    return out

def audit_more(root=ROOT):
    s=(root/'03_v3_experiment_report.md').read_text(encoding='utf-8')
    n=0
    for renderer in (transfer,factorial):
        for t in renderer(root/'tables'):
            assert s.count(t)==1,('unmatched report table',renderer.__name__,t[:120])
            n+=1
    # V2 order statistics, V3 pair bounds, within-allocation wins and
    # kernel replay interactions must all survive the final write order.
    schemas={
        'order_bounds':(52,'tag kind top_mu oracle5 eval5'),
        'paired_order_bounds':(1503,'batch base candidate metric span_coverage family_bound'),
        'joint_summary':(23,'entry controls setting joint_session joint_all'),
        'kernel_joint_summary':(6,'fixed all_means change_means other trace ranking')}
    for k,(count,fields) in schemas.items():
        data=readmore(root/'tables',k)
        assert len(data)==count and set(fields.split())<=set(data[0]),k
        doc=next(root.glob('01*.md')).read_text(encoding='utf-8') if k=='order_bounds' else s
        assert '](tables/'+k+'.csv)' in doc,k
    print('Reconstructed cross-input and ablation tables',n,'validated distinct summary tables',len(schemas))

if __name__=='__main__':
    audit()
    audit_more()
