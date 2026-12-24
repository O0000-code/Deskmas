"""The real southern sky over latitude 40 N at 22:00 on Christmas Eve: every star down to magnitude 6 where it stands, in its measured colour, above a village asleep in the snow."""
import json, math, numpy as np, skia, sys
from scipy.ndimage import gaussian_filter
W,H=3456,2240; LAT=40.; LST=(4+12/60)*15; HY=1790                              # sidereal time then is about 4 h 12 min; HY: height of the true horizon on the picture
S=1500; A0=math.radians(24)                                                       # stereographic view, centre due south and 24 degrees up
def altaz(ra,dec):
    h=np.radians(LST-ra); d=np.radians(dec); p=math.radians(LAT); return np.arcsin(np.sin(p)*np.sin(d)+np.cos(p)*np.cos(d)*np.cos(h)), np.arctan2(np.sin(h)*np.cos(d),np.sin(p)*np.cos(d)*np.cos(h)-np.cos(p)*np.sin(d))      # azimuth from south, west positive
def view(a,z):
    k=2/(1+np.sin(A0)*np.sin(a)+np.cos(A0)*np.cos(a)*np.cos(z)); return W/2+S*k*np.cos(a)*np.sin(z), Y0-S*k*(np.cos(A0)*np.sin(a)-np.sin(A0)*np.cos(a)*np.cos(z))
Y0=0; Y0=HY-view(0.,0.)[1]
def pr(ra,dec): a,z=altaz(np.asarray(ra,float),np.asarray(dec,float)); x,y=view(a,z); return x,y,a
rng=np.random.default_rng(5); r=rng
yy,xx=np.mgrid[0:H//4,0:W//4]; t=np.clip(yy*4/HY,0,1)[...,None]; lerp=lambda a,b,k:np.array(a)*(1-k)+np.array(b)*k
sky=np.where(t<.62,lerp((9,17,40),(17,37,74),t/.62),lerp((17,37,74),(58,86,122),np.clip((t-.62)/.38,0,1)**1.35)); glow=np.exp(-(((xx*4-2350)/900)**2+((yy*4-HY)/330)**2))[...,None]; sky=sky+glow*np.array((58,34,4))
M=2400; m=skia.Surface(M,M); mc=m.getCanvas(); mc.clear(0xFF000000)                 # Milky Way, from its five measured contours: first a map of the whole sky round the zenith, then looked up for every point of the view
def disc(a,z): q=(np.pi/2-a)/np.pi*M/2; return M/2+q*np.sin(z),M/2+q*np.cos(z)
for f in json.load(open('data/mw.json'))['features']:
    for poly in f['geometry']['coordinates']:
        q=skia.Path(); q.setFillType(skia.PathFillType.kEvenOdd)
        for ring in (poly if isinstance(poly[0][0],list) else [poly]):
            g=np.array(ring); x,y=disc(*altaz(g[:,0],g[:,1])); q.addPoly([skia.Point(float(u),float(v)) for u,v in zip(x,y)],True)
        mc.drawPath(q,skia.Paint(AntiAlias=True,Color=skia.Color(46,46,46),BlendMode=skia.BlendMode.kPlus))
MW=gaussian_filter(np.asarray(m.makeImageSnapshot().toarray())[...,0].astype(float),7)/255
def back(x,y):                                                                    # the view, backwards
    u=(x-W/2)/S; v=-(y-Y0)/S; q=np.hypot(u,v)+1e-9; w=2*np.arctan(q/2); a=np.arcsin(np.cos(w)*np.sin(A0)+v*np.sin(w)*np.cos(A0)/q); return a,np.arctan2(u*np.sin(w),q*np.cos(A0)*np.cos(w)-v*np.sin(A0)*np.sin(w))
from scipy.ndimage import map_coordinates
dx,dy=disc(*back(xx*4.+2,yy*4.+2)); D=map_coordinates(MW,[dy,dx],order=1); wis=gaussian_filter(r.normal(0,1,D.shape),7); wis2=gaussian_filter(r.normal(0,1,D.shape),22); wis=np.clip(1+.9*wis/wis.std()*.28+.9*wis2/wis2.std()*.30,.2,2)
sky+=(D*wis)[...,None]*np.array((120,122,146))*(1-t*.5)
from PIL import Image
Z=1.5; ww,hh=int(W*Z),int(H*Z); big=np.asarray(Image.fromarray(np.clip(sky,0,255).astype('uint8')).resize((ww,hh),Image.BICUBIC)).astype(float); big=np.clip(big+r.normal(0,1.6,(hh,ww,1)),0,255).astype('uint8')
s=skia.Surface(ww,hh); c=s.getCanvas(); c.drawImage(skia.Image.fromarray(np.dstack([big,np.full((hh,ww),255,'uint8')]).copy(),colorType=skia.kRGBA_8888_ColorType),0,0); c.scale(Z,Z)
GOLD=(0xE2,0xC4,0x86); pen=lambda w,a,k=GOLD,**q:skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=w,Color=skia.Color(*k,int(a*255)),StrokeCap=skia.Paint.kRound_Cap,StrokeJoin=skia.Paint.kRound_Join,**q); fill=lambda k,a=1:skia.Paint(AntiAlias=True,Color=skia.Color(*[int(v) for v in k],int(a*255)))
def line(ra,dec,p):
    x,y,a=pr(ra,dec); q=skia.Path(); on=False
    for i in range(len(x)):
        if a[i]<-.1 or not -600<x[i]<W+600: on=False; continue
        (q.lineTo if on else q.moveTo)(float(x[i]),float(y[i])); on=True
    c.drawPath(q,p)
