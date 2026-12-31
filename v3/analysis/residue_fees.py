"""Per-head setup and split fees added to the exact finite-storage frontier.
Weighted units are not chip cycles. Check the limiting assignments plus one
countermodel when the setup inequality is removed.
"""
from common import *

def load(n,t):
    h=(n-1)*512+t
    two=(n//2)*512+t
    three=1024+(0 if n==5 else t)
    return h,two,three

def verify(n,t,A,B):
    # Condition is weak enough for an arbitrarily large common start cost.
    h,x,y=load(n,t)
    assert 2*x-h==t and 2*y>=x>y
    F=h+A;P=x+B;Q=y+B
    assert 2*P>=F and 2*Q>=P>Q
    for d in range(6):
        assert (2*d+1)*P>=d*F+P
        assert min(i*P+(4*d+1-2*i)*Q for i in range(2*d+1))>=d*F+Q
    for k,T in [(2,P),(3,Q)]:
        size=[512]*((n-1))+[t]
        spans=[sum(size[n*i//k:n*(i+1)//k])+B for i in range(k)]
        bins=[5*F+j for j in spans for _ in range(8)]+[5*F]*(24-8*k)
        assert len(bins)==24 and max(bins)==5*F+T and sum(bins)==120*F+8*(h+k*B)
    return F,P,Q

def counterexample():
    # 119 intact heads, 9 more heads each cut after 2 stacks. No recomputation.
    h,x,y=load(7,428)
    A=20000;B=0
    p=2*512;F=h+A
    bins=[4*F+9*(h-p+B)]+[5*F+p+B]*9+[5*F]*14
    assert len(bins)==24 and sum(bins)==119*F+9*h+18*B and 18*2816<=72256
    assert max(bins)<min(6*F,5*F+x+B,5*F+y+B)
    return dict(n=7,last=428,A=A,B=B,F=F,two=5*F+x+B,three=5*F+y+B,
                peak=max(bins),full=119,split=9,parts=18,packed=18*2816)

def run():
    trials=0
    for z in read('residue_all_t'):
        n,t=map(int,[z['n'],z['last']])
        assert load(n,t)==tuple(int(z[s]) for s in ('length','two','three'))
        for A,B in [(0,0),(100,100),(t,0),(2*347+t,347),(0,4096),(8821,8821)]:
            verify(n,t,A,B);trials+=1
    assert trials==6144
    results=[]
    for item in read('residue_limits'):
        n,t=int(item['n']),int(item['last'])
        h,x,y=load(n,t)
        assert y==int(item['R']) and h==int(item['H'])
        results.append(dict(shape=item['shape'],model=item['model'],n=n,t=t,H=h,c2=x,c3=y,
                 limit_A_minus_2B=t,J2_plus_B_minus_A=h-x,J3_plus_B_minus_A=h-y,
                 J3_minus_J2=x-y,per_stack_2=(h-x)/512,per_stack_3=(h-y)/512,
                 marginal_stack=(x-y)/512))
    assert len(results)==10
    write('residue_fees',results)
    write('residue_countermodel',[counterexample()])
    print('Setup certificates',trials,'fee envelopes',len(results),'countermodels 1')
if __name__=='__main__':run()
