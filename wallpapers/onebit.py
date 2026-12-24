"""A winter night in one bit, drawn at 864x560 dots like a 1984 Macintosh, then enlarged six times without smoothing."""
import numpy as np, numba as nb, sys
from PIL import Image
w,h=864,560; r=np.random.default_rng(1984)
def fb(x,s,o=5):
    g=np.random.default_rng(s).uniform(-1,1,4096); v=np.zeros_like(x,float); a=1.
    for k in range(o): i=np.floor(x).astype(int); f=x-i; f=f*f*(3-2*f); v+=a*(g[(i+k*97)%4096]*(1-f)+g[(i+1+k*97)%4096]*f); x=x*2.07; a*=.5
    return v
Y,X=np.mgrid[0:h,0:w].astype(float); mx,my,mr=612,150,58
d=np.hypot(X-mx,Y-my); g=np.clip(.03+.50*(Y/360)**2.2+.42*np.exp(-np.maximum(d-mr,0)/64),0,1)                  # sky with the glow of the moon
hard=np.full((h,w),-1)                                                                                          # 0 black, 1 white, -1 leave to the dither
hard[d<mr]=1
for (cx,cy,cr) in [(630,181,14),(596,186,6),(645,163,5)]: m=(np.hypot(X-cx,Y-cy)<cr); hard[m]=-1; g[m]=.80
for k in range(130):
    x,y=int(r.integers(4,w-4)),int(r.integers(4,250));
    if np.hypot(x-mx,y-my)>mr+50: hard[y,x]=1; g[y,x]=1
    if k<9 and np.hypot(x-mx,y-my)>120: hard[y-2:y+3,x]=1; hard[y,x-2:x+3]=1
def ridge(base,amp,sc,s,lit,dark,jag):
    x=np.arange(w); t=base-amp*(1-abs(fb(x/sc,s,6)))-jag*fb(x/9.,s+3,3); T=t[None,:]; m=Y>T
    sl=np.gradient(np.convolve(np.pad(t,6,'edge'),np.ones(13)/13,'valid')); u=(Y-T); n=fb((X*.9+u*1.6)/26.,s+9,4)+fb((X*.8-u*1.2)/17.,s+11,3)*.7
    shade=np.where(n+np.clip(-sl*2.2,-1,1)[None,:]*.9>0.1,lit,dark); shade=shade*np.clip(1-u/320,.4,1)+.12*np.clip(u/170,0,1); g[m]=shade[m]; hard[m]=-1; e=(u>0)&(u<1.3); hard[e]=1; return t
