"""Optional offline edition of the four reviewed reports. Build with Pandoc 3.8 + Python 3.10+."""
from pathlib import Path
import hashlib, html, re, subprocess
from urllib.parse import unquote
from collections import Counter
BASE=Path(__file__).resolve().parents[1]
HERE=Path(__file__).resolve().parent
files=[next(BASE.glob('0'+str(i)+'_*.md')) for i in range(1,5)]
labels=['初版与文献','架构设计','实验报告','评审记录']
dests=['d'+str(i) for i in range(1,5)]
alias=dict(zip([f.name for f in files],dests))
esc=html.escape
plain=lambda s:html.unescape(re.sub(r'<[^>]+>','',s)).strip()

def flow(code):
    """Render the one documented lowering diagram using the labels and edge set in the source."""
    labels={k:esc(x) for k,x in re.findall(r'([A-J])\["(.*?)"\]',code)}
    links=[]
    for l in code.splitlines():
        if '-->' in l:
            a,b=l.split('-->')
            links.append((a.strip()[0],b.split('|')[-1].strip()[0]))
    assert links==list(zip('ABCDEFGHIIDHJ','BCDEFGHIIHJJI'))
    assert len(labels)==10 and labels['J']=='原 HBG 的 MIX 集合启动及实际完成'
    out=['<div class="flow" tabindex="0"><svg viewBox="0 0 840 762" role="img" aria-label="带容量约束的释放集合，从图级到实际完成。选择 M1 至 M8 查看对应实现。">',
         '<defs><marker id="arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10Z" fill="#377870"/></marker></defs>']
    def edge(d):out.append(f'<path stroke="#377870" d="{d}" stroke-width="2.2" fill="none" marker-end="url(#arr)"/>')
    def text(x,y,s,style=''):
        out.append(f'<text class="{style}" x="{x}" y="{y}" text-anchor="middle">{s}</text>')
    for i,k in enumerate('ABCDEFGHI'):
        y=18+76*i
        if i:edge(f'M266 {y-30}v26')
        prefix,label=labels[k].split('　')
        if i:out.append(f'<a href="#d2-m{i}" aria-label="{prefix} {label}">')
        out.append(f'<rect class="node" x="52" y="{y}" rx="7" width="428" height="46" />')
        text(92,y+29,prefix,'k')
        text(286,y+29,label)
        if i:out.append('</a>')
    edge('M480 269H682V375')
    text(592,258,'同步组','desc')
    edge('M480 573H620V474')
    text(554,545,'外部就绪且','desc')
    text(554,564,'MIX 已绑定','desc')
    out.append('<rect x="548" y="380" width="268" height="90" rx="8" fill="#10334c"/>')
    text(682,418,'原 HBG 的 MIX','mix')
    text(682,445,'集合启动及实际完成','mix')
    edge('M772 470V649H484')
    text(689,638,'全部完成后','desc')
    edge('M173 672V701H19V573H48')
    text(163,727,'排空后进入下一层','desc')
    edge('M325 672V703H449V676')
    text(390,727,'最后一个具名贡献','desc')
    out.append('</svg></div><details><summary>查看原始 Mermaid 流程图定义</summary><pre>'+esc(code.strip())+'</pre></details>')
    return ''.join(out)

