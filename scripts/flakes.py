"""Makes Resources/flakes.png, the pictures of falling snow.   ../work/venv/bin/python scripts/flakes.py   (needs numpy, numba, scipy, pillow)

Snow in the air is hardly ever a six-pointed star: it is a clump of many crystals that ran into each other.
1. Crystals are grown one by one (Gravner & Griffeath 2008), a few of the shapes that cold air makes.
2. They are put together the way clouds do it (Westbrook, Ball, Field & Heymsfield 2004): two clumps meet at a random angle and
   offset, fly straight until they touch, and stick. That gives open, ragged clumps with a fractal dimension near two.
3. A clump falls with its broad side down, and it is seen from the side.
4. Out of focus, every point of it becomes a disc, so four pictures are kept of each: sharp, and blurred by three sizes of disc.
"""
import sys, pathlib, numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.signal import fftconvolve
root=pathlib.Path(__file__).resolve().parent.parent; sys.path.insert(0,str(root/'wallpapers'))
from crystal import grow
rng=np.random.default_rng(24); T=64; SHAPES=24; DISCS=(0,.34,.75,1.5)

def crystal(rho,be,al,th,ka,mu,ga,R):
    a,c,*_=grow(2*R*2+8,rho,be,al,th,ka,mu,ga,0.,R,60000,0); i,j=np.nonzero(a); m=a.shape[0]//2; i=i-m; j=j-m
    p=np.stack([i+j*.5,j*np.sqrt(3)/2],1); w=c[a>0]; r=np.hypot(*p.T).max(); return p/r,w/w.mean()
print('growing'); HABITS=[crystal(*v,72) for v in [(.58,2.0,.08,.025,.003,.07,.00005),(.5,1.4,.1,.005,.001,.04,.001),(.4,1.3,.08,.025,.003,.07,.00005),(.60,1.8,.09,.02,.003,.06,.0001),(.36,1.09,.01,.0745,.0001,.14,.00001)]]
def turn():
    q=rng.normal(size=4); q/=np.linalg.norm(q); a,b,c,d=q
    return np.array([[1-2*(c*c+d*d),2*(b*c-a*d),2*(b*d+a*c)],[2*(b*c+a*d),1-2*(b*b+d*d),2*(c*d-a*b)],[2*(b*d-a*c),2*(c*d+a*b),1-2*(b*b+c*c)]])
def one():
    p,w=HABITS[rng.integers(len(HABITS))]; k=rng.choice(len(p),min(len(p),900),replace=False); s=np.exp(rng.normal(0,.35)); q=np.c_[p[k]*s,rng.normal(0,.02,len(k))]; return q@turn().T
def meet(A,B):
    A=(A-A.mean(0))@turn().T; B=(B-B.mean(0))@turn().T; h=.09; R=np.abs(A[:,:2]).max()+np.abs(B[:,:2]).max()
    while True:
        o=rng.uniform(-R,R,2); a=np.floor(A[:,:2]/h).astype(int); b=np.floor((B[:,:2]+o)/h).astype(int); n=int(R/h)*2+8; key=lambda c:(c[:,0]+n)*4096+c[:,1]+n
        ka,kb=key(a),key(b); top={}
        ua,ia=np.unique(ka,return_inverse=True); za=np.full(len(ua),-9e9); np.maximum.at(za,ia,A[:,2]); ub,ib=np.unique(kb,return_inverse=True); zb=np.full(len(ub),9e9); np.minimum.at(zb,ib,B[:,2])
        c,x,y=np.intersect1d(ua,ub,return_indices=True)
        if len(c): d=(za[x]-zb[y]).max(); return np.r_[A,B+[o[0],o[1],d-.03]]
