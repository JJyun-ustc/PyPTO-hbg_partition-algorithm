"""Separate publication of all cut blocks, actual graph retirement and the real MIX release."""
from common import *
def calc():
    out=[];totals=[]
    for k,rs in groups(read('meter_wave'),['tag','arm','parent']).items():
        if len(rs)!=41:continue
        key=dict(zip(['tag','arm','parent'],k))
        r=[{t:round(float(w)*50) for t,w in v.items() if t not in key and w}
            for v in sorted(rs,key=lambda z:int(z['layer']))]
        enabled=any('certificate' in x for x in r)
        early=any(int(x['gated']) for x in rs)
        assert not early or enabled
        assert all(int(x['terms'])==((6 if int(x['layer'])<0 else 18) if enabled and int(x['layer'])<39 else 0) for x in rs)
        assert all(int(x['blocks'])==(73 if enabled and int(x['layer'])<39 else 0) for x in rs)
        assert all(int(x['gated'])==(72 if early and int(x['layer'])>=0 else 0) for x in rs)
        cells=[]
        for i,(p,q) in enumerate(zip(r,r[1:])):
            assert q['layer']==50*i and p['retire']<=q['ext']<=q['ready']
            stages=dict(retire_to_ext=q['ext']-p['retire'],ext_to_R=q['ready']-q['ext'],
                R_to_start=q['start']-q['ready'],R_to_first=q['firstcmd']-q['ready'],
                stage_to_R=q['ready']-q['staged'],release_end=q['R_to_end'])
            if enabled:
                assert p['firstsink']<=p['lastsink']<=p['certificate']<=p['retire']
                stages.update(first_to_last=p['lastsink']-p['firstsink'],
                    last_to_cert=p['certificate']-p['lastsink'],
                    cert_to_retire=p['retire']-p['certificate'],cert_to_ext=q['ext']-p['certificate'],
                    cert_to_start=q['start']-p['certificate'],
                    cert_to_cmd=q['ready']+q['R_to_end']-p['certificate'])
                assert stages['cert_to_ext']==q['truth_after_certificate']
                assert q['last_sink_to_command']==stages['cert_to_cmd']+stages['last_to_cert']
            if early:
                # Exposure of a root, request to enqueue and true readiness are separate.
                assert p['certificate']<=q['exposed']<=q['syncTry']
                stages.update(cert_to_expose=q['exposed']-p['certificate'],
                    cert_to_try=q['syncTry']-p['certificate'],running_to_R=q['ready']-q['running'],
                    R_to_winner=q['winner']-q['ready'],register=q['bellN']-q['bell0'],
                    before=q['bell0']-q['winner'],drain=q['finish']-q['bellN'])
                assert stages['release_end']==stages['R_to_winner']+stages['before']+stages['register']
            data={n:x/50 for n,x in stages.items()}
            out.append(dict(**key,layer=i,**data))
            if i:cells.append(data)
        for col in cells[0]:
            a=[x[col] for x in cells]
            totals.append(dict(**key,interval=col,n=len(a),low=min(a),p50=median(a),p95=quantile(a),
                               high=max(a),total=math.fsum(a),positive=sum(x>0 for x in a)))
    write('certificate_window',out)
    write('certificate_summary',totals)
    print(len(out),'cut graph boundaries')
if __name__=='__main__':calc()
