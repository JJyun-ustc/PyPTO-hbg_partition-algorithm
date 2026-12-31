"""Check CPU binary provenance against precompile receipts and the running processes."""
from common import *
import images,ast,struct
from source_delta import restore
def signatures():
    # images.parse hashes the whole 192-byte wire prefix, including binary_size_.
    # Re-create every field from the pinned Python API and the actual object size.
    src=restore()['F']
    program='examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/main.py'
    header=src['src/common/task_interface/callable.h']
    for field,n in [(b'sig_count_',128),(b'binary_size_',132),(b'resolved_addr_',136),(b'storage_',144)]:
        assert b'offsetof(CoreCallable, '+field+b') == '+str(n).encode() in header
    assert b'CoreCallable::binary_data_offset() == 192' in header
    sig={}
    for obj in ast.walk(ast.parse(src[program])):
        if not isinstance(obj,ast.Dict):continue
        pairs={k.value:v for k,v in zip(obj.keys,obj.values) if isinstance(k,ast.Constant)}
        if 'func_id' not in pairs:continue
        i=ast.literal_eval(pairs['func_id'])
        assert i not in sig
        fields=pairs['signature'].elts
        assert all(isinstance(v,ast.Attribute) and v.value.id=='D' for v in fields)
        sig[i]=[{'IN':1,'OUT':2,'INOUT':3}[v.attr] for v in fields]
    assert sorted(sig)==list(range(37))
    return sig
def prefix(params,n):
    assert 1<=len(params)<=32 and n>0
    return struct.pack('<34I56x',*params,*([0]*(32-len(params))),len(params),n)
sys.path.insert(0,str(ROOT/"code"/"v3"))
from kernels import replacements,IDS
from make import read_arm
PUBLIC=(ROOT/'evidence/PUBLIC.json').exists()
def compare():
    rows={};details=[];codes=[];opts=[]
    api=signatures()
    for f in sorted(RAW.glob('*/image_index.json')):
        for arm,d in json.loads(f.read_bytes()).items():
            assert arm not in rows and d['build']==arm
            folder=one(RAW.glob('*/'+arm+'.artifact')).parent
            assert d['key']==(folder/(arm+'.artifact')).read_text().strip()
            assert d['manifest']==sha((folder/'sources.sha256').read_bytes())
            stamps=(folder/(arm+'.sha')).read_bytes()
            lines=[s.split() for s in stamps.decode().splitlines()]
            by={Path(p).name:v for v,p in lines}
            assert all(re.fullmatch('[0-9a-f]{64}',v) for v,p in lines)
            meta=d['meta']
            assert by['callable.bin']==meta['digest'] and lines[-1][1]=='build/cache/kernels/'+d['key']+'/callable.bin'
            assert len(meta['kernels'])==37 and sorted(k['id'] for k in meta['kernels'])==list(range(37))
            if not PUBLIC:
                assert images.parse((f.parent/(arm+'.bin')).read_bytes())==meta
            d.update(key_sha=sha(stamps),aicpu=by['libaicpu_kernel.so'],host=by['libhost_runtime.so'],tag=folder.name)
            rows[arm]=d
    receipts=read('run_receipts')
    for r in receipts:
        info=rows[r['build']]
        assert info['key']==r['callable_key'] and info['key_sha']==r['binary_receipt']
        if r['build'] in ('O','R') or r['build'].startswith('Z'):
            folder=one((RAW/r['tag']).glob('[0-9]*_'+r['label']))
            sel='default' if r['label'] in ('O4','R5') else 'explicit'
            assert r['label']==r['arm']
            assert 'SELECTOR '+sel+' ' in (folder/'stdout.log').read_text(errors='replace')
            if r['mode'] not in ('verify','guard','bridge'):
                assert re.findall(r'Config: threads=(\d+), cores=72,',(folder/'events.log').read_text(errors='replace'))==[r['label'][-1]]*int(r['n'])
    base=rows['F']
    kern={k['id']:k for k in base['meta']['kernels']}
    for arm,d in sorted(rows.items()):
        meta=d['meta']
        changed=[]
        for x in meta['kernels']:
            before=kern[x['id']]
            diff=x['binary']!=before['binary']
            if diff:changed.append(x['id'])
            signature=api[x['id']]
            assert x['sig']==sha(prefix(signature,x['n'])),(arm,x['id'])
            assert (x['sig']!=before['sig'])==(x['n']!=before['n'])
            codes.append(dict(arm=arm,**x,diff_F=int(diff),header_diff_F=int(x['sig']!=before['sig']),
                              sig_diff_F=0,directions=' '.join(map(str,signature))))
        opts1=d['options'];opts2=base['options']
        mismatches=0;seen=0
        for k in sorted(set(opts1)|set(opts2)):
            x=opts1.get(k);y=opts2.get(k)
            if x and y:
                seen+=1
                mismatches+=int(x!=y)
            opts.append(dict(arm=arm,unit=k,both=int(bool(x and y)),same=int(x==y),
                             tool=x['tool'] if x else '',options=' '.join(x['opts']) if x else ''))
        if arm!='R':
            assert not mismatches and opts1==opts2 and d['pin']==base['pin'],arm
        if arm in {'F','C','D2','PF','PC','PD','O','R'}: assert not changed
        if arm.startswith('Z'):
            info=read_arm(arm)
            flags=info['flags']
            allowed=sorted(IDS[v] for v in replacements(flags).values())
            if flags['TUNE']&12:allowed.extend([0,11,12])
            elif flags['TUNE']&1 or flags['DIAG']==9:allowed.extend([11,12])
            elif flags['TUNE']&2:allowed.append(12)
            allowed.sort()
            assert sorted(changed)==allowed,(arm,changed,allowed)
            assert info['source_hash']==d['manifest']
            assert len(opts1)==85
        if arm=='R':
            nonruntime=('-DSIMPLER_PTO_ISA_BUILD_COMMIT=', '-DPTO_COMM_WORKSPACE_')
            assert seen==84 and mismatches==53
            for k in set(opts1)&set(opts2):
                assert opts1[k]['tool']==opts2[k]['tool']
                lhs,rhs=[[a for a in o[k]['opts'] if not a.startswith(nonruntime)] for o in (opts1,opts2)]
                assert lhs==rhs
        details.append(dict(arm=arm,build_tag=d['tag'],pin=d['pin'],source_list=d['manifest'],key=d['key'],
             aicpu=d['aicpu'],host=d['host'],stamp=d['key_sha'],bytes=meta['total'],full=meta['digest'],
             shell=meta['program'],changed=len(changed),ids=' '.join(map(str,sorted(changed))),
             units=len(opts1),common=seen,flags_diff=mismatches))
        print(arm,'changes',changed,'mode mismatches',mismatches,'shared',seen)
    write('build_images',details)
    write('build_incore',codes)
    write('build_options',opts)
    return rows
if __name__=='__main__':compare()
