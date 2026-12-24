"""A knitted wallpaper, stitch by stitch: Norwegian lice on red wool, then bands of trees, reindeer and Selbu roses, as on a real yoke."""
import numpy as np, sys
from PIL import Image
sys.path.insert(0,'../icons'); from pixels import P
W,H=5184,3360; cw,ch=45,40; nx,ny=W//cw+3,H//ch+4; rng=np.random.default_rng(24)
pat=np.zeros((ny,nx),int); G=np.zeros(ny,int)                                       # colours: 0 red ground, 1 cream, 2 green, 3 gold, 4 dark ground
def put(rows,r0,off=0,key={'#':1,'o':2,'x':3,'r':5}):
    for i,s in enumerate(rows):
        for c in range(nx):
            v=s[(c+off)%len(s)]
            if v in key: pat[r0+i,c]=key[v]
B=ny-57                                                                                # the bands start here
for r in range(B-2):
    if r%6==1: pat[r,[(c) for c in range(nx) if (c+(3 if (r//6)%2 else 0))%6==0]]=1
put(["#.......","##.....#","###...##","####.###","########"],B-3)
pat[B+2:B+25]=4;
put(["#..."],B+3);
tree=[q.replace('o','x') for q in P['desktop']]; deer=P['travel']; dw=max(map(len,deer));
import textwrap
def norm(m): w=max(map(len,m)); return [q.ljust(w,'.') for q in m]
deer=[q.replace('x','r').replace('k','x') for q in deer]; tree,deer=norm(tree),norm(deer); hh=20; tree=['.'*len(tree[0])]*(hh-len(tree))+tree; deer=['.'*len(deer[0])]*(hh-len(deer))+deer
band=[('..'+a.replace('#','o')+'..'+b.replace('o','#')+'..'+b[::-1].replace('o','#')) for a,b in zip(tree,deer)]; L=len(band[0]); start=(nx-L*(nx//L+1))//2
put([b for b in band],B+4,off=(L*8-start-3)%L)
put(["#..."],B+24,off=2)
put(["########","####.###","###...##","##.....#","#..x...."],B+25)
R0=B+31; star=[]
for v in range(-8,9):                                                                  # Selbu rose: eight slanted petals with a dark line between them
    q=''
    for u in range(-9,9):
        x,y=abs(u),abs(v); lo,hi=min(x,y),max(x,y); q+='#' if 1<=lo<=4 and lo<hi<=lo+4 else ('x' if x+y<=1 or (9-x)+y<=1 else '.')
    star.append(q)
put(star,R0,off=2)
put(["#..x....","##.....#","###...##","####.###","########"],R0+18)
S=3; w,h=cw*S,int(ch*1.72)*S; yy,xx=np.mgrid[0:h,0:w]; X=(xx+.5)/w*2-1; Y=(yy+.5)/h      # one stitch: two legs of two-ply yarn leaning together
def stitch(seed):
    r=np.random.default_rng(seed); hgt=np.zeros((h,w)); tone=np.zeros((h,w)); A=np.zeros((h,w))
    for sg in(-1,1):
        cx=sg*(.13+.36*(1-Y)**.8); t=(X-cx)/.46; env=np.sqrt(np.clip(1-t*t,0,1)); cap=np.clip(np.minimum(Y/.14,(1-Y)/.12),0,1)**.5; e=env*cap
        ph=r.uniform(0,6.28); twist=.5+.5*np.sin((Y*2.1*np.pi*1.55+sg*t*1.35)*2+ph); fib=np.sin((Y*34+t*7*sg)+3*np.sin(Y*9+ph))*.5+.5
        v=e*(.70+.20*twist+.10*fib); light=.52+.42*(-t*.35+.35)+.22*(twist-.5)+.10*(fib-.5)-.38*(1-cap)-.34*(1-env)**1.4
        m=v>hgt; hgt[m]=v[m]; tone[m]=light[m]; A=np.maximum(A,np.clip(e*6,0,1))
    im=lambda q:np.asarray(Image.fromarray((np.clip(q,0,1.6)/1.6*65535).astype('uint16')).resize((w//S,h//S),Image.BOX)).astype(float)/65535*1.6
    return im(tone),im(A)
SS=[stitch(i) for i in range(40)]; col=np.array([[142,34,32],[238,230,214],[52,104,78],[222,166,72],[96,20,24],[214,60,44]],float)/255
out=np.zeros((H+200,W+200,3))+np.array([34,8,9])/255; wob=rng.normal(0,1,(ny,nx,2))
for r in range(ny):
    for c in range(nx):
        t,a=SS[rng.integers(40)]; k=pat[r,c]; y0=40+int((r-1)*ch+3.9*np.sin(c*.13+r*.05)+wob[r,c,0]*1.35); x0=40+int((c-1)*cw+3.6*np.sin(r*.17)+wob[r,c,1]*1.05)
        if y0<0 or x0<0 or y0+t.shape[0]>out.shape[0] or x0+t.shape[1]>out.shape[1]: continue
        g=1+rng.normal(0,.035); f=out[y0:y0+t.shape[0],x0:x0+t.shape[1]]; Lt=(t*1.42 if k in(0,2,4,5) else t*1.27)*g; f[:]=f*(1-a[...,None])+(col[k]*Lt[...,None])*a[...,None]
out=out[40:40+H,40:40+W]
import skia
s=skia.Surface(W,H); cv=s.getCanvas(); cv.clear(0); p=skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style)                     # stray fibres
for _ in range(26000):
    x,y=rng.uniform(0,W),rng.uniform(0,H); a=rng.uniform(0,6.28); l=rng.uniform(12,45); b=a+rng.normal(0,.9); base=out[int(y),int(x)]
    p.setStrokeWidth(rng.uniform(.75,1.65)); v=base*1.25+.08; p.setColor4f(skia.Color4f(*[float(min(1,q)) for q in v],float(rng.uniform(.10,.36))))
    q=skia.Path(); q.moveTo(x,y); q.quadTo(x+l*.5*np.cos(a),y+l*.5*np.sin(a),x+l*.5*np.cos(a)+l*.5*np.cos(b),y+l*.5*np.sin(a)+l*.5*np.sin(b)); cv.drawPath(q,p)
F=np.asarray(s.makeImageSnapshot().toarray(colorType=skia.kRGBA_8888_ColorType)).astype(float)/255; out=out*(1-F[...,3:])+F[...,:3]*F[...,3:]
from scipy.ndimage import gaussian_filter
fold=gaussian_filter(rng.normal(0,1,(H//24,W//24)),(9,14)); fold=np.asarray(Image.fromarray((fold/abs(fold).max()).astype('float32')).resize((W,H),Image.BICUBIC)); out*=1+.10*fold[...,None]
Image.fromarray((np.clip(out,0,1)*255).astype('uint8')).save(sys.argv[1])