def convert(idx,p):
    raw=p.read_text(encoding='utf8')
    body=raw.replace('<a id="reproduce"></a>\n','')
    body=re.sub(r'\{\\rm\s+([A-Za-z0-9]+)\}',lambda m:'{\\mathrm{'+m[1]+'}}',body)
    fmt='markdown+tex_math_dollars+pipe_tables+fenced_code_blocks+raw_html-smart-implicit_figures-definition_lists'
    cmd=['pandoc','-f',fmt,'-t','html5','--mathml','--wrap=none','--syntax-highlighting=none']
    run=subprocess.run(cmd,input=body,encoding='utf8',capture_output=True)
    if run.stderr or run.returncode:raise RuntimeError(run.stderr)
    article=run.stdout
    assert not re.search(r'<span class="math ',article)
    assert len(re.findall(r'<a [^>]*href=',article))+article.count('<img ')==raw.count(']('),(p,article.count('<a '),raw.count(']('))
    assert article.count('<h2 ')==len(re.findall('^## ',raw,re.M))
    assert article.count('<table')==len(re.findall(r'^\|\s*:?-{2,}',raw,re.M))
    if '~~~mermaid' in body:
        code=body.split('~~~mermaid\n')[1].split('~~~')[0]
        article=re.sub('<pre class="mermaid">.*?</pre>',lambda _:flow(code),article,flags=re.S)
    article=re.sub(r'<colgroup>.*?</colgroup>','',article,flags=re.S)
    article=re.sub('<table[^>]*>','<div class="table-scroll" tabindex="0"><table>',article).replace('</table>','</table></div>')
    article=re.sub(r'<a href="(https?://[^"]+)"',r'<a target="_blank" rel="noreferrer noopener" href="\1"',article)
    for key,doc in alias.items():
        article=article.replace('href="'+key+'"','href="#'+doc+'"')
        article=article.replace('href="'+key+'#reproduce"','href="#d3-reproduce"')
    article=article.replace('href="#reproduce"','href="#d3-reproduce"')
    prefix=dests[idx]
    seq=0
    def head(m):
        nonlocal seq
        seq+=1
        n,title=m.groups()
        txt=plain(title)
        key=prefix+'-s'+str(seq)
        if n=='1':
            title=re.sub(r'^0\d[\s　]+','',title)
        if idx==1 and n=='3' and re.match('^M[1-8]',txt):key=prefix+'-'+txt[:2].lower()
        if idx==2 and n=='2' and txt.startswith('8'):key=prefix+'-reproduce'
        if idx==0 and n=='3' and txt.startswith('9'):key='papers'
        if idx==0 and n=='5':key='lit-'+txt[:3].lower()
        return f'<h{n} id="{key}">{title}</h{n}>'
    article=re.sub(r'<h([1-5]) [^>]+>(.*?)</h\1>',head,article)
    if idx==0:
        def paper(m):
            which=m[1]
            return '<section class="paper" data-group="'+which[0]+'">'+m[0]+'</section>\n'
        article=re.sub(r'<h5 id="lit-([tae]\d\d)">.*?(?=<h[1-5] |\Z)',paper,article,flags=re.S)
        assert article.count('class="paper"')==64
        controls=('<div id="tools"><input id="filter" aria-label="检索论文和精读记录" type="search" placeholder="搜索标题、作者、机制或 HBG 适用边界">'
                  '<div class="groups" role="group" aria-label="按论文方向筛选">'+
                  ''.join('<button data-g="'+k+'" type="button">'+v+'</button>' for k,v in zip(('*','t','a','e'),('全部','理论','算法','工程')))+
                  '</div><span id="count" aria-live="polite">64 / 64 篇</span></div>')
        article=article.replace('<h3 id="papers">论文精读记录</h3>','<h3 id="papers">论文精读记录</h3>'+controls)
        article=re.sub(r'(<h3 id="papers">.*?</h3>)(?!<div id="tools">)',lambda m:m[0]+controls,article,flags=0)
        assert article.count('id="tools"')==1
    sha=hashlib.sha256(p.read_bytes()).hexdigest()
    line=f'<div class="meta"><span>0{idx+1}　/　{labels[idx]}</span><a href="{p.name}" title="SHA-256　{sha}">原始 Markdown ↗</a></div>'
    return f'<article id="{prefix}" data-name="{labels[idx]}" data-source="{p.name}" data-digest="{sha}">'+line+article+'</article>'

def main():
    assert __debug__
    data='\n'.join(convert(i,p) for i,p in enumerate(files))
    edition=(HERE/'reader.html.in').read_text(encoding='utf8').replace('__CHAPTERS__',data)
    ids=re.findall(r' id="([^"]+)"',edition)
    dup=[k for k,n in Counter(ids).items() if n>1]
    assert not dup,dup
    local=0
    for u in re.findall(r'\b(?:href|src)="([^"]+)"',edition):
        if u.startswith('https://') or u.startswith('http://'):continue
        if u.startswith('#'):
            assert u[1:] in ids,u
        else:
            q=(BASE/unquote(html.unescape(u).split('#')[0])).resolve()
            assert q.is_relative_to(BASE) and q.exists(),u
            local+=1
    dest=BASE/'read.html'
    dest.write_text(edition,encoding='utf8',newline='\n')
    print('Offline reading edition',len(ids),'anchors',local,'local targets',edition.count('<math '),'formulas',dest.stat().st_size,'bytes')
if __name__=='__main__':main()
