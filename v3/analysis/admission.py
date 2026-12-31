"""Audit host tests and hardware codegen before every device admission."""
from common import *
import shlex
def machines(text):
    by={}
    title=''
    for line in text.splitlines():
        h=re.match(r'^[0-9a-f]+ <(.+)>:$',line)
        if h:
            title=h[1];by[title]=[]
        if not title:continue
        hit=re.match(r'^\s*([0-9a-f]+):\s+[a-f0-9]{8}\s+(\w+\.?\w*)\s*(.*?)\s*$',line)
        if hit:by[title].append((int(hit[1],16),hit[2],hit[3]))
    def code(kind):
        return [v for k,v in by.items() if kind in k and k.endswith(')') and '{' not in k]
    def summarize(templates):
        clocks=loops=0;dist=[]
        for v in templates:
            addresses=[addr for addr,op,arg in v if 'get_sys_cnt_aicpu()' in arg or op=='mrs' and 'cnt' in arg.lower()]
            clocks+=len(addresses)
            for addr,op,arg in v:
                if not (op.startswith('b.') or op in ('cbnz','cbz','tbz','tbnz','b')):continue
                dest=re.search(r'(\w+) <',arg)
                if not dest:continue
                target=int(dest[1],16)
                if any(target<=a<=addr for a in addresses):
                    loops+=1;dist.append((addr-target)//4+1)
        return (clocks,loops,min(dist,default=0))
    gates=clocks=isb=0
    for name,v in by.items():
        for j,(a,op,args) in enumerate(v):
            clocks+=int('get_sys_cnt_aicpu()' in args and op=='bl')
            isb+=int(op=='dsb' and args.startswith('st'))
            if op=='stlr' and args.startswith('xzr,'):
                head=v[j+1:j+13]
                if any(o=='bl' and 'get_reg_ptr(' in s for _,o,s in head):gates+=1
    ans=dict(instructions=sum(map(len,by.values())),barriers=isb,clocks=clocks,returns_near_reg=gates)
    for role,stem in [('M','v3_materializer'),('T','v3_tail')]:
        for p in ('false','true'):
            ts=code(stem+'<'+p+'>')
            ans.update({role+'_'+p+'_'+k:cnt for k,cnt in zip(('reads','loops','min'),summarize(ts))})
    return ans

def record(d,label):
    host=d/'tests.log'
    src=host.read_text(errors='replace')
    assert ('HOST PASS '+d.name) in src or 'HOST PASS ' in src
    assert ('HOST ACCEPT '+label+'\n') in src
    logs={}
    for path in d.glob(label+'.*.txt'):
        k=path.name[len(label)+1:-4]
        logs[k]=path.read_text(errors='replace')
    diag='OBSERVER PASS' in logs['host']
    marker='OBSERVER PASS' if diag else 'HOST PROTOCOL PASS'
    for k in ['host','ubsan']:
        assert marker in logs[k],(label,k)
    if not diag:assert 'ORDER PASS' in logs['orders']
    assert 'AArch64' in logs['elf']
    assert len(logs['disasm'])>10000
    for k in ['asan','debug','tsan']:
        if k in logs:assert marker in logs[k],(label,k)
    assert 'asan' in logs or 'debug' in logs
    test=dict(job=d.name,arm=label,observer=int(diag),ubsan=1,asan=int('asan' in logs),
              debug=int('debug' in logs),tsan=int('tsan' in logs),order=int('orders' in logs),
              archive=int('archive' in logs),control=int('CONTROL PASS' in logs['host']),
              typed=int('REGION PASS' in logs.get('regub','')),pipe=int('pipe' in logs),
              lanes=int('LANE PASS' in logs['host']),burst=int('BURST PASS' in logs['host']),heads=int('HEAD PASS' in logs.get('heads','')),
              lifetimes=int(all('LIFETIME PASS' in logs.get(f,'') for f in ('lifetime','lifeub'))),
              linked=int(all('LINKED IMAGE PASS' in logs.get(f,'') for f in ('seed','seedub'))),
              defer=int(all('DEFER PASS' in logs.get(f,'') for f in ('defer','deferub')) and
                 all(k not in logs or 'DEFER PASS' in logs.get(w,'') for k,w in [('asan','deferas'),('tsan','deferts')])),
              closed=int(all('CLOSE PASS' in logs[f] for f in ['host','ubsan','asan','tsan','debug'] if f in logs)),
              outer=int(all('OUTER PASS' in logs[f] for f in ['host','ubsan','asan','tsan','debug'] if f in logs)),
              ordered=int(all('ORDERED PASS' in logs[f] for f in ['host','ubsan','asan','tsan','debug'] if f in logs)),
              certificate=int(all('EXACT PASS' in logs.get(f,'') for f in ('exact','exactub')) and
                 all(k not in logs or 'EXACT PASS' in logs.get(w,'') for k,w in [('asan','exactas'),('tsan','exactts')])),
              terminal=int(all('TERMINAL PASS' in logs.get(f,'') for f in ('tail','tailub')) and 'MERGE PASS' in logs.get('merge','')),
              host_sha=sha((d/(label+'.host.txt')).read_bytes()),code_sha=sha((d/(label+'.disasm.txt')).read_bytes()))
    for k,probe in [('framed','FRAME'),('pulse','PULSE'),('resolve','RESOLVE'),('paced','PACED')]:
        test[k]=int(all((probe+' PASS') in logs[f] for f in ['host','ubsan','asan','tsan','debug'] if f in logs))
    if test['resolve']:
        assert all('RING PASS writers=3 readers=3 count=2400 capacity=16 wraps=150' in logs[f] for f in ['ring','ringub'])
        assert all(k not in logs or logs.get(w)==logs['ring'] for k,w in [('asan','ringas'),('tsan','ringts')])
        test['ring_sha']=logs['ring_code'].strip()
        assert re.fullmatch('[0-9a-f]{64}',test['ring_sha'])
    if 'geometry' in logs:
        test['fixed_geometry']=logs['geometry'].strip()
    if 'triple' in logs:
        assert logs['triple']==logs['tripleub']
        test['triple_fp32']=logs['triple'].strip()
    if test['terminal']:
        assert logs['tail']==logs['tailub']
        lines=[l for l in logs['tail'].splitlines() if l.startswith('INPUT PASS ')]
        assert len(lines)==5
        test['tiler_inputs']='|'.join(lines)
    else:test['tiler_inputs']=''
    if 'witness' in logs:
        assert test['terminal'] and logs['witness']==logs['witnessub']
        test['witness']=logs['witness'].strip()
    else:test['witness']=''
    if 'INSIDE PASS ' in logs['host']:
        for k in ['host','ubsan','asan','tsan','debug']:
            if k in logs:assert 'INSIDE PASS lanes=144 bad=2304 alignments=512 epochs=2' in logs[k]
        test['inside']=1
    return dict(**test,**machines(logs['disasm']))
def published(path):
    for l in (path/'tests.log').read_text(errors='replace').splitlines():
        if l.startswith('HOST ACCEPT Z'):yield record(path,l.split()[-1])
def run(tasks,partial=False):
    accepted={};images=set();deployed=set()
    admissions=[];public=(ROOT/'evidence/PUBLIC.json').exists()
    for j in tasks:
        if j.get('status')!='completed (exit=0)':continue
        tag=j['tag'];d=RAW/tag
        cmd=shlex.split(shlex.split(j['lex'])[-1])
        if cmd[:1]!=['bash']:continue
        if re.fullmatch('code/v3/(host[0-9]*|meter[0-9]*)[.]sh',cmd[1]):
            if not d.exists() and partial:continue
            values=json.loads((d/'host_records.json').read_bytes()) if public else list(published(d))
            assert [x['arm'] for x in values]==cmd[3:] and all(x['job']==tag for x in values)
            for r in values:
                label=r['arm']
                assert r['ubsan'] and r['asan']+r['debug'] and r['instructions']>1000
                conf=json.loads((ROOT/'code/v3/arms'/(label+'.json')).read_bytes())['flags']
                if not r['observer']:
                    assert r['order']
                    if conf['TAIL'] or conf['PREP']:assert r['control']
                    if conf['PREP']==4:assert r['M_false_loops'],r
                    if conf['TAIL']:assert r['T_false_loops'],r
                    if conf['STATIC'] or conf['YIELD']:assert r['typed']
                    if conf['PIPE']:assert r['pipe']
                    if conf['PASS']&3:assert r['burst']
                    if conf['PASS']&4:assert r['lifetimes']
                    if conf['PASS']&8:assert r['linked']
                    if conf['PASS']&32:assert r['certificate']
                    if conf['PASS']&64:assert r['defer']
                    if conf['PREP']==5 or conf['PREP'] and conf['CUT']==5:assert r['ordered']
                    if conf['TUNE']:assert r['heads']
                    if conf['TUNE']&128:assert r['framed']
                    if conf['PASS']&128:
                        if conf['CHOICE']&128:assert r['pulse']
                        else:assert r['resolve'] and len(r['ring_sha'])==64
                    if conf['PREP']>=6:assert r['paced']
                    if conf['TUNE']&112:
                        tune=conf['TUNE']
                        fixed=int(bool(tune&64))
                        lanes={0:0,16:16,32:40}[tune&48]
                        assert r['fixed_geometry']==f'GEOMETRY PASS fixed={fixed} lanes={lanes} shapes=131072'
                        if lanes:assert r['triple_fp32']==f'TRIPLE PASS lanes={lanes} orders=21 values=107520'
                    if conf['TUNE']&12:
                        assert r['terminal']
                        k={4:2,8:3,12:1}[conf['TUNE']&12]
                        assert r['tiler_inputs'].split('|')==[
                            f"INPUT PASS len={n} pages=43 pool=688 blocks=24 nodes={8 if k>1 else 0} pieces={k} scratch={66060288+(k*22528 if k>1 else 0)}"
                            for n in [3500,2049,2113,2057,3167]]
                    else:assert r['tiler_inputs']==''
                    if conf['DIAG']==9:
                        assert r['inside'] and r['heads'] and label in ('ZIC0','ZIC1','ZIC2','ZIC3')
                    if conf['DIAG']==8:
                        k={4:2,8:3,12:1}[conf['TUNE']&12]
                        slots=0 if k==1 else 8*k
                        assert label[:3] in ('ZFT','ZFW')
                        words=16896 if label.startswith('ZFT') else 18064
                        assert r['witness']==f'WITNESS PASS pieces={k} slots={slots} keep={words-704*slots} lengths=5'
                    if conf['DIAG']==7:assert r['closed']
                    if conf['DIAG']==4:assert r['lanes']
                    if conf['DIAG'] in (5,6):assert r['outer']
                accepted[label]=r
        if cmd[1]=='code/bench/images.sh' and d.exists():
            images.update(json.loads((d/'image_index.json').read_bytes()))
        if cmd[1] in ('code/bench/compete.sh','code/bench/confirmed.sh'):
            for a in cmd[7:-1]:
                if not a.startswith('Z'):continue
                label=a[:-1]
                if partial and (not d.exists() or label not in accepted):continue
                assert label in accepted and label in images,(label,tag)
                r=accepted[label]
                if cmd[4]=='verify':
                    assert not r['observer'] and json.loads((ROOT/'code/v3/arms'/(label+'.json')).read_bytes())['flags']['DIAG']==0
                deployed.add(label)
                admissions.append(dict(tag=tag,label=a,mode=cmd[4],tested=r['job'],object_code=r['code_sha']))
    if not partial:
        write('host_tests',list(accepted.values()))
        write('host_before_card',admissions)
    print(len(accepted),'admissions,',len(deployed),'deployed',len(admissions),'worker checks')
    return accepted
if __name__=='__main__':
    data=run(json.loads((ROOT/'logs/queue.json').read_bytes()),'--partial' in sys.argv)
    if '--partial' in sys.argv:
        for k,v in data.items():print(k,v['returns_near_reg'],v['M_false_loops'],v['T_false_loops'])
