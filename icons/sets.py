"""Every folder set. Each function returns {name: 1024x1024 picture}; with zoom > 1 it draws the version for small sizes, where the motif is larger."""
from lib import *
from scipy.ndimage import map_coordinates, maximum_filter, label
from pixels import P
import json
W4=os.path.join(HERE,'../work/v4/'); V3=os.path.join(HERE,'../work/v3/')
def base(bk,seed=0,flat=False,sh=True):
    s,c=surf();
    if sh: shadow(c,back())
    c.save(); c.clipRect(R(0,0,N,800))
    if flat: c.drawPath(back(),F(bk))
    else: fill(c,back(),paper(bk,seed+50),0,0)
    c.restore()
    return s,c
def lip(c,a=46,path=None):                                                      # the front panel lies on the back one
    c.save(); c.clipPath(back(),doAntiAlias=True); shadow(c,path or front(),-3,6,a); c.restore()
def drawn(sheet,bks,zoom=1.,mh=430,mw=690,edge=None,dy=0):
    r={}
    for i,k in enumerate(ROLES):
        s,c=base(bks[i%len(bks)],i); lip(c); a=motif(sheet,i,zoom,mh,mw,dy); a=a if sheet!='s_ginger' else (a*.80+(a@[.299,.587,.114])[...,None]*.20)*[.97,.98,1.02]; fill(c,front(),a);
        if edge: edge(s,c,i)
        r[k]=png(s)
    return r
def line(z=1.): return drawn('s_line',['#DDD6C6'],z,400,800)
def crayon(z=1.): return drawn('s_crayon',['#C9342B','#2E8B57','#2F6DB5','#E8B21F'],z,450,700)
def potato(z=1.): return drawn('s_potato',['#8A6844'],z,440,690)
def stitch(z=1.): return drawn('s_stitch',['#2F4A3C','#7E2A2A','#B98A3A'],z,430,660)
def stamp(z=1.): return drawn('s_stamp',['#2E5A46'],z,440,690)
def water(z=1.): return drawn('s_water',['#A9B8A0','#C9A9A0','#B9B39A'],z,450,700)
def redcut(z=1.): return drawn('s_red',['#B8271C'],z,450,690)
def delft(z=1.):
    def edge(s,c,i):                                                              # a tile: thin painted frame and the four corner sprigs the Delft painters used
        p=skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=5,Color=C('#3C5FA8',170)); c.drawRRect(skia.RRect.MakeRectXY(R(66,293,958,865),44,44),p)
        for sx,sy in((1,1),(-1,1),(1,-1),(-1,-1)):
            c.save(); c.translate(512+sx*(-446),579+sy*(-286)); c.scale(sx,sy)
            for a,l in((18,74),(45,92),(72,74)):
                c.save(); c.rotate(a); q=skia.Path(); q.moveTo(16,0); q.cubicTo(l*.5,-15,l*.8,-9,l,0); q.cubicTo(l*.8,9,l*.5,15,16,0); c.drawPath(q,F('#4A6DB4',150)); c.restore()
            c.restore()
    return drawn('s_delft',['#2C4A8C'],z,395,560,edge)
def ginger(z=1.):
    def edge(s,c,i):                                                              # an icing line piped round the biscuit
        r=np.random.default_rng(i); q=skia.RRect.MakeRectXY(R(76,303,948,855),46,46); pa=discrete(skia.Path().addRRect(q),1.6,i+1,26); k=lambda col,w,a=255:skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=w,Color=C(col,a),StrokeJoin=skia.Paint.kRound_Join)
        sh=k('#3A1705',17,120); sh.setImageFilter(skia.ImageFilters.Blur(5,5)); c.save(); c.translate(3,6); c.drawPath(pa,sh); c.restore(); c.drawPath(pa,k('#DCD4CC',16)); c.save(); c.translate(-1,-1.5); c.drawPath(pa,k('#FBF8F4',11)); c.restore()
    return drawn('s_ginger',['#6E3410'],z,385,600,edge)