for h in range(24): d=np.linspace(-60,85,300); line(np.full(300,h*15.),d,pen(1.3,.13))
for d in range(-60,90,15): q=np.linspace(0,360,900); line(q,np.full(900,float(d)),pen(1.3,.13))
q=np.linspace(0,360,900); e=math.radians(23.44); line(np.degrees(np.arctan2(np.sin(np.radians(q))*math.cos(e),np.cos(np.radians(q))))%360,np.degrees(np.arcsin(np.sin(e)*np.sin(np.radians(q)))),pen(2.4,.42,PathEffect=skia.DashPathEffect.Make([3,15],0)))
D4=np.kron(D,np.ones((4,4))); n=260000; x=r.uniform(0,W-1,n); y=r.uniform(0,HY-60,n); k=r.uniform(0,1,n)<np.clip(D4[y.astype(int),x.astype(int)],0,1)**1.5*.55
for u,v,z in zip(x[k],y[k],r.uniform(.6,1.35,k.sum())): c.drawCircle(float(u),float(v),float(z),fill((222,226,240),.55))
for f in json.load(open('data/constellations.lines.json'))['features']:
    for l in f['geometry']['coordinates']:
        g=np.array(l,float); x,y,a=pr(g[:,0]%360,g[:,1])
        for i in range(len(x)-1):
            if min(a[i],a[i+1])<.0: continue
            dx,dy=x[i+1]-x[i],y[i+1]-y[i]; L=math.hypot(dx,dy)
            if L<50 or L>1700: continue
            u,v=dx/L*22,dy/L*22; c.drawLine(float(x[i]+u),float(y[i]+v),float(x[i+1]-u),float(y[i+1]-v),pen(2.5,.62))
def tint(bv):                                                                     # colour of a star from its B-V index, by way of its temperature (Ballesteros 2012), a little stronger than the eye sees it
    T=4600*(1/(.92*bv+1.7)+1/(.92*bv+.62)); ks=(3000,4200,5400,6600,8500,12000,26000); cs=np.array([(255,176,104),(255,205,150),(255,232,205),(250,246,242),(222,232,255),(196,214,255),(178,200,255)],float); return [np.interp(T,ks,cs[:,j]) for j in range(3)]
