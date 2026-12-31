"""Optional HTML typesetting of the four unabridged documents. Pandoc 3.8 at authoring time only."""
from pathlib import Path
from html import escape,unescape
from urllib.parse import unquote
import re,sys,hashlib,subprocess,json

ROOT=Path(__file__).resolve().parents[1]
DOCS=['01_v2_postmortem_F_autopsy_and_literature.md','02_v3_architecture_and_innovations.md',
      '03_v3_experiment_report.md','04_review_and_rebuttal_log.md']
NAMES=['复盘与文献','架构与实现','实机实验','评审与答辩']
def ident(i):return 'd'+str(i)
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def clean(s):return unescape(re.sub(r'<[^>]+>','',s)).strip()
def source_links(root,s):
    for target in re.findall(r'\s(?:href|src)="([^"]+)"',s):
        t=unquote(unescape(target))
        if t.startswith(('http://','https://','#')):continue
        path,_,frag=t.partition('#')
        q=root/path.split('?')[0]
        assert q.resolve().is_relative_to(root.resolve()) and q.exists(),target
        if re.fullmatch(r'L[0-9]+',frag):
            assert int(frag[1:])<=len(q.read_bytes().splitlines()),t
def check(root=ROOT):
    src=(root/'read.html').read_text(encoding='utf8')
    for i,f in enumerate(DOCS,1):
        mark=f'<article id="d{i}" data-source="{f}" data-digest="{digest(root/f)}"'
        assert src.count(mark)==1,f
        part=src.split(mark,1)[1].split('</article>',1)[0]
        md=(root/f).read_text(encoding='utf-8')
        assert part.count('<h')>=len(re.findall(r'^#{1,5} ',md,re.M))
        assert len(re.findall('<h[1-5] ',part))==len(re.findall(r'^#{1,5} ',md,re.M))
        assert part.count('<table>')==len(re.findall(r'^\|\s*:?-{2,}',md,re.M))
        assert len(re.findall(r'<a [^>]*href=',part))+part.count('<img ')==md.count('](')+1
    papers=json.loads((root/'literature/sources.json').read_bytes())
    assert sorted(re.findall('id="lit-([hqxr][0-9]{2})"',src))==sorted(x['id'].lower() for x in papers)
    ids=re.findall(r'\sid="([^"]+)"',src)
    assert len(ids)==len(set(ids)),[k for k in set(ids) if ids.count(k)>1][:12]
    assert not set(re.findall('href="#([^"]+)"',src))-set(ids)
    assert not re.search(r'<(?:link|script|img|iframe)\b[^>]* (?:href|src)="(?:https?:)?//',src)
    assert '<span class="math ' not in src
    assert not re.search(r'\s(src|href)="(?:javascript|data|file):',src,re.I)
    source_links(root,src)
    print('Reader',len(papers),'papers,',src.count('<table>'),'tables,',src.count('<math '),'math passages')
def convert(i,p):
    orig=p.read_text(encoding='utf8')
    # Preserve the published TeX source. Rewrite obsolete font switches only in HTML typesetting.
    md=re.sub(r'\{\\rm\s+([A-Za-z0-9]+)\}',lambda m:'{\\mathrm{'+m[1]+'}}',orig)
    fmt='markdown+tex_math_dollars+pipe_tables+fenced_code_blocks-raw_html-smart-implicit_figures-definition_lists'
    run=subprocess.run(['pandoc','-f',fmt,'-t','html5','--mathml','--wrap=none','--syntax-highlighting=none'],
                       input=md,encoding='utf-8',capture_output=True)
    if run.returncode or run.stderr:raise RuntimeError(run.stderr)
    s=run.stdout
    assert '<span class="math ' not in s
    s=re.sub(r'<colgroup>.*?</colgroup>','',s,flags=re.S)
    s=re.sub(r'<table[^>]*>','<div class="matrix" tabindex="0"><table>',s)
    s=s.replace('</table>','</table></div>')
    s=re.sub(r'<a href="(https?://[^"]+)"',r'<a rel="noreferrer noopener" target="_blank" href="\1"',s)
    def picture(m):
        name=m[1]
        path=p.parent/name
        attrs=''
        if path.suffix=='.svg' and path.is_file():
            head=path.read_text(encoding='utf-8')[:450]
            if size:=re.search(r'width="([0-9]+)" height="([0-9]+)"',head):attrs=' '+size[0]
        return '<img loading="lazy"'+attrs+' src="'+name+'"'
    s=re.sub(r'<img src="([^"]+)"',picture,s)
    for j,f in enumerate(DOCS,1):
        s=s.replace('href="'+f+'"','href="#d'+str(j)+'"')
        s=s.replace('href="'+f+'#1337用分配区间和实际指针同时约束分片核验"','href="#d2-13-37"')
    seq=0
    def title(m):
        nonlocal seq
        seq+=1
        level,body=m.groups()
        t=clean(body)
        tag=f'd{i}-s{seq}'
        if level!='1' and i!=4:
            if a:=re.match(r'^(\d+(?:\.\d+)*)(?:\s|　)',t):
                tag=f'd{i}-'+a[1].replace('.','-')
            if a:=re.match(r'^([HQXR]\d\d)(?:\s|　)',t):
                tag='lit-'+a[1].lower()
        return f'<h{level} id="{tag}">{body}</h{level}>'
    s=re.sub(r'<h([1-5])(?: [^>]*)?>(.*?)</h\1>',title,s)
    assert len(re.findall(r'<a [^>]*href=',s))+s.count('<img ')==orig.count('](')
    assert s.count('<table>')==len(re.findall(r'^\|\s*:?-{2,}',orig,re.M))
    assert seq==len(re.findall(r'^#{1,5} ',orig,re.M))
    return (f'<article id="d{i}" data-source="{p.name}" data-digest="{digest(p)}" data-name="{NAMES[i-1]}">'
            f'<div class="file"><span>0{i}　/　{NAMES[i-1]}</span><a href="{p.name}">原始 Markdown ↗</a></div>'+s+'</article>')
def build(root=ROOT,preview=False):
    t=(root/'scripts/reader.html.in').read_text(encoding='utf8')
    pages=[convert(i,root/f) for i,f in enumerate(DOCS,1)]
    assert t.count('<!----CONTENT---->')==1
    s=t.replace('<!----CONTENT---->','\n'.join(pages))
    path=root/('tmp/reader-preview.html' if preview else 'read.html')
    path.write_bytes(s.encode())
    if not preview:check(root)
    print('HTML bytes',path.stat().st_size)
if __name__=='__main__':
    if '--check' in sys.argv:check()
    else:build(preview='--preview' in sys.argv)
