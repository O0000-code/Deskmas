"""One pen, one red ink: a winter wood drawn the way a pen plotter draws, nearest things first, and no line runs behind them."""
import numpy as np, math, sys, skia
W,H=3456,2240; r=np.random.default_rng(12); Z=1.5; s=skia.Surface(int(W*Z),int(H*Z)); c=s.getCanvas(); c.scale(Z,Z); INK=(0xB0,0x2C,0x22); PAPER=skia.Color(0xF6,0xF2,0xE9); c.clear(PAPER); paper=skia.Paint(AntiAlias=True,Color=PAPER)
def pen(w,a=238): return skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=w,Color=skia.Color(*INK,a),StrokeCap=skia.Paint.kRound_Cap,StrokeJoin=skia.Paint.kRound_Join)
def path(pts,close=False):
    q=skia.Path(); q.addPoly([skia.Point(float(x),float(y)) for x,y in pts],close); return q
def hand(pts,w,j=.35): c.drawPath(path([(x+r.normal(0,j),y+r.normal(0,j)) for x,y in pts]),pen(w*r.uniform(.92,1.08)))
def solid(pts): c.drawPath(path(pts,True),paper)
def hatch(p,ang,gap,w,skip=.04):                                             # fill a shape with straight strokes, as a plotter must
    b=p.getBounds(); cx,cy=b.centerX(),b.centerY(); R=math.hypot(b.width(),b.height())/2+4; c.save(); c.clipPath(p,True); d=(math.cos(ang),math.sin(ang)); n=(-d[1],d[0])
    for k in np.arange(-R,R,gap):
        if r.random()>skip: k+=r.normal(0,gap*.05); hand([(cx+n[0]*k+d[0]*t,cy+n[1]*k+d[1]*t) for t in np.linspace(-R,R,5)],w,.25)
    c.restore()
def fir(x,y,h,w,light=False):
    n=int(h/(7.4 if h<420 else 8.6)); prof=lambda t:h*.222*(t**.80)*(1+.11*math.sin(t*41+x))
    solid([(x-prof(t)*1.03-3,y-h+h*.95*t) for t in np.linspace(0,1,24)]+[(x+prof(t)*1.03+3,y-h+h*.95*t) for t in np.linspace(1,0,24)])
    for o in ((0,) if h<200 else (-h*.006,h*.006)): hand([(x+o+r.normal(0,.5),y-h-6+i*(h+6)/9) for i in range(10)],w)
    for i in range(2,n):
        t=i/n
        if r.random()<.04: continue
        for sd in(-1,1):
            l=prof(t)*r.uniform(.74,1.05); y0=y-h+h*.94*t-l*.30; dr=.34+.22*t; f=lambda u:(x+sd*l*u,y0+l*(dr*u+.20*u*u-.36*max(0,u-.72)))
            hand([f(u) for u in np.linspace(0,1,7)],w)
            if l>16:
                for u in np.arange(.22,1,.085 if l>120 else .11 if l>60 else .17):
                    bx,by=f(u); k=l*.13*(1.25-u)*r.uniform(.6,1.25)*(1.25 if sd>0 else 1); hand([(bx,by),(bx+sd*k*.45,by+k)],w*.8)
    if h>150:                                                                # the shadow it throws on the snow, to the left, away from the moon
        for i in range(int(h/26)): u=i/(h/26); yy=y+3+i*4.2; hand([(x-h*.05-u*h*.34-h*.13*(1-u*.7)*k,yy+k*1.5) for k in np.linspace(-1,1,5)],w*.8)
def hill(x,k): return 935+k*360+150*math.sin(x/900+k*1.9+.4)+60*math.sin(x/333+k*3)+(x-1728)*(.10-.13*k)
def ground(k,w,X0=-20,X1=W+20):
    X=np.linspace(X0,X1,260); Y=[hill(x,k) for x in X]; c.drawPath(path([(X0,H+30)]+list(zip(X,Y))+[(X1,H+30)],True),paper); hand(list(zip(X,Y)),w)
    for i in range(int(46+30*k)):                                            # a few strokes follow the ground where it falls away from the light
        x=r.uniform(-40,W); L=r.uniform(60,330)*(1+k*.35); q=np.linspace(x,x+L,12); sl=hill(x+20,k)-hill(x,k)
        if sl*r.uniform(.4,1.6)>-1.0 and r.random()<.8: continue
        d=r.uniform(14,46+66*k)
        for m in range(r.integers(2,6)): hand([(u+m*9,hill(u,k)+d+m*(8+3*k)) for u in q[:12-m]],w*.62)