def marblepaper(seed,pal,style=0,w=W,h=H):
    r=np.random.default_rng(seed); K=2; y,x=np.mgrid[0:h*K,0:w*K].astype('float32')/K
    drops=[(r.uniform(-60,w+60),r.uniform(-60,h+60),r.uniform(34,92),i%len(pal)) for i in range(150)]
    def comb(x,y,ang,sp,a,lam,sg): nx,ny=-math.sin(ang),math.cos(ang); d=x*nx+y*ny; q=np.abs((d/sp-np.floor(d/sp))-.5)*sp; u=a*np.exp(-q/lam)*sg; return x-u*math.cos(ang),y-u*math.sin(ang)
    def curl(x,y,cx,cy,A,L): d=np.hypot(x-cx,y-cy)+1e-3; t=-A/d*np.exp(-np.abs(d-95)/L); cs,sn=np.cos(t),np.sin(t); return cx+(x-cx)*cs-(y-cy)*sn,cy+(x-cx)*sn+(y-cy)*cs
    if style==0: x,y=comb(x,y,math.pi/2,62,95,15,1); x,y=comb(x,y,0,46,64,11,-1); x,y=comb(x,y,math.pi/2,31,48,8,1)   # nonpareil
    elif style==1:                                                                # French curl: spirals in rows
        for j in range(-1,4):
            for i in range(-1,5): x,y=curl(x,y,(i+.5*(j%2))*250+60,j*215+90,330,38)
        x,y=comb(x,y,0,44,40,10,1)
    else: x,y=comb(x,y,0,120,150,26,1); x=x+22*np.sin(y/38); y=y+16*np.sin(x/52)                                      # Spanish wave
    x=x+9*np.sin(y/47+seed); y=y+9*np.sin(x/61+seed*2); out=np.full(x.shape,-1,'int8')
    for (cx,cy,rad,k) in reversed(drops):                                         # undo the drops, last one first
        d2=(x-cx)**2+(y-cy)**2; ins=(d2<rad*rad)&(out<0); out[ins]=k; f=np.sqrt(np.maximum(1-rad*rad/np.maximum(d2,1e-6),0)); x=np.where(out<0,cx+(x-cx)*f,x); y=np.where(out<0,cy+(y-cy)*f,y)
    out[out<0]=0; a=np.array([rgb(h_) for h_ in pal])[out]; a=np.asarray(Image.fromarray(a.astype('uint8')).resize((w,h),Image.LANCZOS)).astype(float); return np.clip(a+gaussian_filter(r.normal(0,1,(h,w)),.8)[...,None]*4,0,255)
MP=[('红绿','#6E231F',['#EFE6D4','#8E2B25','#27493E','#EFE6D4','#C79A4B','#27493E','#EFE6D4']),('冰蓝','#20343B',['#E9ECE8','#24444F','#8FB0B4','#E9ECE8','#24444F','#C9553E','#E9ECE8']),('松绿','#1F3A2F',['#E8EADB','#2E5A46','#8FA98A','#E8EADB','#1F3A2F','#D8B25A','#E8EADB']),('莓红','#5B1D2B',['#F3E4E0','#8C2F45','#D98B92','#F3E4E0','#5B1D2B','#E6C48F','#F3E4E0']),
('午夜','#171E33',['#DDE1EA','#1E2A4A','#5E7099','#1E2A4A','#C9A25C','#DDE1EA','#141B30']),('姜饼','#5A3418',['#F2E3CC','#8A5227','#C98B4A','#F2E3CC','#5A3418','#B4402E','#F2E3CC']),('冬青','#2C3B2A',['#EDEADF','#4F6B43','#A8322A','#EDEADF','#2C3B2A','#9FB08C','#EDEADF']),('雪灰','#4A5056',['#F1F1EE','#8C949B','#C4C9CC','#F1F1EE','#4A5056','#B9BFC4','#F1F1EE']),
('蜜橘','#8A3E12',['#FBEBD3','#D9722B','#F0B25A','#FBEBD3','#8A3E12','#4B6B4E','#FBEBD3']),('薰紫','#3A2E4C',['#EFEAF0','#5C4A78','#B3A2C4','#EFEAF0','#3A2E4C','#D9A6A0','#EFEAF0']),('孔雀','#12383E',['#E6EDE6','#1D5C63','#6FA8A0','#E6EDE6','#12383E','#D9A441','#E6EDE6']),('烛金','#4C3A1C',['#F5EBD2','#B98A33','#E3C77E','#F5EBD2','#4C3A1C','#7E2A2A','#F5EBD2'])]
def marble(z=1.):
    r={}
    for i,k in enumerate(ROLES): n,b,p=MP[i]; s,c=base(b,i); lip(c); a=marblepaper(3+i*5,p,[0,0,1,2][i%4]) if z==1 else np.asarray(Image.fromarray(marblepaper(3+i*5,p,[0,0,1,2][i%4]).astype('uint8')[110:510,120:726]).resize((W,H),Image.LANCZOS)); fill(c,front(),a); r[k]=png(s)
    return r