print('clumping'); pool=[one() for _ in range(150)]; size=[1]*150; made=[]
while len(pool)>14:
    # larger clumps sweep more air and fall faster than small ones, so they meet more often
    r=np.array([np.sqrt(np.cov(p[:,:2].T).trace()) for p in pool]); w=r**2; i,j=rng.choice(len(pool),2,replace=False,p=w/w.sum())
    if size[i]+size[j]>46:
        made.append((pool[i],size[i]));
        for l in (pool,size): del l[i]
        continue
    p=meet(pool[i],pool[j]); s=size[i]+size[j]; p=p[rng.permutation(len(p))[:24000]]
    for k in sorted((i,j),reverse=True): del pool[k]; del size[k]
    pool.append(p); size.append(s); made.append((p,s))
def shot(p,flat=True,ink=1.):
    """Side view; the clump lies with its thinnest direction upright. Light is lost to every layer of ice in the way."""
    p=p-p.mean(0)
    if flat: _,_,V=np.linalg.svd(p,full_matrices=False); p=p@V.T; a=rng.uniform(0,2*np.pi); x=p[:,0]*np.cos(a)+p[:,1]*np.sin(a); y=p[:,2]+.10*p[:,1]; b=rng.uniform(-.35,.35); x,y=x*np.cos(b)-y*np.sin(b),x*np.sin(b)+y*np.cos(b)
    else: x,y=p[:,0],p[:,1]
    S=T*4; r=np.percentile(np.hypot(x-np.median(x),y-np.median(y)),99.2); k=S*.36/r; x=(x-np.median(x))*k+S/2; y=(y-np.median(y))*k+S/2; ok=(x>1)&(x<S-2)&(y>1)&(y<S-2)
    h=np.zeros((S,S)); np.add.at(h,(y[ok].astype(int),x[ok].astype(int)),1.); h=gaussian_filter(h,S/110); h/=np.percentile(h[h>h.max()*.02],62); return 1-np.exp(-1.7*ink*h)
big=sorted([m for m in made if m[1]>=4],key=lambda m:m[1]); pick=[big[int(i)] for i in np.linspace(0,len(big)-1,SHAPES-5)]; print('crystals per clump',[m[1] for m in pick])
n=np.array([m[1] for m in made if m[1]>3]); g=np.array([np.sqrt(((m[0]-m[0].mean(0))**2).sum(1).mean()) for m in made if m[1]>3]); print('fractal dimension about %.2f'%(1/np.polyfit(np.log(n),np.log(g),1)[0]))
shapes=[shot(m[0]) for m in pick]
for p,w in HABITS: shapes.append(shot(np.c_[p,np.zeros(len(p))],False,.8))
sheet=np.zeros((T*8,T*12)); asp=[]
for s,im in enumerate(shapes):
    yy,xx=np.nonzero(im>.35); asp.append((np.ptp(yy)+1)/(np.ptp(xx)+1))
    for l,r in enumerate(DISCS):
        # The picture is made smaller as the disc grows, so that it still fits: half a tile is (1+disc)/.72 radii of the clump.
        P=np.pad(im,int(T*4*r/2)); q=P
        if r: K=len(P); g=np.hypot(*(np.mgrid[:K,:K]-K/2)); R=T*4*.36*r; k=np.clip(R-g+.5,0,1)*(1+.5*(g/R)**4); q=fftconvolve(P,k/k.sum(),mode='same')     # the rim of a blur disc is a little brighter
        q=np.asarray(Image.fromarray(q.astype(np.float32)).resize((T,T),Image.BOX)); q=q/np.percentile(q[q>q.max()*.2],90)*.94          # full range; how bright it is on screen is decided there
        c=s%12; w=(s//12)*4+l; sheet[w*T:w*T+T,c*T:c*T+T]=q
print('height over width of the clumps: %.2f'%np.median(asp[:SHAPES-5]))
e=np.ones((T,T)); g=np.minimum.reduce([*(np.mgrid[:T,:T]),*(T-1-np.mgrid[:T,:T])]); e=np.clip(g/3,0,1); sheet*=np.tile(e,(8,12))                      # clear edges, so that neighbours never bleed
Image.fromarray((np.clip(sheet,0,1)*255+.5).astype(np.uint8)).save(root/'Resources/flakes.png'); print('Resources/flakes.png',sheet.shape)