ridge(350,150,205.,23,.93,.20,3); ridge(374,70,120.,6,.62,.10,2.4)
hill=398-26*np.sin(np.arange(w)/w*3.1+.3)-7*fb(np.arange(w)/70.,8,3); m=Y>hill[None,:]; g[m]=np.clip(1.02-(Y-hill[None,:])/520-.10*fb((X+Y*2.4)/60.,21,3)*((Y-hill[None,:])/90),0,1)[m]; hard[m]=-1
# a frozen river that catches the moon
riv=570+150*np.sin((Y-400)/62.)*((Y-395)/170); wd=3+((Y-395)/165)**1.6*70; m=(Y>406)&(abs(X-riv)<wd); g[m]=np.clip(.16+.5*np.exp(-((X-riv)/(wd*.35+1))**2)*(fb((X+3*Y)/22.,77,2)*.5+fb(Y/2.6,78,2)*.6>-.25),0,1)[m]
def fir(x0,y1,H,seed):
    q=np.random.default_rng(seed); H=int(H); tiers=max(4,H//11); w0=H*.27
    for y in range(max(0,y1-H),y1):
        t=(y-(y1-H))/H; k=t*tiers; f=k-int(k); hw=w0*((int(k)+.35+.95*f)/tiers)**.92+q.uniform(-.8,.8); a,b=int(x0-hw+q.uniform(-1,1)),int(x0+hw+q.uniform(-1,1))
        a0,b0=max(0,a),min(w,b+1);
        if b0<=a0: continue
        hard[y,a0:b0]=0
        if f<.46:                                                        # snow lies on top of every tier, more on the side of the moon
            n=int((b-a)*(.5-f)*.95); s0=int(x0-hw*.55+q.integers(-2,3))
            for i in range(s0,s0+n):
                if 0<=i<w and q.random()<.9-.9*f: hard[y,i]=1
            if b0-2>a0 and q.random()<.8: hard[y,b0-2]=1
    hard[y1:y1+4,max(0,x0-2):x0+2]=0
    for i in range(int(H*.34)):
        yy=y1+3+i//5; xx=x0-i
        if 0<=yy<h and 0<=xx<w and i%2==0: hard[yy,max(0,xx-2):xx+1]=0
L=[]
for i in range(74): x=int(r.uniform(-10,w+10)); b=float(np.interp(x,np.arange(w),hill)); L.append((x,int(b+r.uniform(0,9)),r.uniform(16,38)))
for x,y,H in [(60,470,150),(112,492,196),(172,476,124),(214,500,92),(24,520,210),(792,478,142),(842,506,206),(744,462,86),(708,470,58),(300,452,54),(330,456,40),(476,446,46)]: L.append((x,y,H))
for i,(x,y,H) in enumerate(sorted(L,key=lambda q:q[1])): fir(x,y,H,i)
def box(x,y,ww,hh,v): hard[y:y+hh,x:x+ww]=v
cx,cy=398,446                                                            # the cabin
box(cx,cy-24,58,26,0);
for i in range(24): a=cx-7+i; b=cx+65-i; y=cy-24-i; hard[y,a:b]=1; hard[y,a]=0; hard[y,b-1]=0
for j in range(3,24,4): hard[cy-24+j,cx:cx+58:3]=1
box(cx+9,cy-17,12,11,1); hard[cy-17:cy-6,cx+15]=0; hard[cy-12,cx+9:cx+21]=0; box(cx+34,cy-18,12,20,1); box(cx+36,cy-16,8,18,0); hard[cy-8,cx+42]=1; box(cx+44,cy-60,8,18,0); hard[cy-61,cx+43:cx+53]=1; hard[cy-62,cx+43:cx+53]=1; hard[cy-24,cx-7:cx+65]=0
for i in range(95):
    x=int(cx+48+9*np.sin(i/13.)+i*.33+r.normal(0,1.4+i*.05)); y=cy-64-i
    if 0<y<h and r.random()<1-i/150: hard[y,x:x+2]=1
for i in range(15): hard[cy+2+i*3+(i%2),cx+38-int(i*i*.35)-(i%2)*3:cx+40-int(i*i*.35)-(i%2)*3]=0   # footsteps
SL=["........................#...#...............#...#...............#...#..","......##................##.##...............##.##...............##.##..","..#..####................###.................###.................###...","..#.#####.................##..................##..................##...","..#######...#..............###.................###.................###.","..#############..........#####...............#####...............#####.",".##############....############......############......############....","..############################################.#################.......","..############.........########..........########..........########.....","...##########..........#......#..........#......#..........#......#....","....#......#..........#........#........#........#........#........#...","..############.......#..........#......#..........#......#..........#..",".#............#........................................................"]
for j,q in enumerate(SL):                                                                                           # it climbs from left to right, one dot up for every nine across
    for i,v in enumerate(q):
        if v=='#': y=143+j-i//9; x=576+i; hard[y,x]=0
tx,ty=508,492                                                                                                       # the lit fir: lights are white dots in the black, with a star on top
fir(tx,ty,84,5000)
for i in range(1,8):
    t=i/8; y=int(ty-84+84*t); a=84*.27*t**.92*.8
    for u in np.linspace(-1,1,2+i//2): x=int(tx+u*a+(i%2)*2); hard[y:y+2,x:x+2]=1; hard[y+2,x:x+2]=0; hard[y-1,x:x+2]=0
hard[ty-95:ty-82,tx]=1; hard[ty-89,tx-6:tx+7]=1
for d in range(-4,5): hard[ty-89+d,tx+d]=1; hard[ty-89+d,tx-d]=1
@nb.njit
def atkinson(g,hard):
    h,w=g.shape; o=np.zeros((h,w),np.uint8); g=g.copy()
    for y in range(h):
        for x in range(w):
            v=g[y,x]; b=1 if v>.5 else 0
            if hard[y,x]>=0: b=hard[y,x]; e=0.
            else: e=(v-b)/8
            o[y,x]=b
            for dx,dy in ((1,0),(2,0),(-1,1),(0,1),(1,1),(0,2)):
                if 0<=x+dx<w and y+dy<h: g[y+dy,x+dx]+=e
    return o
o=atkinson(np.clip(g,0,1),hard.astype(np.int64))
for i in range(420): x,y=int(r.integers(0,w-2)),int(r.integers(0,h-2)); o[y:y+1+(i%7==0),x:x+1+(i%7==0)]=1
im=Image.fromarray(o*255).resize((w*6,h*6),Image.NEAREST).convert('RGB'); a=np.asarray(im).copy(); a[a[...,0]>0]=(240,240,236); a[a[...,0]==0]=(16,16,18); Image.fromarray(a).save(sys.argv[1])
