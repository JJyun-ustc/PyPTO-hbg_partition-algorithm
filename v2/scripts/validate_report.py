"""Guard published numbers and relative links against drift in the recorded campaign."""
from common import *
from urllib.parse import unquote

def validate_report():
    report=read(BASE/'03_experiment_report.md')
    def find(prefix):
        opts=[l for l in report.splitlines() if l.startswith('| '+prefix+' |')]
        assert len(opts)==1,(prefix,opts)
        return [f.strip().replace('**','') for f in opts[0].strip('|').split('|')]
    verified=[]
    def compare(label,fields,values):
        assert len(fields)==len(values),(label,fields,values)
        for col,(cell,number) in enumerate(zip(fields,values)):
            val=cell.replace('−','-').replace('%','').replace(',','')
            digits=len(val.split('.')[-1]) if '.' in val else 0
            # Allow a last-place half-tie. Every input still retains full stored precision.
            assert abs(float(val)-float(number))<=.5000001*10**-digits,(label,col,val,number)
            verified.append(dict(row=label,column_index=col,reported=cell,original=number))
    def one(table,**sel):
        x,=[r for r in rows(table) if all(r[k]==v for k,v in sel.items())]
        return x
    def values(x,keys):
        return [x[k] for k in keys.split()]
    for name,letter in [('V1 C','C'),('V2 D2','D'),('已有 F','F')]:
        for s in '46':
            key=name+' | '+s
            g=one('groups',family='p2',label=letter+s)
            compare(key,find(key)[2:],values(g,'dev_p50 dev_p95 dev_pooled_p95 tps wall_p50 wall_pooled_p95 bind_p50 bind_first'))
    for test in 'C6/D6 F6/D6 D4/D6 C4/D4 F4/D6'.split():
        a,b=test.split('/')
        key=a+' → '+b
        c=one('contrasts',family='p2',base=a,candidate=b)
        f=find(key)
        assert f[3]==c['dev_p50_wins']+'/6'
        compare(key,[f[1],*f[2].split(' 至 '),*f[4:7]],values(c,'dev_p50_pct dev_p50_min dev_p50_max dev_p50_us dev_p95_pct wall_p50_pct'))
    for test in 'C/B B/K K/S S/G G/M A/D G/A M/D D/T D/P K/A C/T C/D C/A C/G'.split():
        a,b=test.split('/')
        key=a+' → '+b
        pair=dict(base=a+'6',candidate=b+'6')
        gains=[one('contrasts',family='a'+x,**pair)['dev_p50_pct'] for x in '012']
        each=[one('pairs',tag='a2r'+x,**pair)['dev_p50_pct'] for x in '12']
        compare(key,find(key)[2:],[*gains[:2],*each,gains[-1]])
    for label,name in [('C','C 自身'),('F','F'),('D0','D0'),('D1','D1'),('D2','D2')]:
        for s in '46':
            key=name+' | '+s
            match=[one('accuracy_nonself',build=label,arm=label[0]+s,tensor=t,shape='m') for t in ('out','k_cache','v_cache')]
            compare(key,find(key)[2:],[match[0]['passes'],*[d['pct'] for d in match]])
    for label,arm in [('C4','C4'),('D2 4T','D4'),('C6','C6'),('D2 6T','D6')]:
        matches=[l for l in report.split('### 6.3')[1].split('### 6.5')[0].splitlines()
                 if l.startswith('| '+label+' | ')]
        by_count={len(fields):fields[1:] for fields in ([v.strip() for v in l.strip('|').split('|')] for l in matches)}
        l1=one('layers_mean',tag='l1core2',label=arm)
        compare('L1 '+arm,by_count[10],values(l1,'ii lb slack relative_pct mix local gap mix_skew bubble_pooled'))
        add=one('issuer_mean',tag='l1core2',label=arm,part='all')
        compare('issuer '+arm,by_count[6],values(add,'idle owner domain_extra global_extra insufficient'))
    for tag in ['x2r1','x2r2']:
        for build in ['D1','D2']:
            row=one('host_intervals_proc',tag=tag,build=build)
            key=tag+' '+build
            compare(key,find(key)[1:],values(row,'device_p50 wall_p50 wall_p95 runner_minus_dev_p50 between_records_p95 exit_p95'))
    for nm,a in [('对 C6','C6'),('对 F6','F6'),('对 D2 4T','D4'),('对 F4','F4')]:
        row=one('break_even_summary',family='p2',base=a,candidate='D6')
        line=find(nm)
        compare(nm,line[1:4],values(row,'wall_first wall_hot100 wall_total'))
        assert line[4:]==[row['wall_any_wins']+'/6', row['wall_total_wins']+'/6']
    # Isolate tables with overloaded labels.
    def scope(start,end):
        return report.split(start,1)[1].split(end,1)[0]
    def subrow(text,key):
        z,=[l for l in text.splitlines() if l.startswith('| '+key+' |')]
        return [s.strip() for s in z.strip('|').split('|')]
    u2=scope('**设备侧 D2。**','**后绑定的实际代价。**')
    for arm in ('S6','G6','M6','D4','D6','P6'):
        row=one('audit_median',tag='audit2',label=arm)
        compare('U2 '+arm,subrow(u2,arm)[1:],values(row,'groups writes attempts requested lost lost_pct post_ns claim_ns assist cross'))
    u4a=scope('**缩小到同一 S。**','**S 上的实测服务量。**')
    u4b=scope('**S 上的实测服务量。**','**全核同步启动。**')
    for nm,arm in [('C4','C4'),('D2 4T','D4'),('C6','C6'),('D2 6T','D6')]:
        lp=one('alignment',tag='l2core2',label=arm)
        compare('L2 '+arm,subrow(u4a,nm)[1:],values(lp,'same_n same_p50 same_p95 strict_n strict_p50 strict_p95'))
        sp=one('s_aggregate',tag='l3core2',arm=arm)
        compare('L3 '+arm,subrow(u4b,nm)[1:],values(sp,'complete_us_pct dispatch_us_pct graph_prepare_us_pct drain_us_pct union_pct unknown_pct'))
    for k in ('1','2'):
        arms=['D4','D6']+(['C4','C6'] if k=='2' else [])
        for arm in arms:
            z=one('drains_mean',tag='l3core'+k,label=arm)
            key='l3core'+k+' | '+(arm if arm.startswith('C') else 'D'+k+' '+arm[1]+'T')
            compare(key,find(key)[2:],values(z,'pre_agree prep pre_issue publish post_wait duration'))
    cpu=scope('**无卡 CPU。**','**设备侧 D2。**')
    for w in '35':
        for g in '18':
            for b in '18':
                r=one('atomic_median',tag='micro2',workers=w,group=g,width=b)
                k=' | '.join([w,g,b])
                compare('CPU '+k,subrow(cpu,k)[3:],values(r,'counter_ops posts claims contention perblock'))
    probe=scope('**探针成本。**','### 6.6')
    for nm,arm in [('C4','C4'),('D2 4T','D4'),('C6','C6'),('D2 6T','D6')]:
        x=subrow(probe,nm)
        expected=[one('overhead',tag='cost2',arm=arm,level='0')['device']]
        for lv in '123':
            expected.extend(values(one('overhead',tag='cost2',arm=arm,level=lv),'device_extra wall_extra'))
        compare('probe '+arm,[x[1],*[t for pair in x[2:] for t in pair.split(' / ')]],expected)
    extra=scope('### 6.7','## 7')
    for nm in ('s','d'):
        fam=nm+'2'
        m2=lambda a:one('groups',family=fam,label=a)['dev_p50']
        gain=lambda b,c:one('contrasts',family=fam,base=b,candidate=c)
        by_order=[one('pairs',tag=fam+'r'+x,base='C6',candidate='D6')['dev_p50_pct'] for x in '12']
        compare('side '+nm,subrow(extra,nm)[1:],[*[m2(a) for a in ('C4','D4','C6','D6')],*by_order,
                *values(gain('C6','D6'),'dev_p50_pct wall_p50_pct'),gain('D4','D6')['dev_p50_pct'],gain('C4','D4')['dev_p50_pct']])
    summary=scope('### 8.3','### 8.4')
    readbacks=rows('reads')
    for mode,caption in zip('gold verify trace1 trace2 trace3 audit overhead'.split(),
       ['数值资格','正式、消融、筛查、补充','物理泳道 L1','控制对齐 L2','服务耗时 L3','审计探针','四档开销']):
        subset=[x for x in readbacks if x['mode']==mode]
        x=subrow(summary,caption)
        counts=[len(subset),sum(int(z['n']) for z in subset),sum(int(z['readbacks']) for z in subset)]
        hbm=[int(z['HBM']) for z in subset if z['HBM']]
        if hbm:
            assert len(hbm)==len(subset)
            counts.append(max(hbm)/2**30)
        else:
            assert x[-1]=='未采'
            x=x[:-1]
        compare('summary '+mode,x[1:],counts)
    for suffix in ('C','F','D0a','D0b','D1','D2'):
        tag='build'+suffix
        lines=read(RAW/tag/'build.log').splitlines()
        stamps=[re.fullmatch(r'real\s+(\d+)m(\d+[.]\d+)s',l) for l in lines if l.startswith('real')]
        assert len(stamps)==2 and all(stamps)
        key='['+tag+'](evidence/raw/'+tag+'/build.log)'
        compare('build '+tag,find(key)[1:3],[60*int(s[1])+float(s[2]) for s in stamps])
    h=one('wait_percentiles',tag='x2r1',label='D2D6')
    m=re.search(r'D2 热 P95 会从 ([0-9.]+) 变为 ([0-9.]+) ms',report)
    compare('x2r1 wait boundaries',list(m.groups()),values(h,'consume_p95_ms event_wait_p95_ms'))
    win=one('window_denominators',tag='l1core2',label='D6')
    m=re.search(r'另一数值 ([0-9.]+)%，不用于表中的 ([0-9.]+)%',report)
    compare('L1 D6 denominators',list(m.groups()),values(win,'bubble_layer_average bubble_pooled'))
    tail=one('window_denominators',tag='l1core2',label='C6')
    assert tail['shell_core_task_ticks']=='[(40, 24, 181, 31)]'
    assert sum(int(r['vector_after_projection']) for r in rows('window_denominators'))==1
    write('report_check',verified)
    print('Checked report cells',len(verified))
    return verified

def links():
    n=0
    for p in [*BASE.glob('*.md'),BASE/'code/env/README.md',BASE/'logs/tasks.md',*BASE.glob('review/D*pre*.md')]:
        for u in re.findall(r'\]\(([^\s\)]+)\)',read(p)):
            if u.startswith(('http:','https:','#')):continue
            ref=(p.parent/unquote(u).split('#')[0]).resolve()
            assert ref.is_relative_to(BASE) and ref.exists(),(p.name,u)
            n+=1
    print('Local Markdown links checked',n)
if __name__=='__main__':
    validate_report()
    links()
