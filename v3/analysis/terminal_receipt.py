"""Host observers on serial device guards. Not a counter in the timed images."""
from common import *
from checks import SHAPES
sys.path.insert(0,str(ROOT/'code/v3'))
from make import read_arm,HERE,PREFIX
CONTROLLER='src/a2a3/runtime/host_build_graph/host/runtime_maker.cpp'
DRAIN='src/common/platform/onboard/host/c_api_shared.cpp'
WITNESS=PREFIX+'v3_terminal_receipt.h'
MARK='[V3-terminal]'
FIELDS='ok k len active stacks nodes scratch lse o rows keep hash'.split()

def expected(k,n):
    assert k in (1,2,3) and n in {v[1] for v in SHAPES.values()}
    slots=8*k if k>1 else 0
    return dict(ok=1,k=k,len=n,active=24,stacks=(n+511)//512,nodes=8 if slots else 0,
        scratch=66060288+slots*704*4,lse=5*slots,o=640*slots,rows=5*slots,keep=18064-704*slots)

def parse(line,k,n,archived=False):
    cols=line.split(MARK,1)[1].strip().split()
    assert len(cols)==len(FIELDS)
    pairs=[v.split('=',1) for v in cols]
    assert [p[0] for p in pairs]==FIELDS
    data={x:int(v) for x,v in pairs[:-1]}
    target=expected(k,n)
    if archived:
        # Locked negative evidence. A failed observer cannot be scored as a
        # successful receipt, nor substituted for a new prefix read.
        target.update(keep=16896 if k==1 else 0,ok=int(k==1),o=0,lse=0,rows=0)
    assert data==target,(data,target)
    digest=pairs[-1][1]
    assert re.fullmatch('[a-f0-9]{16}',digest) and (digest=='cbf29ce484222325')==(archived or k==1)
    return dict(**data,fingerprint=digest)

LAYOUT='[V3-layout]'
def layout(line,k):
    cols=line.split(LAYOUT,1)[1].strip().split()
    assert len(cols)==6
    pairs=[s.split('=',1) for s in cols]
    assert [t for t,v in pairs]=='live remaining untouched nonfinite guard_bad meta_diff'.split()
    obj={t:int(v) for t,v in pairs}
    slots=k*8 if k>1 else 0
    assert obj['live']==704*slots and obj['remaining']==18064-704*slots
    assert 0<=obj['untouched']<=obj['nonfinite']<=59*slots
    assert obj['guard_bad']==obj['meta_diff']==0
    return obj

def selftest():
    for k in [1,2,3]:
        for _,n in SHAPES.values():
            x=expected(k,n)
            text=MARK+' '+' '.join(f'{f}={x[f]}' for f in FIELDS[:-1])+' hash='+('cbf29ce484222325' if k==1 else '0123456789abcdef')
            assert parse(text,k,n)['len']==n
            for f in FIELDS[:-1]:
                try:parse(text.replace(' '+f+'=',' '+f+'=9'),k,n)
                except AssertionError:continue
                raise AssertionError(f)
        slots=k*8 if k>1 else 0
        z=f'{LAYOUT} live={704*slots} remaining={18064-704*slots} untouched=0 nonfinite=0 guard_bad=0 meta_diff=0'
        for name in layout(z,k):
            try:layout(z.replace(' '+name+'=',' '+name+'=9999'),k)
            except AssertionError:continue
            raise AssertionError(name)
    print('Terminal observer parser: 15 shapes, 183 negative controls')

