"""Restore the vector charts from numeric tables only."""
from common import *
from html import escape
FIG=Path(os.environ.get('V3_FIGURES',ROOT/'figures'))
def scene(w,h):
    elements=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">',
            '<style>text{font-family:Inter,"Segoe UI","Microsoft YaHei",sans-serif;font-variant-numeric:tabular-nums}</style>',
            f'<rect width="{w}" height="{h}" fill="#fff"/>']
    def line(x,y,u,v,c='#e0e6ec',d=''):
        elements.append(f'<line x1="{x}" y1="{y}" x2="{u}" y2="{v}" stroke="{c}" stroke-width="1.2" {d}/>')
    def rect(x,y,w,h,c):
        elements.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="2" fill="{c}"/>')
    def txt(x,y,s,size=16,c='#1d3449',weight=400,anchor='start'):
        elements.append(f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" font-weight="{weight}" fill="{c}" text-anchor="{anchor}">{escape(s)}</text>')
    def save(file):put(FIG/file,'\n'.join(elements+['</svg>','']))
    def polyline(points,color,width):
        elements.append(f'<polyline points="{points}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round"/>')
    save.polyline=polyline
    return line,rect,txt,save
def timeline():
    line,rect,txt,save=scene(1140,625)
    tbl=matrix(read('flow_role'),['arm','role'])
    txt(30,40,'首个 SiLU 提前，首个 Down 几乎未动',25,weight=700)
    txt(30,72,'从 MIX 末槽完成计时。横条表示第一块开始至最后一块完成的平均范围，包含内部空隙。',16,'#425f78')
    x=lambda v:132+1.34*v
    for n in range(0,601,100):
        line(x(n),126,x(n),536)
        txt(x(n),117,str(n),14,'#577287',anchor='middle')
    txt(971,117,'起点 — 终点 / µs',15,'#425f78',600)
    for i,(title,role) in enumerate([('O','O'),('Gate / Up','GateUp'),('SiLU','SiLU'),('Down','Down'),('DCR','DCR'),('QKV','QKV')]):
        y=143+i*67
        txt(27,y+21,title,17,weight=600)
        for j,a in enumerate(['F4','D4']):
            row=tbl[a,role]
            s=float(row['start']);v=float(row['finish'])
            color='#205b99' if j==0 else '#b94923'
            yy=y+j*21
            rect(x(s),yy,x(v)-x(s),13,color)
            txt(975,yy+12,f'{s:.1f} — {v:.1f}',15,color,600)
        if i<5:line(26,y+50,1108,y+50,'#eef2f6')
    for j,(a,c) in enumerate([('F4','#205b99'),('D2 4T','#b94923')]):
        xx=31+j*91
        rect(xx,559,18,12,c)
        txt(xx+24,571,a,16,c,600)
    txt(254,571,'每臂 16 次 L1 × 39 个稳态周期。仅列主算子，未绘准备、Cast 和汇合。',16,'#425f78')
    txt(31,601,'D2 4T 在末次 DCR 前平均启动 37.8 个投影块，末个 QKV 比 F4 早完成 10.3 µs。',16,'#1d3449',600)
    save('role_windows.svg')
if __name__=='__main__':timeline()
