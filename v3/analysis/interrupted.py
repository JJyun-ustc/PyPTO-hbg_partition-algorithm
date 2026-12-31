"""Require whole-row restarts with unchanged commands after two interrupted rows."""
from common import *
from grain import extract_calls
import shlex
NOTE=ROOT/'review/iterations/interrupted.json'
LOG=NOTE.with_name('aborted_prefix.json')
def collect():
    key=json.loads(NOTE.read_bytes())
    folder=ROOT/'evidence/excluded'/key['tag']
    data=(folder/'run.log').read_text(encoding='utf8')
    assert data.strip().endswith(key['blocked']) and 'FINISHED' not in data
    assert re.findall(r'^PASS (\w+) verify 25$',data,re.M)==key['completed']
    assert re.findall(r'^START (\w+) ',data,re.M)==key['completed']
    entries=[]
    for i,a in enumerate(key['completed'],1):
        p=folder/(str(i)+'_'+a)/'full.log'
        raw=p.read_bytes()
        calls=extract_calls(raw.decode('utf8',errors='replace'),dict(n=25))
        entries.append(dict(arm=a,hash=sha(raw),calls=calls))
    return dict(failed=key['tag'],code=2,reason=key['blocked'],run=sha((folder/'run.log').read_bytes()),entries=entries)
DIRECT=NOTE.with_name('direct_restart.json')
SAVED=NOTE.with_name('direct_interrupted.json')
def apply(plan):
    if plan['id']=='direct':
        key=json.loads(DIRECT.read_bytes())
        assert key['tag']=='directr0' and key['restart']=='directr0b' and key['missing']=='ZW24'
        assert plan['rows'][0]==dict(tag=key['tag'],order=key['order'])
        return dict(plan,rows=[dict(plan['rows'][0],tag=key['restart']),*plan['rows'][1:]])
    key=json.loads(NOTE.read_bytes())
    if plan['id']!='i1w':return plan
    assert key['tag']=='i1wr0' and key['restart']=='i1wr0b' and key['missing']=='ZW24'
    assert plan['rows'][0]==dict(tag=key['tag'],order=key['order'])
    return dict(plan,rows=[dict(plan['rows'][0],tag=key['restart']),*plan['rows'][1:]])
def check_initial(queue):
    key=json.loads(NOTE.read_bytes())
    jobs={j['tag']:i for i,j in enumerate(queue)}
    before=jobs[key['tag']];after=jobs[key['restart']]
    invalid=queue[before];valid=queue[after]
    assert invalid['status']=='completed (exit=2)' and valid['status']=='completed (exit=0)'
    assert invalid['dev'] and valid['dev']
    assert invalid['lex'].count(key['tag'])==1
    assert invalid['lex'].replace(key['tag'],key['restart'])==valid['lex']
    assert shlex.split(invalid['lex'])[-1].split()[7:-1]==key['order']
    assert key['order'][:2]==key['completed'] and key['order'][2]==key['missing']
    guards=[]
    for s in 'msdwe':
        idx=jobs[key['fixed']+s]
        assert before<idx<after and queue[idx]['status']=='completed (exit=0)'
        assert shlex.split(queue[idx]['lex'])[-1].split()[4:8]==['guard','3' if s=='e' else '2',s,key['missing']]
        guards.append(idx)
    assert [i for i in range(before+1,after) if queue[i]['dev']]==guards
    info=json.loads(LOG.read_bytes())
    if not (ROOT/'evidence/PUBLIC.json').exists():
        assert key['blocked'] in invalid['tail'] and collect()==info
        assert invalid['finished_check']<key['issued']<valid['submitted']
    assert info['failed']==key['tag'] and info['reason']==key['blocked']
    assert [z['arm'] for z in info['entries']]==key['completed']
    for q in info['entries']:
        assert [x['i'] for x in q['calls']]==list(range(1,26))
        assert all(abs(x['cycles']*20-round(x['device']*1000))<=1 for x in q['calls'])
    print('Excluded prefix',info['failed'],'2 processes, 50 calls. Whole-row repeat',key['restart'])
def failed_direct():
    key=json.loads(DIRECT.read_bytes())
    root=ROOT/'evidence/excluded'/key['tag']
    raw=(root/'run.log').read_bytes()
    data=raw.decode()
    assert data.strip().endswith(key['blocked']) and 'FINISHED' not in data
    assert re.findall(r'^PASS (\w+) verify 105$',data,re.M)==key['completed']
    assert re.findall(r'^START (\w+) ',data,re.M)==key['order'][:5]
    digests={f.relative_to(root).as_posix():sha(f.read_bytes()) for f in sorted(root.rglob('*')) if f.is_file()}
    assert len(digests)==50
    entries=[]
    for i,a in enumerate(key['completed'],1):
        p=root/(str(i)+'_'+a)
        buf=(p/'full.log').read_bytes()
        assert buf==(p/'stdout.log').read_bytes()+(p/'stderr.log').read_bytes()
        calls=extract_calls(buf.decode('utf8',errors='replace'),dict(n=105))
        entries.append(dict(arm=a,hash=sha(buf),calls=calls))
    bad=root/('5_'+key['missing'])
    msg=(bad/'stderr.log').read_bytes()
    assert not (bad/'full.log').read_bytes() and b'[HOSTLOG_DROPS]' in msg
    assert not (bad/'events.log').exists()
    return dict(failed=key['tag'],code=1,reason=key['blocked'],entries=entries,files=digests,
                partial=dict(arm=key['missing'],wall=msg.count(b'name=chip.run '),
                             device=msg.count(b'name=chip.run.runner_run.device_wall ')))
def check(queue):
    check_initial(queue)
    key=json.loads(DIRECT.read_bytes())
    jobs={j['tag']:i for i,j in enumerate(queue)}
    before=jobs[key['tag']];after=jobs[key['restart']]
    failed=queue[before];valid=queue[after]
    assert before<after and failed['dev'] and valid['dev']
    assert failed['status']=='completed (exit=1)' and valid['status']=='completed (exit=0)'
    assert not any(r['dev'] for r in queue[before+1:after])
    assert failed['lex'].count(key['tag'])==1 and failed['lex'].replace(key['tag'],key['restart'])==valid['lex']
    assert shlex.split(failed['lex'])[-1].split()[4:-1]==['verify','105','m',*key['order']]
    assert key['order'][:4]==key['completed'] and key['order'][4]==key['missing']
    info=json.loads(SAVED.read_bytes())
    if not (ROOT/'evidence/PUBLIC.json').exists():
        assert key['blocked'] in failed['tail'] and failed_direct()==info
        assert failed['finished_check']<key['issued']<valid['submitted']
    assert info['failed']==key['tag'] and info['reason']==key['blocked'] and len(info['files'])==50
    assert info['partial']==dict(arm='ZW24',wall=96,device=101)
    assert [e['arm'] for e in info['entries']]==key['completed']
    for i,q in enumerate(info['entries'],1):
        assert info['files'][str(i)+'_'+q['arm']+'/full.log']==q['hash']
        assert [x['i'] for x in q['calls']]==list(range(1,106))
        assert all(abs(x['cycles']*20-round(x['device']*1000))<=1 for x in q['calls'])
    print('Excluded',key['tag'],'4 complete workers plus incomplete fifth. Whole-row repeat',key['restart'])
if __name__=='__main__':check(json.loads((ROOT/'logs/queue.json').read_bytes()))
