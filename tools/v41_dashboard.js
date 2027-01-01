"use strict";
const $=id=>document.getElementById(id), data=JSON.parse($('data').textContent);
const pick=id=>$(id).value, fmt=(x,n=4)=>Number(x).toFixed(n);
let selected="U-O4 6T";
const value=(row,metric)=>row[metric+'_ms']/(pick("unit")==="step"?row.steps:1);
const val=row=>value(row,pick("metric"));
const pct=(a,b)=>100*(1-b/a);
const badge=n=>n===null?"—":'<span class="'+(Math.abs(n)<.5?'':n>0?'good':'bad')+'">'+(n>=0?'+':'')+fmt(n,2)+'%'+(Math.abs(n)<.5?' ≈':'')+'</span>';
const table=(cols,body)=>'<table><thead><tr>'+cols.map(x=>'<th>'+x+'</th>').join('')+'</tr></thead><tbody>'+body.map(row=>'<tr>'+row.map(x=>'<td>'+x+'</td>').join('')+'</tr>').join('')+'</tbody></table>';
const label=r=>(r.label==='U'&&r.arm!=="Flat"?'U-':'')+r.arm+' '+r.threads+'T';
const group=(id,b)=>data.cells.filter(r=>r.scene===id&&String(r.block)===String(b));
const diff=(set,first,second)=>{const a=set.find(x=>label(x)===first),b=set.find(x=>label(x)===second);return a&&b?pct(val(a),val(b)):null};
const threads=set=>diff(set,"U-O4 4T","U-O4 6T");
const card=(title,num,note)=>'<div class="card"><small>'+title+'</small><strong>'+num+'</strong><p class="note">'+note+'</p></div>';
function inputRows(id){
  return data.runs.filter(q=>q[0]===id&&(pick('block')==='both'||String(q[1])===pick('block')));
}
function render(){
  const scene=pick("scene"),block=pick("block"),m=pick("metric"),set=group(scene,block),max=Math.max(...set.map(val));
  const chosen=set.find(r=>label(r)===selected)||set.find(r=>label(r)==="U-O4 6T");
  selected=label(chosen);
  const opt=set.find(x=>label(x)==="U-O4 6T");
  const tag=pick('unit')==='step'?'ms / 请求':'ms / 启动';
  $('title').textContent=data.names[scene]+'　·　'+tag;
  const share=opt.m_nonzero;
  $('stats').innerHTML=card('O4 · 6T · '+m,fmt(val(opt)),tag)+card('O4 · 6T 相对 4T',badge(threads(set)),'同一窗口的耗时降幅')+card('O4 · 6T · 墙钟吞吐',fmt(opt.requests_s,1),'请求 / 秒，K = '+opt.steps)+card('M 实际参与',share+' / '+opt.steady,'每次物化壳数中位数 '+fmt(opt.m_prepared,1));
  $('bars').innerHTML=set.map((r,i)=>'<button data-index="'+i+'" class="armrow '+(label(r)===selected?'active':'')+'" aria-pressed="'+(label(r)===selected)+'"><span>'+label(r)+'</span><span class="track"><i class="bar '+(r.threads===6?'six':'')+'" style="width:'+fmt(100*val(r)/max,3)+'%"></i></span><span class="num">'+fmt(val(r),5)+'</span></button>').join('');
  $('bars').querySelectorAll('button').forEach((el,i)=>el.onclick=()=>{selected=label(set[i]);render()});
  const matrix=[];
  for(let l=1;l<=4;l++){
    const pair=[4,6].map(t=>diff(set,'U-O'+(l-1)+' '+t+'T','U-O'+l+' '+t+'T'));
    if(pair.some(x=>x!==null)) matrix.push(['O'+(l-1)+' → O'+l,...pair.map(badge)]);
  }
  $('deltas').innerHTML=table(['级别','4T','6T'],matrix);
  const proof=data.audit.find(x=>x.scene===scene&&x.threads===6);
  $('struct').innerHTML=proof?'<div class="callout"><b>独立资格检查 · 6T</b><br>壳数 '+proof.graphs+'，逻辑节点 '+proof.nodes+'<br>跨壳 CSR　'+proof.csr2+' → '+proof.csr3+'<br>提前交付　'+proof.early2+' → '+proof.early3+'<br>模重命名　'+proof.renamed_bytes+' B，单独消边 '+proof.rename_removed+' 条</div><p class="note">两项箭头均为 O2 → O3。提前交付按相邻壳计数。结构计数不代表硬件重叠时间。</p>':'<div class="callout">该输入只有正式计时与数值回执，结构计数见 Qwen m。</div>';
  trace(chosen);
  const entries=Object.keys(data.names).map(id=>{
    const b1=threads(group(id,1)),b2=threads(group(id,2)),all=group(id,block);
    const a=all.find(x=>label(x)==="U-O4 4T"),b=all.find(x=>label(x)==="U-O4 6T");
    const paired=100*(1-Math.sqrt((1-b1/100)*(1-b2/100)));
    const decision=b1*b2<0?'↔':b1*threads(group(id,'both'))<0&&b2*threads(group(id,'both'))<0?'≠':'';
    return ['<button data-scene="'+id+'">'+data.names[id]+'</button>',fmt(val(a)),fmt(val(b)),badge(threads(all)),badge(b1),badge(b2),badge(paired),decision,b.m_nonzero+'/'+b.steady];
  });
  $('all').innerHTML=table(['场景','4T','6T','当前降幅','B1','B2','块内等权','差异','M 参与'],entries);
  $('all').querySelectorAll('button').forEach(el=>el.onclick=()=>{$('scene').value=el.dataset.scene;selected='U-O4 6T';render();window.scrollTo({top:0,behavior:'smooth'})});
}
function trace(chosen){
  const m=pick("metric"),n={wall:3,device:4,bind:5}[m],scale=pick("unit")==="step"?chosen.steps:1;
  const full=pick("scope")==="full",records=inputRows(chosen.id).filter(x=>full||x[2]>=4);
  const seq=records.map(x=>x[n]/1e6/scale);
  let low=Math.min(...seq),high=Math.max(...seq);
  const pad=Math.max((high-low)*.09,high*.0005,.000001);
  low=Math.max(0,low-pad);high+=pad;
  const x=i=>88+(i-(full?0:4))*758/(full?28:24);
  const y=v=>195-162*(v-low)/(high-low);
  const color=['','#245e91','#ad512a'];
  let drawing='<svg viewBox="0 0 890 243" role="img" aria-label="每次调用的窗口耗时">';
  if(full) drawing+='<rect x="76" width="'+(x(3.5)-76)+'" y="21" height="181" fill="#edf1f2"/>';
  for(let i=0;i<=4;i++){
    let v=low+(high-low)*i/4;
    drawing+='<path d="M80 '+y(v)+'H857" stroke="#d7e2e5"/><text text-anchor="end" x="70" y="'+(y(v)+4)+'">'+fmt(v,high<1?5:3)+'</text>';
  }
  for(let i=full?0:4;i<29;i+=4) drawing+='<text text-anchor="middle" x="'+x(i)+'" y="218">'+i+'</text>';
  for(let b of [1,2]){
    let points=records.filter(r=>r[1]===b);
    if(!points.length)continue;
    let pairs=points.map(q=>x(q[2])+','+y(q[n]/1e6/scale));
    drawing+='<polyline stroke="'+color[b]+'" stroke-width="1.8" fill="none" points="'+pairs.join(' ')+'"/>';
    for(const q of points){
      drawing+='<circle cx="'+x(q[2])+'" cy="'+y(q[n]/1e6/scale)+'" r="3.8" fill="'+color[b]+'" stroke="white" stroke-width="1.1"><title>B'+b+' · #'+q[2]+' · wall '+fmt(q[3]/1e6,6)+' · device '+fmt(q[4]/1e6,6)+' · bind '+fmt(q[5]/1e6,6)+' ms · M '+q[6]+'</title></circle>';
    }
  }
  drawing+='</svg>';
  $('traceTitle').textContent=selected+'　·　'+m+' 逐次计时';
  $('trace').innerHTML='<div class="legend"><span><i class="dot"></i>B1 正序</span><span><i class="dot six"></i>B2 逆序</span></div>'+drawing;
  let items=data.cells.filter(r=>r.id===chosen.id);
  $('detail').innerHTML=table(['数据','device ms','bind ms','wall ms','wall P95','runner 差额 ms','差额 > 5 ms','请求 / 秒','M 数中位'],items.map(r=>[r.block==='both'?'合并':'B'+r.block,...['device_ms','bind_ms','wall_ms','wall_p95_ms','runner_gap_ms'].map(k=>fmt(r[k],5)),r.gap_over_5ms+'/'+r.steady,fmt(r.requests_s,1),fmt(r.m_prepared,1)]));
}
$('scene').innerHTML=Object.keys(data.names).map(id=>'<option value="'+id+'">'+data.names[id]+'</option>').join('');
$('scene').value=data.initial;
for(const id of ['scene','metric','block','unit','scope']) $(id).onchange=render;
$('save').onclick=()=>{
  const index={};for(const x of data.cells)index[x.id]=x;
  const all=data.runs.filter(x=>index[x[0]].scene===pick('scene')&&(pick('block')==='both'||String(x[1])===pick('block')));
  const records=all.map(x=>[index[x[0]].suite,index[x[0]].shape,label(index[x[0]]),index[x[0]].steps,...x.slice(1)].join(','));
  const blob=new Blob(['suite,shape,arm,steps,block,index,wall_ns,device_ns,bind_ns,prepared_m,job,inv\n'+records.join('\n')+'\n'],{type:'text/csv'});
  const href=URL.createObjectURL(blob),a=document.createElement('a');
  a.href=href;a.download='HBG-v41-'+pick('scene')+'.csv';a.click();setTimeout(()=>URL.revokeObjectURL(href),1000);
};
render();