# ---- twelve faces and coats, flat shapes only
def costume(z=1.):
    r={}; K='#1B1A1C'; G='#E2B457'
    def mk(bk,fr): s,c=surf(); drawback(c,F(bk)); c.drawPath(front(),F(fr)); c.save(); c.clipPath(front(),doAntiAlias=True); return s,c
    def end(k,s,c): c.restore(); r[k]=png(s)
    circ=lambda c,x,y,q,h: c.drawCircle(x,y,q,F(h)); rr=lambda c,l,t,rt,b,q,h: c.drawRRect(skia.RRect.MakeRectXY(R(l,t,rt,b),q,q),F(h)); ov=lambda c,l,t,rt,b,h: c.drawOval(R(l,t,rt,b),F(h))
    def poly(c,pts,h): q=skia.Path(); q.moveTo(*pts[0]); [q.lineTo(*p) for p in pts[1:]]; q.close(); c.drawPath(q,F(h))
    # Father Christmas
    s,c=mk('#8E1D1A','#C8322B'); c.drawRect(R(42,500,982,640),F(K)); rr(c,412,456,612,684,22,G); rr(c,454,500,570,640,8,K); rr(c,452,556,640,586,12,G); end('desktop',s,c)
    # snowman
    s,c=mk('#C9D3DA','#F4F6F6'); [circ(c,x,470,34,K) for x in(352,612)]; poly(c,[(470,528),(792,590),(470,622)],'#E9772E'); [circ(c,300+i*62,702+[0,30,42,34,8][i],17,K) for i in range(5)]; end('documents',s,c)
    # present
    s,c=mk('#1E4B3C','#2F7258'); c.drawRect(R(452,269,572,889),F('#F1E6CF')); c.drawRect(R(42,519,982,639),F('#F1E6CF')); q=skia.Path(); q.moveTo(512,579); q.cubicTo(400,430,250,470,300,560); q.cubicTo(330,620,440,610,512,579); q.cubicTo(624,430,774,470,724,560); q.cubicTo(694,620,584,610,512,579); c.drawPath(q,F('#D9402F')); poly(c,[(512,579),(400,760),(452,752),(480,790),(530,600)],'#D9402F'); poly(c,[(512,579),(624,760),(572,752),(544,790),(494,600)],'#D9402F'); rr(c,470,538,554,620,26,'#A92C1F'); end('downloads',s,c)
    # reindeer
    s,c=mk('#5E3D2A','#8A5B3C'); ov(c,312,560,712,980,'#B98A63'); [circ(c,x,470,30,K) for x in(330,694)]; circ(c,512,640,82,'#D2352B'); circ(c,488,612,17,'#EE8A80'); end('pictures',s,c)
    # penguin
    s,c=mk('#101820','#1D2833'); ov(c,196,380,560,1060,'#F6F4EE'); ov(c,464,380,828,1060,'#F6F4EE'); c.drawRect(R(420,640,604,889),F('#F6F4EE')); [circ(c,x,530,30,K) for x in(384,640)]; poly(c,[(432,590),(592,590),(512,690)],'#F0A030'); end('music',s,c)
    # Christmas tree with its star
    s,c=mk('#173F31','#1F5A45'); [poly(c,[(512,y0),(512-w,y1),(512+w,y1)],h) for y0,y1,w,h in((520,980,470,'#2E7A5B'),(420,800,380,'#37906C'),(330,640,280,'#43A67E'))]; st=[(512+math.cos(-math.pi/2+i*math.pi/5)*(84 if i%2==0 else 36),372+math.sin(-math.pi/2+i*math.pi/5)*(84 if i%2==0 else 36)) for i in range(10)]; poly(c,st,'#F2C14B'); [circ(c,x,y,24,h) for x,y,h in((430,590,'#D9402F'),(600,560,'#F1E6CF'),(360,745,'#F1E6CF'),(540,730,'#D9402F'),(690,760,'#F2C14B'),(250,850,'#D9402F'),(470,850,'#F2C14B'),(640,862,'#F1E6CF'),(800,850,'#D9402F'))]; end('movies',s,c)
    # candy cane
    s,c=mk('#A92C1F','#F6F1E8'); [poly(c,[(x,260),(x+96,260),(x-524,900),(x-620,900)],'#D2352B') for x in range(100,1800,192)]; end('apps',s,c)
    # gingerbread man
    s,c=mk('#6E3F1C','#A9652F'); [circ(c,x,452,32,'#FBF5EA') for x in(368,656)]; q=skia.Path(); q.moveTo(372,560); q.cubicTo(430,650,594,650,652,560); c.drawPath(q,S('#FBF5EA',24)); [circ(c,512,y,30,h) for y,h in((716,'#D2352B'),(806,'#2F7258'))]; q=skia.Path(); q.moveTo(20,318); [q.quadTo(20+i*82+41,318+(46 if i%2 else -46)*1.0,20+i*82+82,318) for i in range(12)]; c.drawPath(q,S('#FBF5EA',22)); end('projects',s,c)
    # elf
    s,c=mk('#173F31','#2E7A5B'); q=skia.Path(); q.moveTo(42,269); q.lineTo(42,392)
    for i in range(7): x=42+i*134.3; q.lineTo(x+67,500); q.lineTo(x+134.3,392)
    q.lineTo(982,269); q.close(); c.drawPath(q,F('#D2352B')); [circ(c,42+67+i*134.3,512,19,G) for i in range(7)]; rr(c,42,720,982,790,0,K) if False else None; [circ(c,512,y,22,'#F1E6CF') for y in(650,760)]; end('work',s,c)
    # house at night
    s,c=mk('#26314F','#33416B'); ov(c,-200,800,700,1200,'#F4F6F6'); ov(c,420,770,1300,1240,'#E3E9EE'); c.drawRect(R(320,560,700,810),F('#8E2B25')); poly(c,[(270,580),(510,380),(750,580)],'#F4F6F6'); c.drawRect(R(612,400,664,500),F('#6E231F')); rr(c,602,386,674,414,8,'#F4F6F6'); rr(c,470,660,556,812,10,'#5B1D1A'); [(rr(c,x,630,x+72,702,6,'#F7C95B'),c.drawRect(R(x+33,630,x+39,702),F('#8E2B25')),c.drawRect(R(x,663,x+72,669),F('#8E2B25'))) for x in(362,592)]; [circ(c,x,y,9,'#F4F6F6') for x,y in((140,360),(240,470),(170,610),(820,350),(900,480),(800,560),(880,690),(420,330),(96,730))]; end('home',s,c)
    # polar bear with a scarf
    s,c=mk('#B9CBD6','#EDF2F4'); [circ(c,x,420,27,K) for x in(388,636)]; ov(c,392,440,632,640,'#DCE5E9'); rr(c,462,462,562,526,30,K); q=skia.Path(); q.moveTo(512,526); q.lineTo(512,560); q.moveTo(512,560); q.cubicTo(500,592,462,592,452,572); q.moveTo(512,560); q.cubicTo(524,592,562,592,572,572); c.drawPath(q,S(K,11)); c.drawRect(R(42,700,982,800),F('#D2352B')); [c.drawRect(R(x,700,x+40,800),F('#F4F6F6')) for x in(122,282,442,602)]; c.drawRect(R(700,700,836,900),F('#B62A20')); c.drawRect(R(700,832,836,866),F('#F4F6F6')); rr(c,684,690,852,810,26,'#B62A20'); end('travel',s,c)
    # stocking cuff
    s,c=mk('#7E1F19','#C8322B'); c.drawRect(R(42,269,982,500),F('#F7F3EA')); [ov(c,x-60,452,x+60,548,'#F7F3EA') for x in range(80,1000,108)]; leaf=lambda a:(c.save(),c.translate(512,380),c.rotate(a),poly(c,[(18,0),(62,-34),(84,-14),(118,-36),(136,-10),(176,0),(136,10),(118,36),(84,14),(62,34)],'#2F7258'),c.restore()); leaf(-14); leaf(194); [circ(c,x,y,23,'#D2352B') for x,y in((492,372),(536,372),(514,408))]; end('archive',s,c)
    return r
