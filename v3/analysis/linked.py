"""The image in the generated header must equal an actual pre-program recording.
Synthetic definitions include no model arrays. The original local packet also
checks for the entire immutable literal inside the compiled callable ELF.
"""
from common import *
sys.path.insert(0,str(ROOT/'code/v3'))
import seed,map_image
def decoded():
    src=ROOT/'code/v3/revisions/ZCA'/seed.H
    parts=[]
    for k in ['program','boundary']:
        t=src.read_text().split('unsigned char '+k+'[] = {')[1].split('};')[0]
        assert re.fullmatch('[0-9, \\n]+',t)
        parts.append(bytes(int(n) for n in t.strip().rstrip(',').split(',')))
    v=map_image.parse(*parts)
    assert v['bytes']==117620 and v['bindings']==26 and v['space']==207474
    assert len(v['tasks'])==277 and v['edges']==583
    assert v['sha']=='77cbdf918e27362e3cebf2faacd9ab55c53b7f59ce2f582d1dc0dee04b8e0c54'
    assert v['boundary']=='90462ce4154bf317763ca846f70ffee0aa1d4096982838330cc610ffac1670d8'
    if not (ROOT/'evidence/PUBLIC.json').is_file():
        assert seed.emit(RAW/'mapB')==src.read_bytes()
    return src,parts,v
def run(partial=False):
    src,parts,v=decoded()
    raw=read('host_geometry')
    events=read('cache_ops') if not partial else []
    images={r['arm']:r for r in read('build_images')}
    measured=[]
    for item in sorted((ROOT/'code/v3/arms').glob('Z*.json')):
        label=item.stem
        info=json.loads(item.read_bytes())
        flags=info['flags']
        if not flags['PASS']&8:continue
        assert flags['CACHE'] and not flags['CUT'] and not flags['SPLIT']
        spec=info['overlays'][seed.H]
        assert sha(src.read_bytes())==spec['sha256']
        selected=[e for e in events if e['arm'][:-1]==label]
        assert all(e['op']=='hit' and e['bytes']==str(v['bytes']) for e in selected)
        measured.append(label)
        if label in images and not (ROOT/'evidence/PUBLIC.json').is_file():
            file=one(RAW.glob('*/'+label+'.bin'))
            blob=file.read_bytes()
            assert sha(blob)==images[label]['full']
            assert parts[0] in blob
        if label in ['ZCA','ZCLA'] and not partial:
            assert any(z['step']=='1' for z in selected)
    records=[]
    for label in ['ZP0','ZTP']+([] if partial else ['ZCL','ZCA','ZCLA']):
        rows=[r for r in raw if r['arm']==label]
        assert len(rows)==4 and {r['test'] for r in rows}==set('0123')
        for r in rows:
            assert r['img']==v['sha'] and r['key']==v['boundary']
            records.append(dict(arm=label,test=r['test'],archive=int(label in measured),
                descriptor=v['sha'],layout=v['boundary'],program=r['program'],invocations=r['invocations'],
                calls_hit=sum(e['arm'][:-1]==label and e['op']=='hit' for e in events)))
    if not partial:write('linked_images',records)
    print('Static program match',measured,len(records))
if __name__=='__main__':run('--partial' in sys.argv)
