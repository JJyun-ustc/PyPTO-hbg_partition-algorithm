"""An unsuccessful submission cannot silently vanish or become a ranked row."""
from common import *
def run(partial=False):
    data=json.loads((ROOT/'logs/queue.json').read_bytes())
    proof=json.loads((ROOT/'review/failures.json').read_bytes())
    all_tasks={j['tag']:i for i,j in enumerate(data)}
    known=set()
    out=[]
    for t,kind,replay,reason in proof:
        assert t not in known and kind and reason
        known.add(t)
        i=all_tasks[t]
        old=data[i]
        assert old['status'].startswith('completed (exit=') and old['status']!='completed (exit=0)'
        for ok in replay.split():
            k=all_tasks[ok]
            assert k>i and data[k]['dev']==old['dev'] and data[k]['status']=='completed (exit=0)'
        assert replay.split()
        out.append(dict(tag=t,execution='device' if old['dev'] else 'cpu',status=old['status'],
            category=kind,rerun=replay,disposition=reason))
    failed={j['tag'] for j in data if j.get('done') and j['status']!='completed (exit=0)'}
    assert known==failed,known^failed
    if not partial:
        orders=json.loads((ROOT/'analysis/orders.json').read_bytes())
        assert not known.intersection(x['tag'] for s in orders for x in s['rows'])
        assert not known.intersection(x['tag'] for x in read('run_receipts'))
        assert not known.intersection(x['tag'] for x in read('trial_process_us'))
    write('failures',out)
    print('Excluded and accounted for',len(out),'failed submissions')
if __name__=='__main__':run('--partial' in sys.argv)