def advent(z=1.):
    T=skia.Typeface('Futura',skia.FontStyle.Bold()); pal=[('#D9CDB8','#A9987B','#C23A2B'),('#27463C','#172C25','#E9DFC8'),('#C7D3D6','#93A5AB','#27463C'),('#C23A2B','#852217','#E9DFC8'),('#E3B04B','#B07F22','#27463C'),('#EFE9DC','#C9BFA8','#27463C'),('#8C2F45','#5B1D2B','#F0D9CF')]; r={}; last=[]
    order=[0,1,2,3,4,1,5,6,2,3,1,0,3,5,4,2,1,6,0,3,2,1,4,3]
    for n in range(1,25):
        bg,bk,ink=pal[order[n-1]] if n<24 else pal[0]; s,c=surf(); drawback(c,F(bk)); c.drawPath(front(),F(bg)); c.save(); c.clipPath(front(),doAntiAlias=True); t=str(n); f=skia.Font(T,100); w=f.measureText(t); sz=min(640,100*790/w); f=skia.Font(T,sz); w=f.measureText(t); c.drawString(t,512-w/2,579+sz*.375,f,F(ink)); c.restore(); r[f'{n:02d}']=png(s)
    return r
def bit(z=1.):                                                                    # 40 x 32 dots, one bit each
    r={}; q=23; gw,gh=40,32; ox=(N-gw*q)//2; oy=N-135-gh*q
    for k in ROLES:
        g=np.full((gh,gw),2); g[4:,:]=0; g[4:,0]=g[4:,-1]=g[4,:]=g[-1,:]=1; g[3,1:]=0; g[3,0]=1; g[2,2:13]=0; g[2,1]=1; g[2,13]=1; g[2,14:gw-1]=1; g[1,2:12]=0; g[1,1]=1; g[1,12]=1; g[0,2:12]=1; g[3,gw-1]=1; g[2,gw-1]=2; g[1,13:]=2; g[2,13:gw-1]=1; g[3,13]=0; g[4,:]=0; g[4,0]=g[4,-1]=1; g[5,:]=1
        p=P[k]; h,w=len(p),len(p[0]); y0=6+(gh-7-h)//2; x0=(gw-w)//2
        for y,row in enumerate(p):
            for x,ch in enumerate(row):
                if ch in '#xk': g[y0+y,x0+x]=1
        s,c=surf()
        for y in range(gh):
            for x in range(gw):
                if g[y,x]<2: c.drawRect(skia.Rect.MakeXYWH(ox+x*q,oy+y*q,q,q),skia.Paint(Color=C('#141416') if g[y,x] else C('#F0F0EC')))
        r[k]=png(s)
    return r
