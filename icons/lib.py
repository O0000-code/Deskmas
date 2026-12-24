"""Shared parts of the folder sets: the outline of the system folder, texture fills, and cutting motifs out of the drawn sheets."""
import numpy as np, skia, math, os, sys
from PIL import Image
from scipy.ndimage import gaussian_filter
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=os.path.join(HERE,'../work/v4/icon/'); OUT=os.path.join(HERE,'build/')
sys.path.insert(0,os.path.join(HERE,'../work/v4')); from sheets import boxes
N=1024; W,H=940,620; X0,Y0=42,269
ROLES=['desktop','documents','downloads','pictures','music','movies','apps','projects','work','home','travel','archive']
CN=dict(zip(ROLES,['桌面','文稿','下载','图片','音乐','影片','应用','项目','工作','家','旅行','归档']))
C=lambda h,a=255:skia.Color(int(h[1:3],16),int(h[3:5],16),int(h[5:7],16),a)
F=lambda h,a=255:skia.Paint(AntiAlias=True,Color=C(h,a))
S=lambda h,w,a=255:skia.Paint(AntiAlias=True,Color=C(h,a),Style=skia.Paint.kStroke_Style,StrokeWidth=w,StrokeCap=skia.Paint.kRound_Cap,StrokeJoin=skia.Paint.kRound_Join)
rgb=lambda h:np.array([int(h[i:i+2],16) for i in(1,3,5)],float)
R=lambda l,t,r,b:skia.Rect.MakeLTRB(l,t,r,b)
def back():
    p=skia.Path(); p.moveTo(42,202); p.cubicTo(42,157,65,134,110,134); p.lineTo(312,134); p.cubicTo(334,134,346,143,358,158); p.lineTo(374,178); p.cubicTo(388,195,404,201,426,201); p.lineTo(914,201); p.cubicTo(959,201,982,224,982,269); p.lineTo(982,821); p.cubicTo(982,866,959,889,914,889); p.lineTo(110,889); p.cubicTo(65,889,42,866,42,821); p.close(); return p
def front(top=Y0): return skia.Path().addRRect(skia.RRect.MakeRectXY(R(42,top,982,889),66,66))
def drawback(c,paint): c.save(); c.clipRect(skia.Rect.MakeLTRB(0,0,1024,800)); c.drawPath(back(),paint); c.restore()      # stops above the lower corners, so no colour peeps out there
def surf(): s=skia.Surface(N,N); c=s.getCanvas(); c.clear(0); return s,c
def img(a): a=np.clip(np.asarray(a),0,255); a=np.dstack([a,np.full(a.shape[:2],255.)]) if a.shape[2]==3 else a; return skia.Image.fromarray(a.astype('uint8').copy(),colorType=skia.kRGBA_8888_ColorType)
CUB=skia.SamplingOptions(skia.CubicResampler.Mitchell())
def fill(c,path,a,x=X0,y=Y0): c.save(); c.clipPath(path,doAntiAlias=True); c.drawImage(img(a),x,y,CUB); c.restore()
def shadow(c,path,dy=6,s=8,a=60): c.save(); c.translate(0,dy); c.drawPath(path,skia.Paint(AntiAlias=True,Color=skia.Color(0,0,0,a),ImageFilter=skia.ImageFilters.Blur(s,s))); c.restore()
def png(s): return s.makeImageSnapshot()
def grain(h,w,seed,fine=2.6,coarse=5): r=np.random.default_rng(seed); return (gaussian_filter(r.normal(0,1,(h,w)),1.)*fine*1.6+gaussian_filter(r.normal(0,1,(h,w)),3)*coarse*1.4)[...,None]
def paper(h,seed=1,ph=N,pw=N,**k): return rgb(h)+grain(ph,pw,seed,**k)
def discrete(path,a,seed=1,seg=7): q=skia.Path(); skia.Paint(PathEffect=skia.DiscretePathEffect.Make(seg,a,seed)).getFillPath(path,q); return q
_c={}; _t={}
def texture(sheet,a,B):                                      # a truly empty piece of paper: the window with the least going on
    if sheet in _t: return _t[sheet]
    lum=a.mean(2); best=None; free=np.ones(lum.shape,bool)
    for o in B: free[max(0,o[1]-14):o[3]+14,max(0,o[0]-14):o[2]+14]=False
    for y in range(10,lum.shape[0]-90,20):
        for x in range(10,lum.shape[1]-210,50):
            if free[y:y+80,x:x+200].all():
                v=lum[y:y+80,x:x+200]; k=np.ptp(np.percentile(v,[.5,99.5])); best=min(best,(k,y,x)) if best else (k,y,x)
    _,y,x=best; st=a[y:y+80,x:x+200]; hf=st-gaussian_filter(st,(10,10,0)); hf=np.hstack([hf,hf[:,::-1]]); _t[sheet]=np.vstack([hf,hf[::-1]]); return _t[sheet]
