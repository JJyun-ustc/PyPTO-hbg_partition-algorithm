"""Check the reading index against 01. Optional --pdf-dir is read-only.

PDFs are not distributed. To verify one edition, save it from the linked
publisher or author's site as <k>.pdf. Use --key k to restrict the checks.
The recorded fingerprint refers to the version consulted for the page pointers.
"""
from pathlib import Path
from hashlib import sha256
import json, re, argparse, collections
ROOT=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--pdf-dir',type=Path)
    p.add_argument('--key',action='append')
    opt=p.parse_args()
    doc=(ROOT/'01_v1_diagnosis_and_literature.md').read_text(encoding='utf8')
    items=json.loads((ROOT/'literature/sources.json').read_text(encoding='utf8'))
    assert len(set(o['k'] for o in items))==len(items)==len(set(o['sha256'] for o in items))==len(set(o['id'] for o in items))
    c=collections.Counter()
    for o in items:
        i=o['id']
        assert len(re.findall('^##### '+i+'　',doc,re.M))==1,i
        part=doc.split('##### '+i+'　')[1].split('##### ')[0]
        assert all(o[x] in part for x in ['title','url','venue','loc','method','take','avoid']),i
        assert re.fullmatch('[0-9a-f]{64}',o['sha256']) and o['pages']>0
        if re.search('202[456]',o['venue']): c['recent']+=1
        c[o['group']]+=1
        if opt.pdf_dir and (not opt.key or o['k'] in opt.key):
            f=opt.pdf_dir/(o['k']+'.pdf')
            assert sha256(f.read_bytes()).hexdigest()==o['sha256'],f
            c['verified_files']+=1
    assert not opt.key or not set(opt.key)-{o['k'] for o in items}
    print('Unique publications',len(items),dict(c))
if __name__=='__main__':
    assert __debug__
    main()