for f in sorted(json.load(open('data/stars.6.json'))['features'],key=lambda f:-f['properties']['mag']):
    mag=f['properties']['mag']; ra,dec=f['geometry']['coordinates']; x,y,a=pr(ra%360,dec); x,y=float(x),float(y)
    if a<.01 or not(-30<x<W+30 and -30<y<HY+30): continue
    try: k=tint(float(f['properties']['bv']))
    except ValueError: k=(245,244,240)
    ext=math.exp(-.10/max(.05,math.sin(float(a)))); rr=1.35+2.15*max(0,5.7-mag)**1.13*.62                 # low stars are dimmed by the air
    if mag<3: c.drawCircle(x,y,rr*4.2,skia.Paint(AntiAlias=True,Shader=skia.GradientShader.MakeRadial(skia.Point(x,y),rr*4.2,[skia.Color(*[int(v) for v in k],int(105*ext)),skia.Color(*[int(v) for v in k],0)])))
    c.drawCircle(x,y,rr,fill(k,(1 if mag<4.8 else .78)*ext))
    if mag<1.7:
        for i in range(8): t=i*math.pi/4; o=rr+(30 if i%2==0 else 17); c.drawLine(x+math.cos(t)*(rr+7),y+math.sin(t)*(rr+7),x+math.cos(t)*o,y+math.sin(t)*o,pen(2.1,.85,tuple(int(v) for v in k)))
F=skia.Font(skia.Typeface('Didot'),31); F2=skia.Font(skia.Typeface('Didot',skia.FontStyle.Italic()),29)
def spaced(txt,x,y,F,gap,p):
    wd=[F.measureText(ch)+gap for ch in txt]; x0=x-(sum(wd)-gap)/2
    for ch,w in zip(txt,wd): c.drawString(ch,x0,y,F,p); x0+=w
for f in json.load(open('data/constellations.json'))['features']:
    ra,dec=f['geometry']['coordinates'][:2]; x,y,a=pr(ra%360,dec); nm=f['properties'].get('la') or f['properties']['name']
    if a<.20 or int(f['properties'].get('rank',1))>2 or not(200<x<W-200 and 60<y<HY-120): continue
    nm=' '.join(nm.split()).upper().replace('MAIOR','MAJOR'); spaced(nm,float(x)+(150 if nm=='CANIS MINOR' else 0),float(y),F,10,fill(GOLD,.72))
for nm,ra,dec,dx,dy in (('Sirius',101.29,-16.72,-96,12),('Betelgeuse',88.79,7.41,-134,8),('Rigel',78.63,-8.2,96,10),('Aldebaran',68.98,16.51,-4,76),('Procyon',114.83,5.22,0,62),('Capella',79.17,46,82,10),('Pleiades',56.87,24.11,0,-48)):
    x,y,a=pr(ra,dec);
    if 80<x+dx<W-80 and 40<y+dy: spaced(nm,float(x)+dx,float(y)+dy,F2,2,fill(GOLD,.9))
# ---- the land, cut like an engraving: a flat tone, a bright edge, and lines that follow the ground
def hill(xs,b,seed,a1,a2): q=np.random.default_rng(seed).uniform(0,6.28,4); return b-a1*np.sin(xs/760+q[0])-a2*np.sin(xs/291+q[1])-a2*.4*np.sin(xs/113+q[2])
X=np.arange(-20,W+21,6.); poly=lambda Y,bot:(lambda p:(p.addPoly([skia.Point(-20,bot)]+[skia.Point(float(a),float(b)) for a,b in zip(X,Y)]+[skia.Point(W+20,bot)],True),p)[1])(skia.Path())
def land(Y,base,edge,ln,gap,al):
    p=poly(Y,H+20); c.drawPath(p,fill(base)); c.save(); c.clipPath(p,True)
    for j in range(1,60):
        yy=Y+gap*j**1.22; q=skia.Path(); on=False; ph=r.uniform(0,900)
        for x,y,s0 in zip(X,yy,np.gradient(Y)):
            vis=math.sin((x+ph)/170+j*.9)+1.35*float(s0)*2.2>-.15                       # strokes break off where the slope faces the light
            if vis: (q.lineTo if on else q.moveTo)(float(x),float(y))
            on=vis
        c.drawPath(q,pen(2.0,al*max(.25,1-j/52),ln))
    c.restore(); q=skia.Path(); [(q.lineTo if i else q.moveTo)(float(a),float(b)) for i,(a,b) in enumerate(zip(X,Y))]; c.drawPath(q,pen(3.2,.95,edge))
