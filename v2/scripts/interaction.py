"""Post-hoc difference of differences for the registered 2x2 matching / help comparison."""
from common import *
def interaction():
    by=defaultdict(dict)
    for r in rows('processes'):
        if not r['family'].startswith('a'):continue
        by[r['tag']][r['label']]=r
    out=[]
    for tag,group in by.items():
        for k in ('dev_p50','wall_p50'):
            G,M,A,D=(float(group[z+'6'][k])*1000 for z in 'GMAD')
            # Positive means each mechanism's observed saving is smaller with the other active.
            a=(G-M)-(A-D)
            b=(G-A)-(M-D)
            assert abs(a-b)<1e-8
            out.append(dict(tag=tag,metric=k,match_local=G-M,match_help=A-D,
                help_nomatch=G-A,help_match=M-D,overlap_us=a))
    write('interaction',out)
if __name__=='__main__':interaction()
