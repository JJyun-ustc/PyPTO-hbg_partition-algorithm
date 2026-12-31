"""Page-fault accounting on replay of real orchestration with synthetic pointers."""
import shlex
from common import *
STEPS=['construct','task_allocator','fanins','map_prefix','buckets','entries',
       'free_list','heads','reset','epilogue']
def check(text,labels,images,job):
    assert text.endswith('MEASURED '+job+'\n')
    seen=[];out=[];touch=[];arm=None
    for line in text.splitlines():
        if not line:continue
        op,*fields=line.split()
        if op=='SYMBOLIC':
            assert arm is None
            arm,digest=fields
            assert images[arm]==digest
            seen.append(arm)
            case=0;step=10
        elif op=='PAGES':
            assert step==10
            n,ext,page,entry,buckets,pool,high,live=map(int,fields)
            assert (n,ext)==[(16384,0),(16384,1),(256,0),(256,1)][case]
            assert page>=4096 and not page&(page-1) and pool>=high>=live>=0
            dims=dict(tag=job,arm=arm,capacity=n,ext=ext,page=page,entry=entry,
                      buckets=buckets,pool=pool,high=high,live=live,pool_pages=(pool*entry+page-1)//page)
            step=0;case+=1
        elif op=='PAGE':
            index,wall,cpu,fault,major,vol,pre=map(int,fields)
            assert index==step+1 and min(wall,cpu,fault,major,vol,pre)>=0
            out.append(dict(**dims,stage=STEPS[step],wall=wall/1000,cpu=cpu/1000,
                            faults=fault,major=major,vol=vol,preempt=pre))
            step+=1
        elif op=='RESIDENT':
            n,ext,num,pages,present,vma,anon=map(int,fields)
            assert job.startswith('resid') and num==len(touch)%2+1
            assert 0<=present<=pages and 0<=anon<=vma
            assert (n,ext)==[(16384,0),(16384,1),(256,0),(256,1)][(len(touch)//2)%4]
            touch.append(dict(tag=job,arm=arm,capacity=n,ext=ext,at='init' if num==1 else 'recorded',
                              pages=pages,present=present,vma_kib=vma,covering_anon_huge_kib=anon))
        elif op=='PAGING':
            assert step==10 and case==4 and fields==['PASS',arm]
            arm=None
    assert arm is None and seen==labels and len(out)==40*len(seen)
    assert len(touch)==(8*len(seen) if job.startswith('resid') else 0)
    return out,touch
def calculate():
    images={x['arm']:x['shell'] for x in read('build_images')}
    out=[];touch=[]
    for j in json.loads((ROOT/'logs/queue.json').read_bytes()):
        cmd=shlex.split(shlex.split(j['lex'])[-1])
        if j.get('status')!='completed (exit=0)' or cmd[:2]!=['bash','code/v3/observe_memory.sh']:continue
        assert not j['dev'] and cmd[2]==j['tag']
        p,r=check((RAW/j['tag']/'memory.log').read_text(),cmd[3:],images,j['tag'])
        out+=p;touch+=r
    assert out
    if touch:write('host_resident',touch)
    write('host_pages',out)
    print('Initialization stages',len(out))
if __name__=='__main__':calculate()