def trees(k,h0,n,w,ok):
    xs=[]; tries=0
    while len(xs)<n and tries<9000:
        tries+=1; x=r.uniform(-40,W+40); g=.55+.5*math.sin(x/470+k*5)+.35*math.sin(x/170+k*2)
        if not ok(x) or g<r.uniform(.2,1.0) or any(abs(x-a)<h0*.19 for a in xs): continue
        xs.append(x)
    for x,o in sorted([(x,r.uniform(0,h0*.35)) for x in xs],key=lambda q:q[1]): fir(x,hill(x,k)+o,h0*r.uniform(.62,1.2),w)
# sky: a moon in one spiral, stars in three strokes, thin cloud
cx,cy,rm=2600,410,205; hand([(cx+a/(2*math.pi*15)*rm*math.cos(a),cy+a/(2*math.pi*15)*rm*math.sin(a)) for a in np.linspace(0,2*math.pi*15,1700)],2.3)
for _ in range(95):
    x,y=r.uniform(40,W-40),r.uniform(40,800)
    if math.hypot(x-cx,y-cy)<rm+90: continue
    q=float(r.choice([4,8,15],p=[.6,.28,.12]))
    for a in (0,math.pi/3,2*math.pi/3): hand([(x-q*math.cos(a+.5),y-q*math.sin(a+.5)),(x+q*math.cos(a+.5),y+q*math.sin(a+.5))],2,.1)
for y0,x0,x1 in ((330,2060,2520),(352,2130,2760),(374,2240,2980),(520,2420,3130),(541,2520,2900)):
    c.drawRect(skia.Rect.MakeLTRB(x0+40,y0-7,x1-40,y0+7),paper); hand([(x,y0+3*math.sin(x/60)) for x in np.linspace(x0,x1,30)],2.2)
# far mountains, hatched on the side away from the moon
top=lambda x:760-190*abs(math.sin(x/520+1.1))**1.6-70*abs(math.sin(x/173+.4))-24*abs(math.sin(x/61))
X=np.linspace(-20,W+20,520); solid([(-20,1200)]+[(x,top(x)) for x in X]+[(W+20,1200)]); hand([(x,top(x)) for x in X],2.3,.5)
for x in np.arange(-20,W,11.5):
    if top(x+14)>top(x-2)-1.5: continue                                    # the left flank of each ridge
    L=r.uniform(40,170); hand([(x+u*.42,top(x)+6+u) for u in np.linspace(0,L,5)],1.7)
ground(0,2.4); trees(0,155,120,2.1,lambda x:True)
ground(.42,2.6); trees(.42,250,54,2.4,lambda x:not 1250<x<2230)
# the clearing: a house with a smoking chimney, a fence, two deer
def house(x,y,k):
    q=lambda *p:[(x+a*k,y+b*k) for a,b in p]
    solid(q((-14,-88),(60,-150),(250,-150),(300,-84),(280,0),(0,0),(0,-84)))
    f=q((0,0),(120,0),(120,-84),(60,-134),(0,-84)); hand(f+f[:1],2.8); g=q((120,0),(280,0),(280,-84),(120,-84)); hand(g+g[:1],2.8)
    for b in np.arange(-76,0,10): hand(q((122,b),(278,b)),1.9)
    roof=q((60,-150),(250,-150),(300,-84),(112,-84)); solid(roof); hand(roof+roof[:1],2.8); hand(q((60,-150),(-14,-86),(-4,-76),(60,-134),(112,-84)),2.8)
    for a in range(3): hand(q((74+a*62+14,-140+a*10),(104+a*62+14,-140+a*10)),1.7)
    for wx,wy,ww,wh in ((22,-70,30,34),(158,-62,34,34),(218,-62,34,34)):
        w=q((wx,wy),(wx+ww,wy),(wx+ww,wy+wh),(wx,wy+wh)); solid(w); hatch(path(w,True),.0,4.2*k**.5,2.2,0); hand(w+w[:1],2.6); hand(q((wx+ww/2,wy),(wx+ww/2,wy+wh)),2.4)
    d=q((68,0),(68,-50),(96,-50),(96,0)); solid(d); hatch(path(d,True),math.pi/2,5,2,0); hand(d,2.6)
    ch=q((196,-136),(196,-196),(224,-196),(224,-128)); solid(ch); hatch(path(ch,True),0,8,1.9,0); hand(ch,2.7)
    return x+210*k,y-200*k
sx,sy=house(1560,hill(1720,.42)+58,1.18)
hand([(sx+t*70+(9+t*46)*math.cos(t*30),sy-14-t*330+(9+t*40)*math.sin(t*30)) for t in np.linspace(0,1,260)],2.2,.2)
fir(1500,hill(1500,.42)+66,330,2.6); fir(1440,hill(1440,.42)+88,200,2.4)
FY=lambda x:hill(x,.42)+118+.02*(x-1500)
for x in np.arange(1230,2260,46):
    if 1610<x<1740: continue
    hand([(x,FY(x)),(x+2,FY(x)-46)],3)