def motif(sheet,i,zoom=1.,mh=430,mw=690,dy=0,pad=34):
    """The i-th motif with its real paper around it, as a 940x620 picture. Neighbours that reach into the crop are replaced by paper."""
    if sheet not in _c:
        _c[sheet]=boxes(SRC+sheet+'.png',**({'th':13,'join':1.6} if sheet=='s_stitch' else {}))
        if sheet=='s_stitch': q=_c[sheet][2]; q[7][3]=1224; q[11][1]=1290                    # the white cuff is too close to linen to be found, so its edge is measured by hand
    a,bg,B=_c[sheet]; b=B[i]; w,h=b[2]-b[0],b[3]-b[1]; k=min(mh*zoom/h,mw*zoom/w); cw,ch=W/k,H/k; cx,cy=(b[0]+b[2])/2,(b[1]+b[3])/2+dy/k; l,t=cx-cw/2,cy-ch/2
    il,it,ir,ib=[int(round(v)) for v in(l,t,l+cw,t+ch)]; HH,WW=a.shape[:2]; yy=np.clip(np.arange(it,ib),0,HH-1); xx=np.clip(np.arange(il,ir),0,WW-1); q=a[yy][:,xx].copy(); Y,X=np.mgrid[it:ib,il:ir]
    bad=((X<b[0]-pad)|(X>=b[2]+pad)|(Y<b[1]-pad)|(Y>=b[3]+pad)); near=np.zeros_like(bad)
    for j,o in enumerate(B):
        if j!=i: near|=(X>=o[0]-pad)&(X<o[2]+pad)&(Y>=o[1]-pad)&(Y<o[3]+pad)
    near|=(Y<0)|(Y>=HH)|(X<0)|(X>=WW); bad&=near
    if bad.any():
        g=(~bad).astype(float); g[(X>=b[0]-8)&(X<b[2]+8)&(Y>=b[1]-8)&(Y<b[3]+8)]=0; D=8; hh,ww=g.shape[0]//D,g.shape[1]//D     # broad tone of the bare paper, worked out small
        sm=lambda v:v[:hh*D,:ww*D].reshape(hh,D,ww,D,-1).mean((1,3)); gs=gaussian_filter(sm(g)[...,0],7.5); ls=gaussian_filter(sm(q*g[...,None]),(7.5,7.5,0))/np.maximum(gs,1e-4)[...,None]; ls=np.where(gs[...,None]>.02,ls,bg)
        low=np.dstack([np.asarray(Image.fromarray(ls[...,k].astype('float32')).resize((q.shape[1],q.shape[0]),Image.BICUBIC)) for k in range(3)])
        hf=np.tile(texture(sheet,a,B),(q.shape[0]//160+1,q.shape[1]//400+1,1))[:q.shape[0],:q.shape[1]]
        m=np.clip(gaussian_filter(bad.astype(float),5)*2,0,1)[...,None]; q=q*(1-m)+(low+hf)*m
    return np.asarray(Image.fromarray(np.clip(q,0,255).astype('uint8')).resize((W,H),Image.LANCZOS)).astype(float)