def fir(x,y,h,k,snow,seed):
    q=np.random.default_rng(seed); p=skia.Path(); n=max(5,int(h/22)); L=[]; R=[]
    for i in range(n+1): t=i/n; w0=h*.21*t**.85; L+= [(x-w0*(1.0+q.uniform(-.1,.12)),y-h+h*.95*t),(x-w0*.60,y-h+h*.95*t-h*.012)]; R+=[(x+w0*(1.0+q.uniform(-.1,.12)),y-h+h*.95*t),(x+w0*.60,y-h+h*.95*t-h*.012)]
    p.addPoly([skia.Point(*map(float,v)) for v in L+[(x-h*.014,y-h*.05),(x-h*.014,y),(x+h*.014,y),(x+h*.014,y-h*.05)]+R[::-1]],True); c.drawPath(p,fill(k))
    for i in range(1,n):
        t=i/n; w0=h*.21*t**.85; yy=y-h+h*.95*t
        for sd in (-1,1):
            if q.random()<.86: a=w0*q.uniform(.12,.3); b=w0*q.uniform(.7,.98); z=skia.Path(); z.moveTo(x+sd*a,yy-h*.036*q.uniform(.9,1.3)); z.quadTo(x+sd*(a+b)/2,yy-h*.026,x+sd*b,yy-h*.004); c.drawPath(z,pen(max(1.6,h*.0088)*q.uniform(.7,1.15),.92 if sd>0 else .55,snow))
Y1=hill(X,HY-44,3,46,26); land(Y1,(44,66,100),(122,148,182),(96,122,158),11,.5)
at=lambda Y,x:float(np.interp(x,X,Y))
for i in range(150): x=r.uniform(-20,W+20);
for i,x in enumerate(np.sort(r.uniform(-20,W+20,170))):
    if .5+.5*math.sin(x/330+1)+.3*math.sin(x/97)>r.uniform(.1,1.1): fir(x,at(Y1,x)+r.uniform(2,22),r.uniform(34,74),(27,43,70),(118,142,176),i)
Y2=hill(X,HY+74,8,40,22); land(Y2,(92,116,150),(196,210,228),(62,86,122),13,.5)
warm=(255,206,120)
def halo(x,y,R,a): c.drawCircle(x,y,R,skia.Paint(AntiAlias=True,Shader=skia.GradientShader.MakeRadial(skia.Point(x,y),R,[skia.Color(255,196,104,int(a*255)),skia.Color(255,196,104,0)]),BlendMode=skia.BlendMode.kPlus))
def rect(x,y,w,h,k,a=1): c.drawRect(skia.Rect.MakeXYWH(x,y,w,h),fill(k,a))
def pl(q,k): p=skia.Path(); p.addPoly([skia.Point(*map(float,v)) for v in q],True); c.drawPath(p,fill(k))
def house(x,y,w,h,k,win,smoke=False):
    dark=tuple(int(v*.72) for v in k); pl([(x,y),(x+w*.42,y),(x+w*.42,y-h),(x+w*.21,y-h-w*.24),(x,y-h)],dark); pl([(x+w*.42,y),(x+w,y),(x+w,y-h),(x+w*.42,y-h)],k)
    for j in range(1,int(h/7)): c.drawLine(x+w*.42,y-j*7,x+w,y-j*7,pen(1.1,.35,(20,26,40)))
    if smoke:
        rect(x+w*.74,y-h-w*.32,w*.07,w*.2,dark); rect(x+w*.725,y-h-w*.34,w*.10,5,(236,240,246)); q=skia.Path(); q.moveTo(x+w*.775,y-h-w*.36)
        for i in range(1,90): t=i/90; q.lineTo(x+w*.775+t*60+ (6+26*t)*math.sin(i*.33),y-h-w*.36-t*190)
        c.drawPath(q,pen(2.4,.5,(200,212,230)))
    pl([(x+w*.21,y-h-w*.27),(x+w*.80,y-h-w*.27),(x+w*1.05,y-h+4),(x+w*.44,y-h+4)],(226,233,243)); pl([(x+w*.21,y-h-w*.27),(x-w*.05,y-h+4),(x+w*.01,y-h+4),(x+w*.21,y-h-w*.20),(x+w*.42,y-h+4),(x+w*.47,y-h+4)],(196,208,226))
    for j in range(1,4): c.drawLine(x+w*(.21+.058*j)+6,y-h-w*.27+j*w*.068,x+w*(.80+.062*j)-6,y-h-w*.27+j*w*.068,pen(1.2,.5,(120,144,178)))
    for u,ww in win: halo(x+w*u+w*ww/2,y-h*.55,w*.32,.30); rect(x+w*u,y-h*.74,w*ww,h*.40,warm); c.drawLine(x+w*(u+ww/2),y-h*.74,x+w*(u+ww/2),y-h*.34,pen(2,.8,(70,52,40))); c.drawLine(x+w*u,y-h*.54,x+w*(u+ww),y-h*.54,pen(2,.8,(70,52,40)))
