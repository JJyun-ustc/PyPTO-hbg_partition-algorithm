"""Offline QuickJS checks of the shipped JavaScript using the actual inline data."""
from html.parser import HTMLParser
from pathlib import Path
import json
import quickjs

class DOM(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids=set()
        self.scripts=[]
        self.active=False
    def handle_starttag(self,tag,attrs):
        info=dict(attrs)
        if "id" in info:
            assert info["id"] not in self.ids
            self.ids.add(info["id"])
        if tag=="script":
            assert "src" not in info
            self.scripts.append("")
            self.active=True
        if tag in ("img","iframe","link"):
            raise ValueError("unexpected external resource")
    def handle_endtag(self,tag):
        if tag=="script":
            self.active=False
    def handle_data(self,data):
        if self.active:
            self.scripts[-1]+=data


def run(path):
    html=path.read_text()
    doc=DOM()
    doc.feed(html)
    doc.close()
    assert len(doc.scripts)==2
    data,script=doc.scripts
    assert len(json.loads(data)["runs"])==12122
    q=quickjs.Context()
    q.eval("""
    const controls={};
    function el(id) {
      return {id,innerHTML:'',textContent:'',value:'',buttons:[],querySelectorAll(sel){
        if(sel!=='button')throw Error(sel);
        this.buttons=Array.from(this.innerHTML.matchAll(/<button [^>]*?data-(index|scene)="([^"]+)"/g),
          m=>({dataset:{[m[1]]:m[2]}}));
        return this.buttons;
      }};
    }
    let clicked='',csv='';
    const document={getElementById(id){if(!controls[id])throw Error(id);return controls[id]},
      createElement(){return {click(){clicked=this.download}}}};
    class Blob {constructor(parts){csv=parts.join('')}}
    const URL={createObjectURL(){return 'fixture'},revokeObjectURL(){}};
    const window={scrollTo(){}};
    function setTimeout(fn){fn()}
    """)
    q.eval('for(let n of '+json.dumps(sorted(doc.ids))+') controls[n]=el(n)')
    q.eval('controls.data.textContent='+json.dumps(data))
    q.eval("controls.metric.value='wall';controls.block.value='both';controls.unit.value='step';controls.scope.value='steady'")
    q.eval(script)
    checked=q.eval("""
    (()=>{
       let tested=0;
       const req=(ok,msg)=>{if(!ok)throw Error(msg)};
       req(controls.all.buttons.length===21,'all scenes');
       for(let scene of Object.keys(data.names)){
         controls.scene.value=scene;
         for(let block of ['both','1','2']){
            for(let metric of ['wall','device','bind']){
              controls.block.value=block;
              controls.metric.value=metric;
              controls.unit.value=metric==='bind'?'call':'step';
              controls.scope.value=metric==='device'?'full':'steady';
              controls.metric.onchange();
              const n=(block==='both'?2:1)*(metric==='device'?29:25);
              req(controls.trace.innerHTML.split('<circle').length===n+1,'point count');
              for(let id of ['detail','all','trace','bars','deltas','stats','struct'])
                req(!/undefined|NaN|Infinity/.test(controls[id].innerHTML),id+' invalid number');
              req(controls.bars.buttons.length===group(scene,block).length,'series count');
              tested++;
            }
         }
         controls.bars.buttons[0].onclick();
         req(controls.traceTitle.textContent.startsWith(label(group(scene,'2')[0])),'row click');
         controls.save.onclick();
         req(clicked.endsWith('.csv') && csv.trim().split('\\n').length===1+group(scene,'2').length*29,'download');
       }
       controls.all.buttons[0].onclick();
       req(controls.scene.value==='qwen-m','jump');
       return tested;
    })()
    """)
    assert checked==189
    print("PASS",checked,"view combinations, 21 drilldowns, exports, raw point counts and cross-scene jump")


if __name__=="__main__":
    import sys
    run(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/"results/v41/index.html")
