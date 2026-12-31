"""Assemble the review record. Never rewrite the individual signed-off files."""
from pathlib import Path
import hashlib,re
ROOT=Path(__file__).resolve().parents[1]
DIR=ROOT/'review'
def read(name):
    return (DIR/name).read_text(encoding='utf8')
def build():
    names='g1r1 g1_response g1r2 g2a1 g2b1 g2a_response1 g2b_response1 g2a2 g2b2 g2a_response2 g2b_response2 g2a3 g2b3'.split()
    for x in ('g3r1','g3_response1','g3r2','g3_response2'):
        if (DIR/(x+'.md')).is_file():names.append(x)
    md=read('decisions.md')+'\n'+read('findings.md')+'\n'
    md+='## 原件指纹\n\n| 文件 | SHA-256 |\n|---|---|\n'
    for x in ['frozen/g2r1','frozen/g2r2','frozen/g2r3']+names:
        path=DIR/(x+'.md')
        md+=f'| [{x}](review/{x}.md) | ' + chr(96) + hashlib.sha256(path.read_bytes()).hexdigest()+chr(96)+' |\n'
    for x in names:
        v=read(x+'.md')
        v=re.sub(r'^(#+) ',r'#\1 ',v,flags=re.M)
        v=v.replace('](../','](').replace('](frozen/','](review/frozen/').replace('](g3audit/','](review/g3audit/').replace('](g3r1.md)','](review/g3r1.md)')
        md+='\n---\n\n'+v.rstrip()+'\n'
    return md
if __name__=='__main__':(ROOT/'04_review_and_rebuttal_log.md').write_bytes(build().encode())
