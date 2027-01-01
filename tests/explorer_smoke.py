"""Optional headless filter test using the generated real tables and QuickJS.

Only the DOM interfaces used by report.js are supplied. This checks filtering
logic and interaction with the rendered data, not native browser layout.
"""
import argparse
from html.parser import HTMLParser
import json
from pathlib import Path

import quickjs

ROOT=Path(__file__).resolve().parents[1]


class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.selects={}
        self.cases=[]
        self.ids=[]
        self.code=""

    def handle_starttag(self,tag,attrs):
        self.current=tag
        fields=dict(attrs)
        if "id" in fields:
            self.ids.append(fields["id"])
        if tag=="select":
            self.select=fields["id"]
            self.selects[self.select]=[]
        if tag=="option":
            self.selects[self.select].append(fields["value"])
        if tag=="details":
            self.cases.append(dict(attrs=fields,display=[]))
        if tag=="tr" and "data-effect" in fields:
            self.cases[-1]["display"].append(fields)

    def handle_data(self,text):
        if self.current=="script":
            self.code+=text

    def handle_endtag(self,tag):
        self.current=None


# This small adapter lets the actual event handlers see the values serialized
# by the generator. No measured duration is supplied by the test code.
BINDINGS="""
const tabs = new Map();
const make = () => ({
    dataset:{}, children:{}, callbacks:{}, hidden:false, open:false,
    addEventListener(type, cb) {this.callbacks[type]=cb;},
    querySelector(tag) {return this.children[tag] || (this.children[tag]={});},
    classList:{toggle(){}}
});
for(const id of model.ids) tabs.set(id, make());
const document = {getElementById:id=>tabs.get(id)};
const field = id=>document.getElementById(id);
const panel = field('options');
const resetPanel = () => {
    for(const [id, options] of Object.entries(model.options)) {
        field(id).value=options[0];
        field(id).selectedOptions=[{textContent:options[0]}];
    }
    field('search').value='';
};
panel.reset=resetPanel;
resetPanel();
const records=model.cases.map(item=>{
    const a=make();
    a.dataset={key:item.attrs['data-key'],family:item.attrs['data-family'],pos:item.attrs['data-pos']};
    const rows=item.display.map(data=>{
        const row=make();
        row.dataset.effect=data['data-effect'];
        row.getAttribute=k=>data[k];
        return row;
    });
    a.querySelectorAll=()=>rows;
    a.children.summary=make();
    return a;
});
const order=[];
field('results').querySelectorAll=()=>records;
field('results').appendChild=entry=>order.push(Number(entry.dataset.pos));
const visible=()=>records.filter(e=>!e.hidden);
const inspect=(metric,contrast,family,filter,sort,word)=>{
    for(const [k,v] of Object.entries({metric,contrast,family,filter,sorting:sort,search:word})) field(k).value=v;
    order.length=0;
    panel.callbacks.input();
    return JSON.stringify(order.filter(i=>!records[i].hidden).map(i=>[i,Number(records[i].dataset.score)]));
};
"""


def check(path):
    p=Page()
    p.feed(path.read_text())
    p.close()
    assert p.code.strip()==(ROOT/"tools/report.js").read_text().strip()
    runtime=quickjs.Context()
    runtime.eval("const model="+json.dumps(dict(ids=p.ids,cases=p.cases,options=p.selects))+";")
    runtime.eval(BINDINGS)
    runtime.eval(p.code)
    assert runtime.eval("visible().length")==len(p.cases)
    examined=0

    def compare(metric,contrast,family="",criterion="all",order="design",word=""):
        nonlocal examined
        want=[]
        for i,case in enumerate(p.cases):
            if family and case["attrs"]["data-family"]!=family:
                continue
            if word.lower() not in case["attrs"]["data-key"]:
                continue
            for row in case["display"]:
                if row["data-effect"]!=contrast:
                    continue
                q,lo,hi,*_=json.loads(row["data-"+metric])
                matches={"negative":q<1,"adverse":q<=.995,"up":lo>1,"down":hi<1,
                         "inside":abs(q-1)<.005,"all":True}
                if matches[criterion]:
                    want.append([i,q])
        if order in ("low","high"):
            want.sort(key=lambda x:x[1],reverse=order=="high")
        args=json.dumps([metric,contrast,family,criterion,order,word])
        got=json.loads(runtime.eval("inspect(..."+args+")"))
        assert got==want,(metric,contrast,family,criterion,order,word)
        examined+=1

    for metric in p.selects["metric"]:
        for contrast in p.selects["contrast"]:
            compare(metric,contrast)
    metric,contrast=p.selects["metric"][0],p.selects["contrast"][0]
    for family in p.selects["family"]:
        for criterion in p.selects["filter"]:
            for order in p.selects["sorting"]:
                compare(metric,contrast,family,criterion,order)
    compare(metric,contrast,word="128X2X32")
    runtime.eval("field('open').callbacks.click()")
    assert runtime.eval("records.every(x => x.open === !x.hidden)")
    runtime.eval("field('close').callbacks.click()")
    assert runtime.eval("records.every(x=>!x.open)")
    runtime.eval("field('reset').callbacks.click()")
    assert runtime.eval("visible().length")==len(p.cases)
    print("QuickJS data and filter checks",examined,"cases plus open, close, reset. No browser layout test.")


if __name__=="__main__":
    arg=argparse.ArgumentParser()
    arg.add_argument("file",type=Path)
    check(arg.parse_args().file)
