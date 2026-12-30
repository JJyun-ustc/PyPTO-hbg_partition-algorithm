"""Post-review clarification. Check distinct clocks and denominators, never change a measured row."""
from common import *

def timing():
    source={(r['tag'],r['order'],int(r['inv'])):r for r in rows('host_intervals')}
    details=[]
    stats=[]
    for proc in rows('processes'):
        states=[]
        folder=RAW/proc['tag']/(proc['order']+'_'+proc['label'])
        for line in read(folder/'full.log').splitlines():
            if '[STRACE] ' not in line or not any(k in line for k in
              ('name=chip.run.proof.event_wait ','name=chip.run.proof.consume ','name=chip.run.runner_run ')):continue
            states.append(kvs(line.split('[STRACE] ')[1]))
        n=int(proc['n'])
        assert len(states)==5*n
        group=[]
        for i in range(1,n+1):
            event1,consume1,event0,consume0,runner=states[(i-1)*5:i*5]
            for role,ev,con in [(1,event1,consume1),(0,event0,consume0)]:
                assert ev['name']=='chip.run.proof.event_wait' and con['name']=='chip.run.proof.consume'
                assert con['op']=='wait' and con['role']==role and con['ep']==con['gen']==i
                assert ev['e']==con['e'] and con['rc']==ev['rc']==0
                assert ev['pid']==con['pid']==runner['pid'] and ev['tid']==con['tid']==runner['tid']
            assert runner['name']=='chip.run.runner_run' and runner['inv']==i
            end=runner['ts']+runner['dur']
            ts=[runner['ts'],event1['ts'],consume1['ts'],event0['ts'],consume0['ts'],end]
            assert ts==sorted(ts)
            raw=source.pop((proc['tag'],proc['order'],i))
            assert int(raw['hot'])==int(i>5)
            high=end-consume0['ts']
            low=end-event0['ts']
            assert abs(high-float(raw['exit'])*1e6)<1e-4
            row=dict(tag=proc['tag'],label=proc['label'],order=proc['order'],inv=i,hot=int(i>5),
                event_wait_ns=event0['ts'],consume_ns=consume0['ts'],runner_end_ns=end,
                from_consume_ns=high,from_event_wait_ns=low)
            details.append(row)
            if i>5:group.append(row)
        stats.append(dict(tag=proc['tag'],label=proc['label'],n=len(group),
            consume_p95_ms=pctl([a['from_consume_ns'] for a in group])/1e6,
            event_wait_p95_ms=pctl([a['from_event_wait_ns'] for a in group])/1e6))
    assert not source and len(details)==16800
    write('wait_endpoints',details)
    write('wait_percentiles',stats)
    print('Checked wait endpoints',len(details),[x for x in stats if x['tag']=='x2r1'])

def layers():
    stats=[]
    for (tag,label),it in groupby(rows('layers'),key=lambda x:(x['tag'],x['label'])):
        seq=list(it)
        assert len(seq)==39
        v,=[x for x in rows('layers_mean') if (x['tag'],x['label'])==(tag,label)]
        def series(k):return [float(r[k]) for r in seq]
        pooled=100*math.fsum(series('win_idle'))/math.fsum(series('cube_window'))
        relative=100*(math.fsum(series('ii'))/math.fsum(series('lb'))-1)
        assert abs(pooled-float(v['bubble_pooled']))<1e-9 and abs(relative-float(v['relative_pct']))<1e-9
        path,=list((RAW/tag).glob('*_'+label+'/trace/chip_swimlane_records.json'))
        columns=defaultdict(list)
        for core,key,job,b,e,*_ in json.loads(read(path))['aicore_tasks']:
            if key>>62==1:columns[(key>>32)&0x3fffffff].append((e,core,key&0xffffffff))
        extra=[]
        for r in seq:
            g=7+int(r['layer'])
            intervals=columns[g]
            assert len(intervals)==480
            end=max(intervals)
            cube_end=max(e for e,c,t in intervals if c<24)
            assert abs(float(r['local'])-float(r['qkv_last'])-(end[0]-cube_end)/50)<1e-8
            if end[0]>cube_end:
                extra.append((g,end[1],end[2],end[0]-cube_end))
        stats.append(dict(tag=tag,label=label,relative=relative,bubble_pooled=pooled,
            bubble_layer_average=mean(series('bubble')),vector_after_projection=len(extra),shell_core_task_ticks=str(extra)))
    write('window_denominators',stats)
    print('Checked layer metrics',len(stats),[x for x in stats if x['vector_after_projection']])
if __name__=='__main__':
    timing()
    layers()
