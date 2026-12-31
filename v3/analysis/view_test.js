// Optional control-level test for the offline view. Node standard library only.
'use strict';
const fs=require('fs'),vm=require('vm'),assert=require('assert');
const html=fs.readFileSync(process.argv[2]||'figures/paired.html','utf8');
const elements={};
for(const [,name] of html.matchAll(/ id="([A-Za-z0-9]+)"/g)){
  assert(!elements[name]);
  elements[name]={value:'0',textContent:'',innerHTML:'',replaceChildren(...list){this.options=list;this.value=list[0].value}};
}
const facts=html.split('<script id="facts" type="application/json">')[1].split('</script>')[0];
elements.facts.textContent=facts;elements.metric.value='device';
const ctx=vm.createContext({document:{getElementById(k){return elements[k]}},Option:function(text,value){return {text,value}}});
vm.runInContext(html.split('<script>')[1].split('</script>')[0],ctx);
let count=0;
const data=JSON.parse(facts);
assert.equal(elements.set.options.length,data.length);
for(let i=0;i<data.length;i++){
  const g=data[i];elements.set.value=String(i);elements.set.onchange();
  for(let k=0;k<g.pairs.length;k++){
    elements.pair.value=String(k);elements.pair.onchange();
    const [x,y,metrics]=g.pairs[k],rs=g.rows.filter(r=>r[x]&&r[y]);
    for(const key of Object.keys(metrics)){
      elements.metric.value=key;elements.metric.onchange();
      const m=metrics[key];
      assert.equal(elements.wins.textContent,m.w+' / '+rs.length);
      assert(Math.abs(Number(elements.effect.textContent)-m.d)<=.0005001);
      for(const n of [1,Math.floor(g.n/2),g.n]){
        elements.n.value=String(n);elements.n.oninput();
        assert.equal(elements.at.textContent,n+' / '+g.n);
        assert(!/undefined|NaN|Infinity/.test(elements.plot.innerHTML+elements.now.innerHTML+elements.rows.innerHTML));
        const row=elements.rows.innerHTML.split('</tr>');
        assert.equal(row.length,rs.length+1);
        let vals=[];
        for(let j=0;j<rs.length;j++){
          const r=rs[j],v=(r[x].t[n-1]-r[y].t[n-1])/1e6;
          vals.push(v);
          const cells=row[j].match(/<td[^>]*>[^<]+/g);
          assert.equal(cells[0],'<td>'+r.tag);
          assert(Math.abs(Number(cells[5].split('>')[1])-v)<=.0005001);
        }
        const mid=vals.sort((a,b)=>a-b),z=(mid[(mid.length-1)>>1]+mid[mid.length>>1])/2;
        assert(Math.abs(Number(elements.now.innerHTML.match(/中位 ([-+.0-9]+) ms/)[1])-z)<=.0005001);
        count++;
      }
    }
  }
}
console.log('Control checks passed',count);