V=[(1720,150,74,(132,60,50),1),(1905,170,86,(62,84,116),0),(2230,190,92,(148,72,54),1),(2440,150,76,(84,98,122),0),(2610,176,84,(126,62,52),1),(2830,150,74,(70,90,120),0),(1540,128,60,(78,94,120),0)]
cx=2105; cy=at(Y2,cx)+46                                                               # the church
pl([(cx-10,cy),(cx+150,cy),(cx+150,cy-108),(cx-10,cy-108)],(170,184,206)); pl([(cx-30,cy-104),(cx+20,cy-172),(cx+180,cy-172),(cx+172,cy-104)],(226,233,243)); rect(cx-60,cy-250,66,250,(190,202,220)); rect(cx-22,cy-250,28,250,(146,162,188)); pl([(cx-72,cy-246),(cx-27,cy-440),(cx+18,cy-246)],(52,70,102)); pl([(cx-72,cy-246),(cx-27,cy-440),(cx-32,cy-246)],(214,223,237)); c.drawCircle(cx-27,cy-448,7,fill(GOLD))
for u in (30,72,114): halo(cx+u,cy-60,46,.35); c.drawRoundRect(skia.Rect.MakeXYWH(cx+u-9,cy-84,18,46),9,9,fill(warm))
halo(cx-40,cy-190,44,.3); c.drawRoundRect(skia.Rect.MakeXYWH(cx-50,cy-214,18,38),9,9,fill(warm))
for i,(x,w,h,k,sm) in enumerate(sorted(V,key=lambda v:at(Y2,v[0]))): house(x,at(Y2,x+w/2)+44+(i%3)*12,w,h,k,((.13,.16),(.54,.14),(.77,.14)),sm)
for i,x in enumerate([1480,1500,1690,1890,2070,2420,2600,2800,3000,3040,3110,3240,3330,900,960,1090,1180,640,300]): fir(x,at(Y2,x)+r.uniform(18,60),r.uniform(90,190),(24,39,62),(190,204,224),900+i)
tx=2360; ty=at(Y2,tx)+92; halo(tx,ty-110,190,.42); fir(tx,ty,232,(26,58,56),(226,233,243),77)          # the tree on the square
for t in np.linspace(.16,.93,9):
    for sd in np.linspace(-1,1,2+int(t*6)): w0=232*.19*t**.85; c.drawCircle(tx+sd*w0+3*math.sin(t*40),ty-232+232*.93*t+5*math.cos(sd*2),3.3,fill((255,222,150)))
