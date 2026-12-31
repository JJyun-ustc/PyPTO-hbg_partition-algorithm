"""Match the queued preregistration to measured orders and pin pre-board runtime receipts."""
from common import *
import shlex,interrupted
sys.path.insert(0,str(ROOT/'code/v3'))
from prior import contract,recipe
from series import ORDER,resolve
def check(strict=True):
    plans={v['id']:v for v in json.loads((ROOT/'analysis/orders.json').read_bytes())}
    images={r['arm']:r for r in read('build_images')}
    queue=json.loads((ROOT/'logs/queue.json').read_bytes())
    job={j['tag']:i for i,j in enumerate(queue)}
    known=set();reports=[]
    for j in queue:
        if j.get('status')!='completed (exit=0)':continue
        cmd=shlex.split(shlex.split(j['lex'])[-1])
        if cmd[:2]!=['bash','code/v3/prior.sh']:continue
        tag=j['tag']
        path=RAW/tag/'binding.json'
        if not strict and not path.exists():continue
        rec=json.loads(path.read_bytes())
        file=ROOT/'code/v3/plans'/(tag+'.json')
        prior=json.loads(file.read_bytes())
        assert contract(prior,tag) and tag==rec['tag'] and sha(file.read_bytes())==rec['plan']
        binaries=rec['binaries']
        if prior['binary']:
            assert sorted(binaries)==recipe(prior)
            for b,v in binaries.items():
                assert images[b]['source_list']==v['manifest'] and images[b]['stamp']==v['receipt']
                assert images[b]['key']==v['key'] and job[images[b]['build_tag']]<job[tag]
        else:assert binaries=={}
        for sp in prior['designs']:
            key=sp['id']
            assert key not in known
            known.add(key)
            resolve(sp)
            saved=plans[key]
            assert interrupted.apply(sp)==dict(saved,rows=saved['rows'][:len(sp['rows'])])
            if strict:
                for x in saved['rows']:
                    if x['tag'] not in job:
                        assert tag=='pinValidation' and key not in {'upstream','separate','crosss','transfers'}
                        continue
                    assert job[tag]<job[x['tag']]
                    assert j['finished_check']<=queue[job[x['tag']]]['submitted']
            reports.append(dict(freeze=tag,stage=prior['stage'],group=key,initial=len(sp['rows']),
                    ran=sum(x['tag']in job for x in saved['rows']),arms=' '.join(sp['arms']),binaries=len(binaries),sha=rec['plan']))
    # The initial screens already underway before the queue-side pin reader
    # used the reviewed design, local order declarations and final raw task census.
    early={'fx','rt','bb','mp','mt','top'}
    if strict:
        assert set(plans)==early|known and not early&known,(set(plans)-known-early,known)
        write('predeclared',reports)
    print('Queued preregistrations',len(reports))
if __name__=='__main__':check('--partial' not in sys.argv)
