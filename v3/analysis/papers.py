"""Index checks operate offline. --local additionally verifies the privately held PDFs."""
from common import *
import difflib,unicodedata
LIB=ROOT/'literature'
def canonical(s):
    return ''.join(c for c in unicodedata.normalize('NFKD',s).casefold() if c.isalnum())
def preprint(v):
    return v['venue'].lower().startswith('arxiv')
def check(local=False,build=False):
    previous=json.loads((LIB/'v2_index.json').read_text(encoding='utf-8-sig'))
    assert len(previous)==64
    items=[]
    groups=['H','Q','X','R']
    for g in groups:
        arr=json.loads((LIB/(g+'.json')).read_text(encoding='utf-8-sig'))
        assert len(arr)==(19 if g=='R' else 13)
        assert [a['id'] for a in arr]==[g+str(i+1).zfill(2) for i in range(len(arr))]
        items+=arr
    if local:
        import pymupdf
        path=ROOT.parent/'HBG-6T-V2-1230/literature/sources.json'
        assert sha(path.read_bytes())=='3990a7a59c9ff2505e579e2a760562125cc0de315f0e9d9200f68755cf4f765c'
        assert previous==[{k:x[k] for k in previous[0]} for x in json.loads(path.read_bytes())]
    rows=[]
    for j,v in enumerate(items):
        i=v['id']
        seen=previous+items[:j]
        assert not any(v['sha256']==a['sha256'] or canonical(v['title'])==canonical(a['title']) or (v.get('doi') and v['doi'].casefold()==a.get('doi','').casefold()) for a in seen),i
        assert re.fullmatch('[0-9a-f]{64}',v['sha256']) and v['url'].startswith(('https://','http://'))
        assert len(v['loc'])>9 and v['pages']>3 and v['title'] and v['authors'] and v['venue']
        if local:
            f=ROOT/'tmp'/'papers'/i[0]/(i+'.pdf')
            assert sha(f.read_bytes())==v['sha256'],i
            with pymupdf.open(f) as doc:
                assert len(doc)==v['pages'],i
        n=len(re.findall('[\u3400-\u9fff]',''.join(v[k] for k in ('loc','mechanism','complexity','evidence','account','risk','falsify'))))
        assert n>=450,(i,n)
        def closest(others):
            return max((difflib.SequenceMatcher(None,canonical(v['title']),canonical(a['title']),autojunk=False).ratio(),a['id']) for a in others) if others else (0,'')
        ps,pid=closest(previous);s,ident=closest(items[:j])
        rows.append(dict(id=i,pages=v['pages'],han=n,prior=pid,v2_title_score=round(ps,5),this=ident,new_title_score=round(s,5),preprint=int(preprint(v)),sha256=v['sha256']))
    written=LIB/'sources.json'
    if build:put(written,json.dumps(items,ensure_ascii=False,indent=2)+'\n')
    assert json.loads(written.read_bytes())==items
    write('papers',rows)
    print(len(items),'papers',sum(v['pages'] for v in items),'pages',sum(preprint(v) for v in items),'preprints marked',
          sum(v['han'] for v in rows),'Han chars','related titles',[(r['id'],r['prior'],r['this']) for r in rows if max(r['v2_title_score'],r['new_title_score'])>.61])
    return items
def cards(items):
    intro=['## 10　逐篇方法、证据和反例\n',
       '页码按所链接 PDF 的文件页序。作者稿与出版页码不同时，按清单中的版本和哈希核对。复杂度中“自推”表示依据所列算法做的推导。每篇后半部的时段、适配约束和反证测试是对 HBG 的分析建议。它们与论文中的原实验分开。']
    for g,heading in zip('HQXR',['异构控制、发布与回收','准静态切口与随机工期','屏障、跨片进度与活跃内存','常驻、编译与跨界执行策略']):
        intro.append('### '+g+'　'+heading)
        for p in (p for p in items if p['id'].startswith(g)):
            def field(k):return p[k].replace('；','。').strip()
            link=' · [出版或登记页](https://doi.org/'+p['doi']+')' if p['doi'] else ''
            intro+=['#### '+p['id']+'　['+p['title'].replace('[','\\[').replace(']','\\]')+']('+p['url']+')',
                   f"{p['authors']} · {p['year']} · {p['venue']} · {p['pages']} 页"+link,
                   '**原文定位**　'+field('loc'),
                   '**方法**　'+field('mechanism'),
                   '**代价及边界**　'+field('complexity'),
                   '**原文证据**　'+field('evidence'),
                   '**对应时段**　'+field('account'),
                   '**移植约束**　'+field('risk'),
                   '**如何证伪**　'+field('falsify')]
    return '\n\n'.join(intro)+'\n'
if __name__=='__main__':
    items=check('--local' in sys.argv,'--build' in sys.argv)
    if '--build' in sys.argv:put(ROOT/'analysis/ch07.md',cards(items))