halo(tx,ty-240,60,.6); [c.drawLine(tx-13*math.cos(a),ty-240-13*math.sin(a),tx+13*math.cos(a),ty-240+13*math.sin(a),pen(3.4,1,(255,226,150))) for a in (0,math.pi/4,math.pi/2,3*math.pi/4)]
Y3=hill(X,H-215,21,54,26)+np.clip((X-2500)/2600,0,1)*-90; land(Y3,(196,209,227),(240,244,250),(118,142,176),15,.55)
q=np.linspace(0,1,150); rx=1130+1010*q**1.5+120*np.sin(q*4.2)*(1-q); ry=H+10-(H+10-at(Y3,2140)-8)*q**.62                  # a path to the village
c.drawPath((lambda p:(p.addPoly([skia.Point(float(a-(74*(1-t)**1.6+5)),float(b)) for a,b,t in zip(rx,ry,q)]+[skia.Point(float(a+(74*(1-t)**1.6+5)),float(b)) for a,b,t in zip(rx[::-1],ry[::-1],q[::-1])],True),p)[1])(skia.Path()),fill((160,178,204)))
for sd in (-.5,.5): c.drawPath((lambda p:(p.addPoly([skia.Point(float(a+sd*(74*(1-t)**1.6+5)),float(b)) for a,b,t in zip(rx,ry,q)],False),p)[1])(skia.Path()),pen(3,.6,(104,128,164)))
for i,(x,h,o) in enumerate([(150,640,150),(395,430,190),(-30,520,200),(620,250,150),(3300,700,170),(3085,420,190),(3460,540,180),(2880,240,130)]): fir(x,at(Y3,x)+o,h,(18,30,50),(224,232,243),300+i)
def fig(x,y,k,coat,hat,sg):                                                          # two people walk up to the village behind a lantern
    e=lambda q,f:c.drawPath((lambda p:(p.addPoly([skia.Point(float(x+a*k*sg),float(y+b*k)) for a,b in q],True),p)[1])(skia.Path()),fill(f))
    c.drawLine(x-4*k,y-16*k,x-7*k,y,pen(6*k,1,(26,34,54))); c.drawLine(x+4*k,y-16*k,x+8*k,y,pen(6*k,1,(26,34,54))); e([(-10,-62),(10,-62),(17,-12),(-17,-12)],coat); c.drawCircle(x,y-62*k,10*k,fill(coat)); c.drawCircle(x,y-78*k,9.5*k,fill((226,196,170))); e([(-10,-80),(10,-80),(7,-92),(0,-98),(-7,-92)],hat); c.drawCircle(x,y-99*k,4*k,fill((240,244,250))); c.drawLine(x+sg*6*k,y-54*k,x+sg*22*k,y-36*k,pen(7*k,1,coat)); c.drawLine(x-9*k,y-64*k,x+9*k,y-64*k,pen(6*k,1,hat))
gx=1530; gy=H-150
c.drawOval(skia.Rect.MakeXYWH(gx-190,gy-52,470,104),skia.Paint(AntiAlias=True,Shader=skia.GradientShader.MakeRadial(skia.Point(gx+45,gy),235,[skia.Color(255,206,130,200),skia.Color(255,206,130,0)],None,skia.TileMode.kClamp,0,skia.Matrix.Scale(1,.22).preTranslate(0,gy/.22-gy))))
fig(gx-6,gy+6,1.08,(168,58,48),(58,92,88),1); fig(gx-58,gy+14,1.0,(52,72,108),(214,150,70),1)
c.drawLine(gx+18,gy-32,gx+18,gy-20,pen(2,1,(40,40,50))); c.drawRoundRect(skia.Rect.MakeXYWH(gx+10,gy-20,16,20),4,4,fill((255,226,150))); c.drawCircle(gx+18,gy-10,44,skia.Paint(AntiAlias=True,Shader=skia.GradientShader.MakeRadial(skia.Point(gx+18,gy-10),44,[skia.Color(255,214,130,190),skia.Color(255,214,130,0)])))
for i in range(26): u=i/26; k=1+.0*u; x=gx-70-(u**1.15)*420+(9 if i%2 else -9); y=gy+20+(u**.9)*118; c.drawOval(skia.Rect.MakeXYWH(x,y,13+7*u,6+3*u),fill((126,148,182)))
s.makeImageSnapshot().save(sys.argv[1],skia.kPNG)