def source(arm,k):
    x=read_arm(arm); b=x['parent'];y=read_arm(b)
    assert b=='ZFD'+str(k) and x['flags']==dict(y['flags'],DIAG=8)
    rel={p for p in set(x['overlays'])|set(y['overlays']) if x['overlays'].get(p)!=y['overlays'].get(p)}
    assert rel=={CONTROLLER,DRAIN,WITNESS}
    def code(p):
        d=x['overlays'][p]
        h=(HERE/'revisions'/d['revision']/p).read_bytes()
        assert sha(h)==d['sha256']
        return h.decode()
    ctrl=code(CONTROLLER)
    assert ctrl.index('always_assert(compacted == image_bytes)') < ctrl.index('if (!v3_witness_bind(') < ctrl.index('runtime->set_pending_publication(')
    assert 'matches == 1' in ctrl
    glue=code(DRAIN)
    retired=glue.split('static int retire_completed_native_run(',1)[1].split('return SIMPLER_NATIVE_RUN_POLL_COMPLETE;\n}',1)[0]
    assert retired.index('retire_completed_execution(')<retired.index('DrainProvedComplete')<retired.index('v3_witness_complete(')<retired.index('retire_run_workspace(')
    wait=glue.split('int simpler_wait_run(',1)[1].split('return state->completion_rc;\n}',1)[0]
    assert wait.index('if (state->physical_complete)')<wait.index('!state->execution_retired')<wait.index('v3_witness_complete(')
    w=code(WITNESS)
    for needle in ('kSentinel = 0x7fc5a57b','tail::base_bytes == 66060288','api->copy_to_device(',
                   'std::memcmp(&ref, &m, sizeof(m))','s[i] != kSentinel','0x7f800000u','if (mag == 0)',
                   'if (!run_ || !run || run != run_ || api != api_)'):
        assert needle in w
    if arm.startswith('ZFT'):
        assert w.count('copy_to_device(')==1 and w.count('copy_from_device(')==2
        assert 'g_.workspace + tail::base_bytes' in w
    else:
        assert arm.startswith('ZFW') and w.count('copy_to_device(')==2 and w.count('copy_from_device(')==3
        old=read_arm('ZFT'+str(k))
        assert old['flags']==x['flags'] and old['overlays'].keys()==x['overlays'].keys()
        assert [p for p,d in x['overlays'].items() if d!=old['overlays'][p]]==[WITNESS]
        for pat in ('g_.workspace);','g_.workspace + tail::scratch);','partials(), data_.data(), kLive * 4',
                    'suffix(), data_.data() + kLive, kGuard * 4','data_.data(), partials(), kLive * 4',
                    'data_.data() + kLive, suffix(), kGuard * 4'):
            assert pat in w
    def core(name):
        return ''.join(code(one(p for p in x['overlays'] if p.endswith('/'+name))).split())
    body=core('fai_body.hpp')
    assert 'nullptr,tensor_data<uint8_t>(args,5),metadata+qwen_fai_metadata::kTilingOffset' in body
    flash=core('flash_attention_regular.h')
    for pat in ('gLseFD.SetGlobalBuffer((__gm__ElementLse*)(params.workSpace))',
                'gOFD.SetGlobalBuffer((__gm__ElementLse*)(params.workSpace+Lsesize))',
                'gS.SetGlobalBuffer((__gm__ElementS*)(params.workSpace+Lsesize+Losize))',
                'gOUpdate.SetGlobalBuffer((__gm__ElementOTmp*)(params.workSpace+Lsesize+Losize+mm1OutSize+smOnlineOutSize+mm2OutSize))'):
        assert flash.count(pat)==1,pat
    assert 'gmLseoffsetLse=32*subBlockIdx;' in core('block_epilogue_rescale_o.hpp')
    return b

def run():
    selftest()
    arms=sorted(p.stem for p in (HERE/'arms').glob('Z*.json') if read_arm(p.stem)['flags']['DIAG']==8)
    assert arms==[x+l for x in ('ZFT','ZFW') for l in '123']
    if '--history' in sys.argv:arms=arms[:3]
    if '--selftest' in sys.argv:
        for name in arms:source(name,int(name[-1]))
        return
    images=matrix(read('build_images'),['arm'])
    tests=matrix(read('host_tests'),['arm'])
    qualifying=matrix(read('guard_arm'),['arm'])
    ker=matrix(read('build_incore'),['arm','id'])
    runs=groups(read('run_receipts'),['build'])
    details=[];summary=[]
    for a in arms:
        k=int(a[-1]);b=source(a,k)
        archived=a.startswith('ZFT')
        x=images[a,];y=images[b,]
        assert x['host']!=y['host'] and tests[a,]['witness'].startswith(f'WITNESS PASS pieces={k} ')
        for idx in map(str,range(37)):
            for field in ('binary','sig','directions','n'):
                assert ker[a,idx][field]==ker[b,idx][field],(a,b,idx,field)
        for field in ('units','flags_diff','pin','ids'):assert x[field]==y[field]
        assert len(runs[a,])==10 and Counter(r['mode'] for r in runs[a,])=={'guard':10}
        m=matrix(runs[a,],['shape','arm'])
        for width in '46':
            label=a+width
            check=qualifying[label,]
            assert max(float(check[f+'_max_ratio']) for f in ('torch','C4'))<=1
            for shape,(_,n) in SHAPES.items():
                r=m[shape,label]
                assert r['binary_receipt']==x['stamp'] and r['callable_key']==x['key']
                assert r['n']==('3' if shape=='e' else '2')
                f=one((RAW/r['tag']).glob('[0-9]*_'+label))/'full.log'
                events=f.read_text(errors='replace').splitlines()
                lines=[z for z in events if MARK in z]
                extras=[layout(z,k) for z in events if LAYOUT in z]
                assert len(extras)==(0 if archived else len(lines))
                assert len(lines)==int(r['n']),(label,r['tag'],len(lines))
                for i,line in enumerate(lines,1):
                    details.append(dict(tag=r['tag'],label=label,shape=shape,step=i,archived=int(archived),
                                **parse(line,k,n,archived),**({} if archived else extras[i-1])))
        group=[z for z in details if z['label'][:-1]==a]
        assert len(group)==22
        def total(f):return sum(z[f] for z in group)
        summary.append(dict(probe=a,parent=b,parts=k,entries=37,abi=37,archived=int(archived),
            same_aicpu=int(x['aicpu']==y['aicpu']),same_callable=int(x['full']==y['full']),
            same_program=int(x['shell']==y['shell']),calls=len(group),valid=total('ok'),
            lse=total('lse'),o=total('o'),rows=total('rows'),reserved=total('keep')*4,
            fingerprints=len({z['fingerprint'] for z in group})))
    assert sum(1 for r in details if not r['ok'])==44
    assert all(r['archived'] or r['ok']==1 for r in details)
    write('terminal_receipt',details)
    write('terminal_coverage',summary)
    print('NPU split metadata observations',len(details),'over',len(arms),'image pairs')

if __name__=='__main__':run()
