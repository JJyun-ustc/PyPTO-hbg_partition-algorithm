"""Within-row 4T -> 6T differences on identical recipes, including exploratory pairs."""
from common import *
import series
def report():
    fields=series.KPI
    stats=[];raw=[]
    observations=read('trial_process_us')
    samples=groups(observations,['batch'])
    for spec in json.loads(series.ORDER.read_bytes()):
        if (spec['id'],) not in samples:continue
        bytag=groups(samples[spec['id'],],['tag'])
        x=spec['arms']
        for v in x:
            w=v[:-1]+'6'
            if v[-1]!='4' or w not in x:continue
            pre=int([v,w] in spec['pairs'] or [w,v] in spec['pairs'])
            base=dict(batch=spec['id'],kind=spec['kind'],shape=spec['shape'],declared=pre)
            data=[]
            for z in spec['rows']:
                if not {v,w}<=set(z['order']):continue
                actual=bytag[z['tag'],]
                assert [row['arm'] for row in actual]==z['order']
                data.append({r['arm']:dict(r,**{k:float(r[k]) for k in fields}) for r in actual})
            assert len(data)>=2
            s,r=series.paired(data,v,w,fields)
            stats.extend(dict(base,**y) for y in s)
            raw.extend(dict(base,**y) for y in r)
    write('width_pairs',stats)
    write('width_rows',raw)
    print('Width comparisons',len(stats)//len(fields),'matched rows',len(raw)//len(fields))
if __name__=='__main__':report()
