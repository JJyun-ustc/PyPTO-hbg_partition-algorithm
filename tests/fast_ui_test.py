"""Optional QuickJS check of the delivered controls with real cell data."""
import json
from html.parser import HTMLParser
from pathlib import Path

import quickjs

ROOT=Path(__file__).resolve().parents[1]


class Document(HTMLParser):
    def __init__(self):
        super().__init__()
        self.sections=[]
        self.menus={}
        self.script=""
        self.inside_script=False

    def handle_starttag(self,tag,attrs):
        a=dict(attrs)
        if tag=="script":self.inside_script=True
        if tag=="section":self.sections.append(dict(id=a["data-series"],tables=[],cells=[]))
        if tag=="table":self.sections[-1]["tables"].append([])
        if tag=="tr" and "data-family" in a:
            self.sections[-1]["tables"][-1].append(dict(family=a["data-family"],failed=a["data-failed"]))
        if tag=="td" and "data-measures" in a:
            self.sections[-1]["cells"].append(dict(level=a["data-level"],measures=a["data-measures"]))
        if tag=="select":
            self.current=a["id"]
            self.menus[self.current]=[]
        if tag=="option":
            self.menus[self.current].append(a["value"])

    def handle_endtag(self,tag):
        if tag=="script":self.inside_script=False

    def handle_data(self,text):
        if self.inside_script:self.script+=text


BINDINGS="""
function control() {
 return {callbacks:{},addEventListener(k,cb){this.callbacks[k]=cb;},selectedOptions:[{textContent:'label'}]};
}
const panel={};
for(const k of ['campaign','metric','filter','bad','reset']) panel[k]=control();
const sections=payload.sections.map(data=>{
 const cells=data.cells.map(d=>({dataset:d,append(el){this.sub=el;}}));
 const grids=data.tables.map(rows=>({nextElementSibling:{},rows:rows.map(d=>({dataset:d})),
   querySelectorAll(){return this.rows;}}));
 return {dataset:{series:data.id},cells,grids,querySelector(){return {};},querySelectorAll(key){
   if(key==='tbody tr') return grids.flatMap(g=>g.rows);
   if(key==='[data-measures]')return cells;
   if(key==='.scroll')return grids;
   throw Error(key);
 }};
});
const document={
 getElementById:n=>panel[n], createElement(){return {};},
 querySelectorAll(n){return n.startsWith('section')?sections:Object.values(panel);}
};
"""
TESTS="""
function ok(c){if(!c)throw Error('display mismatch');}
let n=0;
for (const candidate of payload.options.campaign) {
 for (const field of payload.options.metric) {
  for (const family of payload.options.filter) {
   for(const failure of [false,true]) {
    panel.campaign.value=candidate;panel.metric.value=field;panel.filter.value=family;panel.bad.checked=failure;
    panel.filter.callbacks.change();
    sections.forEach(s=>{
     ok(s.hidden===(candidate!=='all' && candidate!==s.dataset.series));
     if(s.hidden)return;
     for(const c of s.cells)ok(c.textContent===JSON.parse(c.dataset.measures)[field][0].toFixed(4));
     for(const t of s.grids){
      const shown=t.rows.filter(r=>!r.hidden);
      ok(t.nextElementSibling.hidden===(shown.length>0));
      t.rows.forEach(r=>ok(!r.hidden===((family==='all'||r.dataset.family===family)&&(!failure||r.dataset.failed==='1'))));
     }
    });
    ++n;
   }
  }
 }
}
panel.reset.callbacks.click();
ok(!sections[sections.length-1].hidden && !panel.bad.checked && panel.metric.value==='wall_ms');
n;
"""
if __name__=="__main__":
    doc=Document()
    doc.feed((ROOT/"results/fast/index.html").read_text())
    data=json.dumps(dict(sections=doc.sections,options=doc.menus))
    interpreter=quickjs.Context()
    count=interpreter.eval("const payload="+data+";"+BINDINGS+doc.script+TESTS)
    print(count,"filter states checked with",len(doc.sections),"screening runs, reset successful")
