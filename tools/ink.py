"""Minimal deterministic SVG primitives for technical figures (no external assets)."""
from html import escape
from math import hypot
from xml.etree import ElementTree as ET

INK="#102f44"
MUTED="#476071"
TEAL="#00776e"
TEAL_L="#dbf1eb"
ORANGE="#b74721"
ORANGE_L="#fce9db"
BLUE="#235b94"
BLUE_L="#e3effb"
GRAY="#f2f6f8"
GRID="#c7d5dc"
WHITE="#ffffff"
VIOLET="#66549d"


def n(x):
    return ("%0.3f"%float(x)).rstrip("0").rstrip(".")


class Sheet:
    def __init__(self,width,height,title,description):
        self.width,self.height=width,height
        self.body=[
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}" role="img" aria-labelledby="title desc">',
            '<title id="title">'+escape(title)+'</title>',
            '<desc id="desc">'+escape(description)+'</desc>']
        self.rect(0,0,width,height,WHITE)

    def rect(self,x,y,w,h,fill,edge="none",radius=0,stroke=1):
        assert w>=0 and h>=0
        self.body.append(f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}" rx="{radius}" fill="{fill}" stroke="{edge}" stroke-width="{n(stroke)}"/>')

    def text(self,x,y,s,size=18,color=INK,weight=400,align="start"):
        assert 0<=x<=self.width and 0<=y<=self.height
        font="Helvetica,Arial,sans-serif"
        self.body.append(f'<text x="{n(x)}" y="{n(y)}" font-family="{font}" font-size="{n(size)}" font-weight="{weight}" fill="{color}" text-anchor="{align}">{escape(str(s))}</text>')

    def dot(self,x,y,r,fill,edge="none",sw=1):
        self.body.append(f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r)}" fill="{fill}" stroke="{edge}" stroke-width="{n(sw)}"/>')

    def path(self,points,color=MUTED,width=2,fill="none",dash="",close=False):
        data="M"+" L".join(f"{n(x)} {n(y)}" for x,y in points)+(" Z" if close else "")
        extra=f' stroke-dasharray="{dash}"' if dash else ""
        self.body.append(f'<path d="{data}" fill="{fill}" stroke="{color}" stroke-width="{n(width)}" stroke-linecap="round" stroke-linejoin="round"{extra}/>')

    def line(self,x1,y1,x2,y2,color=GRID,width=1,dash=""):
        self.path([(x1,y1),(x2,y2)],color,width,dash=dash)

    def arrow(self,points,color=MUTED,width=2.3,tip=10):
        (x0,y0),(x,y)=points[-2:]
        d=hypot(x-x0,y-y0)
        assert d>=tip
        u,v=(x-x0)*tip/d,(y-y0)*tip/d
        self.path(list(points[:-1])+[(x-u*.7,y-v*.7)],color,width)
        self.path([(x,y),(x-u+v*.54,y-v-u*.54),(x-u-v*.54,y-v+u*.54)],"none",0,color,close=True)

    def badge(self,x,y,w,h,s,fill=GRAY,color=INK,size=17):
        self.rect(x,y,w,h,fill,radius=7)
        self.text(x+w/2,y+h/2+.34*size,s,size,color,700,"middle")

    def save(self,path):
        xml="\n".join(self.body+["</svg>",""])
        ET.fromstring(xml)
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_text(xml,encoding="utf-8")