# ---- knitted
def _stitches():
    src=open(os.path.join(V3,'art/knit.py')).read(); g={'np':np,'Image':Image}; a=src.index('S=3;'); b=src.index('SS=['); exec('cw,ch=34,31\n'+src[a:b]+'\nSS=[stitch(i) for i in range(40)]',g); return g['SS']
def knitted(pat,col,seed,rib=False):                                             # pat holds colour numbers, one per stitch
    SS=_SS or _SS.extend(_stitches()) or _SS; rng=np.random.default_rng(seed); ny,nx=pat.shape; cw,ch=34,31; hh,ww=ny*ch,nx*cw; out=np.zeros((hh+260,ww+260,3))+.05; col=np.array([rgb(h) for h in col])/255; dark=col.mean(1)<.35
    for r in range(-1,ny+1):
        for q in range(-1,nx+1):
            t,a=SS[rng.integers(40)]; k=pat[min(max(r,0),ny-1),min(max(q,0),nx-1)]; y0=90+int((r-1)*ch+1.4*np.sin(q*.13+r*.05)*2+rng.normal(0,.9)); x0=90+int((q-1)*cw+1.6*np.sin(r*.17)*1.5+rng.normal(0,.7)); g=1+rng.normal(0,.035)
            f=out[y0:y0+t.shape[0],x0:x0+t.shape[1]]; L=(t*1.5 if dark[k] else t*1.32)*g*(.62 if rib and q%2 else 1); f[:]=f*(1-a[...,None])+(col[k]*L[...,None])*a[...,None]
    return np.clip(out[90:90+hh,56:56+ww],0,1)*255
