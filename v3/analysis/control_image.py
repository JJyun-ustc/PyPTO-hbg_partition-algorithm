"""AArch64 negative controls. The comparison concerns only recorded disassembly,
not all segments of the shared object or semantics of relocated data references."""
from common import *
import itertools
sets={'startup':'ZB ZCL ZCA ZCLA','hot':'ZB ZKA2 ZKO ZI ZR ZIR ZBK','burst':'ZW2 ZWC ZWK ZWL'}
sets.update({'host_ctrl':'ZB ZHB','host_lazy':'ZCL ZHCL','host_seed':'ZCA ZHCA',
             'host_fused':'ZCLA ZHCS','attention1':'ZFD1 ZFT1 ZFW1',
             'attention2':'ZFD2 ZFT2 ZFW2','attention3':'ZFD3 ZFT3 ZFW3'})
sets.update({'original_map':'ZKA2 ZKL','wave_map':'ZWK ZWKL ZWH ZWHL',
             'attention_main':'ZKA2 ZFD1 ZFD2 ZFD3','kernel_joint':'ZKA2 ZKO ZKM ZKMO',
             'kernel_joint_cut':'ZWK ZWO ZWM ZWMO'})
receipt=ROOT/'review/iterations/isa.json'
def items(f):
    return [(int(a,16),int(w,16),o) for a,w,o in re.findall(r'^\s+([0-9a-f]+):\s+([0-9a-f]{8})\s+(\S+).*$',f.read_text(errors='replace'),re.M)]
def fingerprint(v):
    return dict(n=len(v),addr=sha(b''.join(a.to_bytes(8,'little') for a,_,_ in v)),
      words=sha(b''.join(w.to_bytes(4,'little') for _,w,_ in v)),
      ops=sha(' '.join(o for _,_,o in v).encode()))
def difference(a,b):
    c=Counter()
    for (at,x,p),(bt,y,q) in zip(a,b):
        c['address']+=int(at!=bt)
        c['opcode']+=int(p!=q)
        if x==y:continue
        change=x^y
        # Only count differences wholly within the immediate field.
        if p==q=='add' and x&0x7f800000==0x11000000 and not change&~0x003ffc00:k='add'
        elif p==q=='ldr' and x&0x3b000000==0x39000000 and not change&~0x003ffc00:k='ldr'
        elif p==q=='adrp' and x&0x9f000000==0x90000000 and not change&~0x60ffffe0:k='adrp'
        else:k='other'
        c[k]+=1
        c['words']+=1
    return {k:c[k] for k in ['address','opcode','words','add','ldr','adrp','other']}
def run(freeze=False):
    public=(ROOT/'evidence/PUBLIC.json').exists()
    assert not freeze or not public
    expected={} if freeze else json.loads(receipt.read_bytes())
    seen={}
    for j in json.loads((ROOT/'logs/queue.json').read_bytes()):
        if j.get('status')!='completed (exit=0)' or not j['tag'].startswith('test'):continue
        d=RAW/j['tag']
        if public and (d/'host_records.json').exists():
            for r in json.loads((d/'host_records.json').read_bytes()):seen[r['arm']]=(d.name,r['code_sha'])
        if not public:
            for f in d.glob('*.disasm.txt'):seen[f.name.split('.')[0]]=(d.name,sha(f.read_bytes()))
    rec={};code={}
    images={r['arm']:r for r in read('build_images')}
    for b in sorted(set(' '.join(sets.values()).split())):
        job,h=seen[b]
        if public:f=expected['code'][b]['vector']
        else:
            code[b]=items(RAW/job/(b+'.disasm.txt'))
            f=fingerprint(code[b])
        assert f['n']>5000
        rec[b]=dict(arm=b,job=job,code_sha=h,vector=f)
    pairs={}
    for cat,names in sets.items():
        for x,y in itertools.combinations(names.split(),2):
            k=x+'-'+y
            if k in pairs:continue
            u=rec[x]['vector'];v=rec[y]['vector']
            if u['n']!=v['n']:continue
            c=expected['pairs'][k]['diff'] if public else difference(code[x],code[y])
            assert sum(c[i] for i in ('add','ldr','adrp','other'))==c['words']
            for i,j in [('ops','opcode'),('words','words'),('addr','address')]:
                assert (u[i]==v[i])==(c[j]==0)
            pairs[k]=dict(group=cat,base=x,alt=y,n=u['n'],elf_same=int(images[x]['aicpu']==images[y]['aicpu']),diff=c)
    result=dict(code=rec,pairs=pairs)
    if freeze:
        # Append measured fingerprints only. Refuse rewriting any earlier code or contrasts.
        if receipt.is_file():
            old=json.loads(receipt.read_bytes())
            for k,rows in old.items():
                for name,r in rows.items():assert result[k][name]==r,(k,name)
        put(receipt,json.dumps(result,indent=2,sort_keys=True)+'\n')
    else:assert result==expected
    def flat(x,n):
        return {**{i:j for i,j in x.items() if i!=n},**{k:x[n][k] for k in sorted(x[n])}}
    write('isa_signatures',[flat(x,'vector') for x in rec.values()])
    write('isa_differences',[flat(x,'diff') for x in pairs.values()])
    print('AArch64 controls',len(rec),len(pairs),'exported signatures' if public else 'recomputed')
if __name__=='__main__':run('--freeze' in sys.argv)
