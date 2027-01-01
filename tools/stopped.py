"""Recover the interrupted single-block fragment. Never merge with later trials."""
from pathlib import Path
import collections,sys,json,statistics as st
sys.path.insert(0,"tools")
from evidence import *
from run_study import disk_plan,verify_receipt
prior=ROOT/'raw/study1'
prev=sha(prior/'design.json')
by=[]
for job in disk_plan():
 d=prior/f"{job['job']:04d}"
 if not d.exists():break
 receipt,prev=verify_receipt(d,job,prev)
 r=receipt['job']
 a,b=parse(d,r["suite"],r["label"],r["level"],r["threads"],"timing",r["rounds"],r["shapes"].split(","))
 for shape in r['shapes'].split(','):
  calls=[x for x in a if x['shape']==shape]
  steady=calls[6:]
  fields=['wall','bind','publish','input','prepare','runner','device','release','chip']
  out={'job':r['job'],'arm':r['arm'],'suite':r['suite'],'shape':shape,'position':calls[0]['position'],'cold_wall_ms':calls[0]['wall_ns']/1e6,'cold_bind_ms':calls[0]['bind_ns']/1e6}
  for col in fields:out[col+'_ms']=st.median(float(x[col+'_ns'] or 0) for x in steady)/1e6
  for col in ['hit','observed_prepared_m','observed_skipped','observed_changes','image','work','scratch']:out[col]=sum([int(x.get(col) or 0) for x in steady])/len(steady)
  by.append(out)
insist(len(by)==172 and len(list(prior.glob("*/receipt.json")))==33,"interrupted population")
print(len(by),'configurations',len(by)*107,'calls')
csvout(ROOT/'results/stopped/cells.csv',by)