_SS=[]
KC=[('#2C2B2E','#E8E1D3','#A8322A'),('#7A2320','#F0E6D4','#D8A54A'),('#22463A','#EDE4D2','#C9473A'),('#26324E','#E6E6E2','#C9473A'),('#D9CFBC','#7A2320','#22463A')]
def knit(z=1.):
    r={}; nx,ny=39,29; order=[2,0,1,3,2,1,0,4,3,4,0,1]
    if z>1: nx,ny=30,22
    for i,k in enumerate(ROLES):
        col=KC[order[i]]; pat=np.zeros((ny,nx),int); p=P[k]; h,w=len(p),len(p[0]); y0=(ny-h)//2; x0=(nx-w)//2
        if k=='movies' and z==1:                                                  # the eight-petalled rose of Selbu is the knitter's star
            p=[];
            for v in range(-11,12): p.append(''.join('#' if 1<=min(abs(u),abs(v))<=5 and min(abs(u),abs(v))<max(abs(u),abs(v))<=min(abs(u),abs(v))+5 else ('o' if abs(u)+abs(v)<=1 else '.') for u in range(-11,12)))
            h=w=23; y0=(ny-h)//2; x0=(nx-w)//2
        if z==1:
            for x in range(nx):                                                   # borders: a row of lice, a row of teeth
                if x%4==1: pat[1,x]=1; pat[ny-2,x]=1
                if x%4==3: pat[0,x]=2; pat[ny-1,x]=2
            for y in range(4,ny-3,4):
                for x in range(2,nx,4):
                    if x<x0-2 or x>x0+w+1: pat[y,x+(2 if (y//4)%2 else 0) if x+2<nx else x]=1
        for y,row in enumerate(p):
            for x,ch in enumerate(row):
                if 0<=y0+y<ny:
                    if ch=='#': pat[y0+y,x0+x]=1
                    elif ch in 'oxk': pat[y0+y,x0+x]=2
        a=np.asarray(Image.fromarray(knitted(pat,col,i).astype('uint8')).resize((W+8,H+8),Image.LANCZOS)); bpat=np.zeros((14,nx),int); bpat[3]=1; bpat[4]=1; b=np.asarray(Image.fromarray(knitted(bpat,(col[0],col[1]) if False else (col[0],col[2]),i+90,True).astype('uint8')).resize((W+8,int(14*31*(W+8)/(nx*34))),Image.LANCZOS)).astype(float)*.72
        s,c=surf(); bb=np.vstack([b,b,b,b])[:780]; q=discrete(back(),2.6,i+1,17); shadow(c,q,6,8,70); fill(c,q,bb,38,130); q=discrete(front(),2.6,i+31,17); lip(c,80,q); fill(c,q,a,38,265); r[k]=png(s)
    return r
# ---- pressed into the system folder
def native(z=1.):
    import json as _j; ref=np.asarray(Image.open(os.path.join(HERE,'../work/v2/ref/folder.png')).convert('RGBA').resize((N,N),Image.LANCZOS)).astype(float); a=ref[...,3:]/255; lum=(ref[...,:3]@[.299,.587,.114])[...,None]; inside=(a[...,0]>.99); m=np.median(lum[330:860,100:920]); r={}
    tones=['#7C2F2E','#3F6352','#C2A56A','#5D7387','#8A9A86','#A8644A']; gl,bg,B=boxes(SRC+'s_glyph.png')
    for i,k in enumerate(ROLES):
        col=rgb(tones[i%6]); t=lum/m; body=np.clip(np.where(t<1,col*t**1.15,col+(255-col)*np.clip((t-1)*1.25,0,1)),0,255)
        b=B[i]; pd=16; g=gl[b[1]-pd:b[3]+pd,b[0]-pd:b[2]+pd].mean(2); g=255-g; kk=min(330*z/(b[3]-b[1]),470*z/(b[2]-b[0])); gw,gh=int(g.shape[1]*kk),int(g.shape[0]*kk); g=np.asarray(Image.fromarray(np.clip(g*1.15-18,0,255).astype('uint8')).resize((gw,gh),Image.LANCZOS)).astype(float)/255; M=np.zeros((N,N)); y0=int(579-gh/2); x0=int(512-gw/2); M[y0:y0+gh,x0:x0+gw]=g; M=np.clip((M-.5)*1.6+.5,0,1)
        up=np.roll(M,5,0); inner=np.clip(gaussian_filter(1-M,4.),0,1)*M; inner=np.roll(inner,0,0); topsh=np.clip(gaussian_filter(np.roll(1-M,6,0),3.5),0,1)*M; rim=np.clip(np.roll(M,3,0)-M,0,1)                 # a pressed shape: dark upper edge inside, light lower edge outside
        o=body*(1-.26*M[...,None])*(1-.34*topsh[...,None]); o=o+(255-o)*(.34*gaussian_filter(rim,.7)[...,None]); im=np.dstack([np.clip(o,0,255),a[...,0]*255]); r[k]=img_premul(im)
    return r
def img_premul(a): a=a.copy(); return skia.Image.fromarray(np.clip(a,0,255).astype('uint8').copy(),colorType=skia.kRGBA_8888_ColorType,alphaType=skia.kUnpremul_AlphaType) if False else pil(a)
class pil:                                                                        # same two methods as a skia picture
    def __init__(s,a): s.im=Image.fromarray(np.clip(a,0,255).astype('uint8'),'RGBA')
    def save(s,f,*_): s.im.save(f)
# ---- blue paper with papers sticking out, and its relations in other colours
def plaid(w,h,a,b,l):
    y,x=np.mgrid[0:h,0:w]; o=np.zeros((h,w,3))+rgb(a); sx=((x%96)<34); sy=((y%96)<34); o=o*(1-.5*sx[...,None])+rgb(b)*.5*sx[...,None]; o=o*(1-.5*sy[...,None])+rgb(b)*.5*sy[...,None]; q=((x%96>62)&(x%96<67))|((y%96>62)&(y%96<67)); o[q]=rgb(l); return o+grain(h,w,5,1.5,2)
def stripes(w,h,a,b,p=46): y,x=np.mgrid[0:h,0:w]; m=((x+y)//p%2)[...,None]; return rgb(a)*(1-m)+rgb(b)*m+grain(h,w,6,1.5,2)
def score(w,h,ink='#4A3B2A',bg='#F3EAD6'):
    s=skia.Surface(w,h); c=s.getCanvas(); c.clear(C(bg)); r=np.random.default_rng(8)
    for y in range(26,h,104):
        for k in range(5): c.drawRect(R(0,y+k*12,w,y+k*12+2),F(ink))
        x=20
        while x<w: v=y+int(r.integers(0,9))*6; c.save(); c.translate(x,v); c.rotate(-18); c.drawOval(R(-9,-6,9,6),F(ink)); c.restore(); c.drawRect(R(x+7,v-38,x+9.5,v),F(ink)); x+=int(r.integers(34,66))
    return s.makeImageSnapshot().toarray(colorType=skia.kRGBA_8888_ColorType)[...,:3].astype(float)
def scan(f,x,y,w,ww,hh): m=Image.open(f).convert('RGB'); k=m.width; return np.asarray(m.crop((int(x*k),int(y*k),int((x+w)*k),int((y+w*hh/ww)*k))).resize((ww,hh),Image.LANCZOS)).astype(float)
def sheets(z=1.):
    r={}; white=lambda:paper('#F6F3EB',9,400,840,fine=1,coarse=1.5); plain=lambda h:paper(h,11,400,840,fine=1.6,coarse=2.5); mp=lambda i,st=0:marblepaper(3+i,MP[i][2],st,840,400); folk=lambda:scan(W4+'wall/t_folk.png',.05,.34,.30,840,400); quilt=lambda:scan(W4+'wall/t_quilt.png',.02,.0,.62,840,400);
    T=[('#7FA6BF','#5F87A2',[white(),mp(0),plain('#B0342A')]),('#8E3B36','#6E2A27',[score(840,400),plain('#27493E'),folk()]),('#93A48C','#74866E',[white(),plaid(840,400,'#B0342A','#27493E','#F1E6CF'),plain('#F1E6CF')]),('#4B5661','#363F48',[plain('#E8E3D6'),stripes(840,400,'#F6F1E8','#C8322B'),plain('#C79A4B')]),
       ('#C4A067','#A5824B',[white(),quilt(),plain('#27493E')]),('#B9AFA2','#998F82',[mp(1),plain('#8E2B25'),white()]),('#5F7F74','#476459',[score(840,400),plain('#D8B25A'),mp(3)]),('#B98074','#99645A',[white(),mp(2,1),plain('#F1E6CF')]),('#7FA6BF','#5F87A2',[plaid(840,400,'#26324E','#5E7099','#E8E3D6'),white(),plain('#C9553E')]),('#8E3B36','#6E2A27',[stripes(840,400,'#F6F1E8','#27493E'),plain('#E8E3D6'),mp(11)]),('#93A48C','#74866E',[folk(),plain('#8E2B25'),score(840,400)]),('#4B5661','#363F48',[mp(4),white(),plain('#8E2B25')])]
    for i,k in enumerate(ROLES):
        blue,bk,sh=T[i]; s,c=surf(); shadow(c,back(),8,10,80); fill(c,back(),paper(bk,i+3,fine=2,coarse=5),0,0); rn=np.random.default_rng(i+4); up=0 if z==1 else -14
        for j,a in enumerate(sh):
            x0,y0,an=[(118,150+up,-1.6),(96,184+up,1.2),(110,226+up*.5,-.8)][j]; c.save(); c.rotate(an*(1 if i%2 else -1)*rn.uniform(.7,1.15),512,500); q=skia.Path().addRect(skia.Rect.MakeXYWH(x0,y0,a.shape[1]-20,a.shape[0])); shadow(c,q,3,5,70); fill(c,q,a,x0,y0); c.restore()
        t=300 if z==1 else 330; shadow(c,front(t),-3,7,75); fill(c,front(t),paper(blue,i+7,fine=2,coarse=5),0,0); c.save(); c.clipPath(front(t),doAntiAlias=True); c.drawPath(front(t),skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=3,Color=skia.Color(255,255,255,70))); c.restore(); r[k]=png(s)
    return r
# ---- torn paper animals
def animals(z=1.):
    bk=['#5C6B2F','#B8471F','#8E2B25','#5B6470','#F0A030','#8A5A2E','#1F4E79','#7A2A20','#A8322A','#5A3A24','#2F5A3C','#6D4A8C']; r={}; box=[(.5,.5)]
    for i,k in enumerate(ROLES):
        im=Image.open(W4+f'icon/cut_{i+1:02d}.png').convert('RGB'); a=np.asarray(im).astype(float); w0,h0=im.size; bg=np.median(np.vstack([a[:20].reshape(-1,3),a[:,:20].reshape(-1,3)]),0); m=np.abs(a-bg).max(2)>46; ys=np.nonzero(m.sum(1)>12)[0]; xs=np.nonzero(m.sum(0)>12)[0]; l,rr_,t,b=xs[0],xs[-1],ys[0],ys[-1]
        pw=max((rr_-l)*1.10/z**.5,(b-t)*1.10*W/H/z**.5); pw=min(pw,w0,h0*W/H); ph=pw*H/W; cx=(l+rr_)/2; x0=min(max(cx-pw/2,0),w0-pw); y0=min(max((b+t)/2-ph/2,0),h0-ph); q=np.asarray(im.crop((int(x0),int(y0),int(x0+pw),int(y0+ph))).resize((W,H),Image.LANCZOS))
        s,c=surf(); shadow(c,back(),5,7,60); c.drawPath(discrete(back(),7,3+i),F('#F3EBDD')); c.save(); c.translate(512,512); c.scale(.975,.975); c.translate(-512,-512); fill(c,discrete(back(),5,9+i),paper(bk[i],i,fine=2,coarse=6),0,0); c.restore(); ff=discrete(front(),7,5+i); lip(c,50,ff); c.drawPath(ff,F('#F6EEE2')); c.save(); c.translate(512,579); c.scale(.978,.968); c.translate(-512,-579); fill(c,discrete(front(),5,8+i),q); c.restore(); r[k]=png(s)
    return r
# ---- blue paper and a pendant: photographs in style, brought onto the exact outline of the system folder; for small sizes the pendant is enlarged
def pendant(z=1.):
    r={}; o=skia.Surface(N,N); q=o.getCanvas(); q.clear(0); q.drawPath(back(),F('#FFFFFF')); mk=o.makeImageSnapshot().toarray()[...,3].astype(float)/255
    for k in ROLES:
        a=np.asarray(Image.open(W4+f'icon/pend_{k}.png').convert('RGBA')).astype(float); al=a[...,3]>200; ys=np.nonzero(al.sum(1)>200)[0]; xs=np.nonzero(al.sum(0)>200)[0]; im=Image.fromarray(a.astype('uint8'),'RGBA').crop((xs[0],ys[0],xs[-1]+1,ys[-1]+1)).resize((940,755),Image.LANCZOS); f=np.zeros((N,N,4)); f[134:889,42:982]=np.asarray(im).astype(float)
        rgbp=f[...,:3]; w=(f[...,3]>250).astype(float);
        bl=gaussian_filter(rgbp*w[...,None],(6,6,0))/np.maximum(gaussian_filter(w,6),1e-3)[...,None]; rgbp=np.where(w[...,None]>.5,rgbp,bl)                         # colour carried out to the exact edge
        if z>1:                                                                   # lift cord and pendant off the paper, enlarge them from the point where the cord goes over the edge
            g=1.5; sh=np.roll(rgbp,440,1); d=np.abs(rgbp-sh).max(2); al=np.clip((gaussian_filter(d,1.2)-15)/24,0,1); al[:203]=0; al[:,:560]=0; al[:,952:]=0; al[868:]=0; lb,n=label(al>.3); sz=np.bincount(lb.ravel()); sz[0]=0; keep=sz>900; al*=gaussian_filter(maximum_filter(keep[lb],5).astype(float),1)
            yy,xx=np.nonzero(al>.4); ax=np.median(xx[yy<250]); ay=201; low=lambda v:gaussian_filter(v,(26,26,0)); hole=gaussian_filter(maximum_filter(al>.12,31).astype(float),9)[...,None]*(np.arange(N)[:,None,None]>200); keepw=1-hole; fix=low((rgbp-sh)*keepw)/np.maximum(low(np.repeat(keepw,3,2)),.05); clean=rgbp*(1-hole)+(sh+fix)*hole
            Y,X=np.mgrid[0:N,0:N].astype(float); right=(xx.max()-ax)*g; nx=min(ax,966-right); g=min(g,(858-ay)/(yy.max()-ay)); sx=ax+(X-nx)/g; sy=ay+(Y-ay)/g; m=lambda v,md='nearest':map_coordinates(v,[sy,sx],order=1,mode=md); A=m(al,'constant')*(Y>=ay-1); big=np.dstack([m(rgbp[...,j]) for j in range(3)]); sd=gaussian_filter(np.roll(A,(10,-4),(0,1)),11)[...,None]*.30*(1-A[...,None]); rgbp=clean*(1-sd); rgbp=rgbp*(1-A[...,None])+big*A[...,None]
        r[k]=pil(np.dstack([rgbp,mk*255]))
    return r
ALL=dict(costume=costume,advent=advent,line=line,pendant=pendant,sheets=sheets,native=native,animals=animals,crayon=crayon,potato=potato,stitch=stitch,knit=knit,ginger=ginger,delft=delft,redcut=redcut,stamp=stamp,water=water,marble=marble,bit=bit)