for a,b in ((1230,1610),(1745,2255)):
    for d in (16,34): hand([(x,FY(x)-d+2*math.sin(x/30)) for x in np.linspace(a,b,24)],2.4)
DEER=[(0,-62),(10,-70),(34,-70),(62,-72),(74,-92),(78,-112),(70,-116),(84,-124),(96,-122),(112,-110),(109,-104),(95,-102),(92,-84),(86,-64),(83,-50),(85,-26),(82,0),(77,0),(77,-26),(72,-44),(68,-26),(70,0),(65,0),(62,-28),(58,-46),(28,-44),(24,-24),(27,0),(22,0),(17,-24),(14,-42),(10,-24),(6,0),(1,0),(4,-26),(2,-48),(-6,-56)]
def deer(x,y,k,f=1,horns=True):
    q=[(x+f*a*k,y+b*k) for a,b in DEER]; p=path(q,True); c.drawPath(p,paper); hatch(p,.9*f,4.2,2.1,0); hand(q+q[:1],2.6)
    if horns:
        for g in (((84,-122),(80,-146),(90,-166),(86,-180)),((81,-142),(70,-156)),((86,-158),(98,-172)),((90,-122),(98,-142),(114,-154),(116,-170)),((100,-144),(98,-160)),((108,-150),(122,-158))): hand([(x+f*a*k,y+b*k) for a,b in g],2.6)
ground(1.0,3.0)
trees(1.0,400,26,2.8,lambda x:x<1150 or x>2560)
deer(2180,hill(2200,1.0)+58,1.35,-1); deer(2330,hill(2330,1.0)+84,1.12,-1,False)
# someone brings a tree home; the sledge has left two lines behind it
PX=lambda t:1270+t*2300; PY=lambda t:hill(1400,1.0)+165+t*560-330*math.sin(t*2.6)*(1-t)*.55
hx=1330; hy=hill(1400,1.0)+150
tr=[(hx+150+t*2150, hy+22+470*t**1.25+70*math.sin(t*5)) for t in np.linspace(0,1,120)]
for o in (0,1): hand([(x+o*6,y+o*(13+22*i/119)) for i,(x,y) in enumerate(tr)],2.7)
for i in range(2,120,3): x,y=tr[i]; k=1+i/60; c.drawOval(skia.Rect.MakeXYWH(x-7*k+(8 if i%2 else 0),y+(3 if i%2 else 9)*k,9*k,4.2*k),pen(2.1))
def body(q,a,g): p=path(q,True); c.drawPath(p,paper); hatch(p,a,g,2.1,0); hand(q+q[:1],2.7)
T=lambda *q:[(hx+a*1.25,hy+b*1.25) for a,b in q]
body(T((-6,0),(-14,-2),(-8,-34),(4,-40),(14,-34),(22,-3),(14,0),(4,-26)),1.2,4); body(T((-10,-34),(-6,-74),(6,-82),(18,-74),(17,-36)),.3,4); body(T((-4,-82),(-6,-96),(6,-104),(16,-96),(14,-82)),0,3.4); hand(T((2,-104),(12,-118),(20,-112)),2.6); c.drawCircle(hx+26,hy-139,6,pen(2.6)); hand(T((10,-66),(34,-54),(62,-30)),2.7)
hand(T((62,-30),(96,-10)),2.2); hand(T((92,-4),(84,-12),(96,-10),(220,-10)),3); hand(T((92,2),(214,2)),3); [hand(T((a,-10),(a,2)),2.6) for a in (110,150,196)]
for i in range(34):                                                          # the felled fir, lying on the sledge
    t=i/33; x=hx+(100+t*150)*1.25; l=(8+34*t)*1.25*r.uniform(.8,1.1); y=hy-28; hand([(x,y),(x+l*.55,y-l*.62)],2.3); hand([(x,y),(x+l*.55,y+l*.42)],2.3)
hand(T((98,-23),(262,-22)),3)
# near: the wood we are standing in
for x,y,h in ((3250,2130,1050),(210,2170,1150)): fir(x,y,h,3.3)
for x,y,h in ((3420,2230,760),(2900,2215,560),(-10,2240,820),(560,2255,640),(800,2262,330),(2690,2262,280)): fir(x,y,h,3.1)
for _ in range(34):                                                          # grass stems and loose snow in front
    x=r.uniform(950,2560); y=r.uniform(2010,2225)
    if any(abs(x-a)<120 and abs(y-b)<60 for a,b in tr[::6]): continue
    for k in range(r.integers(3,6)): a=r.normal(0,.28); l=r.uniform(24,62); hand([(x+k*5,y),(x+k*5+l*.5*a,y-l*.6),(x+k*5+l*a*1.6,y-l)],2.2)
s.makeImageSnapshot().save(sys.argv[1],skia.kPNG)
