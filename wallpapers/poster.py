"""Flat geometric poster: a glass ball has run away and is rolling down the hill to the fir that is waiting for it."""
import skia, sys, math, numpy as np
from PIL import Image
W,H=3456,2240; Z=1.5; s=skia.Surface(int(W*Z),int(H*Z)); c=s.getCanvas(); c.scale(Z,Z); r=np.random.default_rng(24)
P=lambda h,a=255:skia.Paint(AntiAlias=True,Color=skia.Color(int(h[1:3],16),int(h[3:5],16),int(h[5:7],16),a))
def poly(f,*q,a=255): p=skia.Path(); p.addPoly([skia.Point(*map(float,x)) for x in q],True); c.drawPath(p,P(f,a))
c.clear(skia.Color(0xC4,0xD3,0xC6))
for R,f in ((820,'#CAD8CA'),(600,'#D3DFD0'),(400,'#DFE8D8')): c.drawCircle(860,640,R,P(f))
c.drawCircle(860,640,215,P('#F3D793'))
def peak(x,y,w,h,a,b,k):                                       # one mountain: a lit side, a shaded side, a cap of snow with a cut edge
    top=(x+w*k,y-h); poly(a,(x,y),top,(x+w,y)); poly(b,top,(x+w,y),(x+w*(k+.10),y),(x+w*(k-.03),y-h*.42),(x+w*(k+.05),y-h*.60))
    L=lambda t:(top[0]+(x-top[0])*t,top[1]+h*t); Q=lambda t:(top[0]+(x+w-top[0])*t,top[1]+h*t)
    poly('#F1EFE6',top,L(.30),(top[0]-w*.055,top[1]+h*.23),(top[0]-w*.03,top[1]+h*.36),(top[0]+w*.02,top[1]+h*.25)); poly('#D5DDD6',top,(top[0]+w*.02,top[1]+h*.25),(top[0]+w*.06,top[1]+h*.37),(top[0]+w*.08,top[1]+h*.26),Q(.30))
peak(900,1700,1500,900,'#A9BFB4','#97B0A5',.52); peak(1900,1700,1700,1130,'#9DB5AA','#89A498',.46); peak(2700,1700,1300,820,'#A9BFB4','#97B0A5',.55); peak(-300,1500,1300,560,'#B0C4B8','#9FB6AA',.5)
def tree(x,y,w,h,a='#20443A',b='#17332B',snow=True,tiers=3):
    poly('#6B4A35',(x-w*.05,y),(x+w*.05,y),(x+w*.05,y-h*.1),(x-w*.05,y-h*.1))
    for i in range(tiers):
        t=i/tiers; y1=y-h*.08-h*.80*t*.86; hw=w*.5*(1-t*.62); hh=h*(.50-.06*i); poly(a,(x-hw,y1),(x,y1-hh),(x+hw,y1)); poly(b,(x+hw*.12,y1),(x,y1-hh),(x+hw,y1))
        if snow: poly('#F3F0E8',(x,y1-hh),(x-hw*.36,y1-hh*.64),(x-hw*.14,y1-hh*.58),(x,y1-hh*.70)); poly('#DCE3DC',(x,y1-hh),(x,y1-hh*.70),(x+hw*.16,y1-hh*.56),(x+hw*.36,y1-hh*.64))
# the hill behind, with a wood on it and a small village
hy=lambda x:1500-.00006*(x-700)**2+.055*x
q=[(x,hy(x)) for x in range(0,W+40,24)]; poly('#DDE4DB',*q,(W,H),(0,H))
for x in sorted(r.uniform(1180,3456,46)): k=r.uniform(.8,1.25); tree(x,hy(x)+r.uniform(4,60),62*k,150*k,*(('#47705F','#3B6052') if r.random()<.5 else ('#5E8A76','#4F7765')),snow=False)
def house(x,y,w,h,wall,shade,roof=.62,lit=True,tower=False):
    poly('#6B4A35',(x+w*.70,y-h*1.62),(x+w*.82,y-h*1.62),(x+w*.82,y-h*1.1),(x+w*.70,y-h*1.1)); poly('#F3F0E8',(x+w*.68,y-h*1.66),(x+w*.84,y-h*1.66),(x+w*.84,y-h*1.56),(x+w*.68,y-h*1.56))
    poly(wall,(x,y),(x+w*.55,y),(x+w*.55,y-h),(x+w*.275,y-h*1.0-w*.275*1.05),(x,y-h)); poly(shade,(x+w*.55,y),(x+w,y),(x+w,y-h),(x+w*.55,y-h))
    poly('#F3F0E8',(x+w*.275,y-h-w*.34),(x+w*.75,y-h-w*.34),(x+w*1.05,y-h+8),(x+w*.58,y-h+8)); poly('#DCE3DC',(x+w*.275,y-h-w*.34),(x-w*.05,y-h+8),(x+w*.02,y-h+8),(x+w*.275,y-h-w*.255),(x+w*.55,y-h+8),(x+w*.58,y-h+8))
    for u in ((.13,.28) if w<150 else (.10,.28)): c.drawRect(skia.Rect.MakeXYWH(x+w*u,y-h*.66,w*.12,h*.32),P('#F3C969'))
    for u in (.66,.82): c.drawRect(skia.Rect.MakeXYWH(x+w*u,y-h*.66,w*.09,h*.32),P('#E3B04B'))
for a in [(420,1500,150,84,'#C9583F','#A9462F'),(790,1504,190,96,'#E3B04B','#C6943A'),(1030,1500,150,86,'#F0E3CB','#D8C7AA'),(1225,1512,170,88,'#C9583F','#A9462F')]: house(*a)
poly('#F0E3CB',(590,1500),(680,1500),(680,1270),(590,1270)); poly('#D8C7AA',(640,1500),(680,1500),(680,1270),(640,1270)); poly('#20443A',(575,1272),(695,1272),(635,1080)); poly('#17332B',(635,1080),(695,1272),(640,1272)); c.drawCircle(635,1072,9,P('#E3B04B')); c.drawRoundRect(skia.Rect.MakeXYWH(612,1310,26,54),13,13,P('#F3C969'))
for i,(x,y,R) in enumerate([(534,1342,15),(548,1296,20),(574,1240,28),(1356,1340,15),(1372,1290,21),(1400,1228,29)]): c.drawCircle(x,y,R,P('#F3F0E8',235))
# the slope
th=math.radians(17); y0=1300; c.save(); c.translate(0,y0); c.rotate(17)
c.drawRect(skia.Rect.MakeLTRB(-900,0,5200,3200),P('#F3F0E8'))
for a,b,f in ((150,400,'#EBE9E0'),(400,430,'#F3F0E8'),(560,900,'#E6E5DC'),(1040,1500,'#DEDFD7')): poly(f,(-900,a),(5200,a-200),(5200,b+260),(-900,b))
R=430; bx=2020; g=34                                                       # what the ball has rolled over: a groove, flat trees, snow thrown up
poly('#D9DDD5',(-900,0),(bx-60,0),(bx,g),(-900,g));
def flat(x,w,h,a='#20443A',b='#17332B'):
    for i in range(3): u=x+h*.26*i; hw=w*(.42-.09*i); poly(a,(u,g),(u+h*.46,g),(u,g-hw)); poly(b,(u,g),(u+h*.46,g),(u+h*.02,g-hw*.45))
    poly('#6B4A35',(x-30,g),(x+4,g),(x+4,g-22),(x-30,g-22))
flat(300,300,440); flat(860,230,330,'#5E8A76','#4F7765'); flat(1230,310,430)
poly('#CFD6CF',(bx-20,g),(bx+560,0),(bx+1320,0),(bx+520,150),(bx+60,74))                                                 # shadow of the ball
c.save(); c.translate(bx,g-R); c.rotate(41)
c.drawPath(skia.Path().addArc(skia.Rect.MakeLTRB(-52,-R-128,52,-R-24),0,360),skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=15,Color=skia.Color(0xC6,0x94,0x3A)))
c.drawRoundRect(skia.Rect.MakeLTRB(-76,-R-52,76,-R+30),10,10,P('#E3B04B'));
for i in range(6): c.drawRect(skia.Rect.MakeXYWH(-70+i*25,-R-52,9,56),P('#C6943A'))
o=skia.Path(); o.addCircle(0,0,R); c.save(); c.clipPath(o,True); c.drawCircle(0,0,R,P('#D2452D'))
for y,h,f in ((-150,34,'#F3F0E8'),(116,34,'#F3F0E8'),(-96,192,'#20443A')): c.drawRect(skia.Rect.MakeLTRB(-R,y,R,y+h),P(f))
n=9; z=[]
for i in range(-n,n+1):                                                    # zigzag and dots wrap round the ball, so they close up towards its edges
    a0,a1,a2=[math.sin(max(-1.57,min(1.57,(i+k)*math.pi/n))) * R for k in (-.5,0,.5)]
    if abs(i)*math.pi/n<1.7: z.extend([(a0,48),(a1,-48)]); w=(a2-a0)/2; c.drawOval(skia.Rect.MakeLTRB(a0-w*.26,-66,a0+w*.26,-26),P('#E3B04B')); c.drawOval(skia.Rect.MakeLTRB(a1-w*.26,26,a1+w*.26,66),P('#E3B04B')); c.drawOval(skia.Rect.MakeLTRB(a1-w*.26,196,a1+w*.26,240),P('#E3B04B')); c.drawOval(skia.Rect.MakeLTRB(a1-w*.26,-238,a1+w*.26,-194),P('#E3B04B'))
q=skia.Path(); q.addPoly([skia.Point(*u) for u in z],False); c.drawPath(q,skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=19,StrokeJoin=skia.Paint.kMiter_Join,Color=skia.Color(0xF3,0xF0,0xE8)))
c.rotate(-41-17);
sh=skia.Path(); sh.addRect(-R*2,-R*2,R*2,R*2); hole=skia.Path(); hole.addCircle(-105,-130,R*1.06); sh=skia.Op(sh,hole,skia.PathOp.kDifference_PathOp); c.drawPath(sh,P('#3A0E10',62)); c.restore()
c.rotate(-41-17); c.drawPath(skia.Path().addArc(skia.Rect.MakeLTRB(-R*.78,-R*.78,R*.78,R*.78),196,46),skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=26,StrokeCap=skia.Paint.kRound_Cap,Color=skia.Color(255,250,240,215))); c.restore()
for i in range(70): t=r.random(); c.drawCircle(bx-60-t*520+r.normal(0,16),g-12-(math.sin(t*3.1)**.8)*r.uniform(10,210),r.uniform(5,21)*(1.1-t*.6),P('#FFFFFF' if i%3 else '#E4E8E2'))
c.restore()
S=lambda x:y0+x*math.tan(th)
for x,w,h,k in ((1500,90,210,0),(2560,190,470,0),(2705,130,300,1)): tree(x,S(x)+14,w,h,*((('#20443A','#17332B') if k==0 else ('#5E8A76','#4F7765'))))
x=3040; tree(x,S(x)+40,560,1130,tiers=4)                                   # the fir that waits: everything hangs, one place is empty
c.save(); c.translate(x,S(x)-1048); p=skia.Path()
for i in range(10): a=-math.pi/2+i*math.pi/5; q=(74 if i%2==0 else 31); (p.moveTo if i==0 else p.lineTo)(q*math.cos(a),q*math.sin(a))
p.close(); c.drawPath(p,P('#E3B04B')); c.restore()
for dx,dy,f in ((-150,-170,'#D2452D'),(-30,-235,'#E3B04B'),(130,-150,'#D2452D'),(-95,-420,'#E3B04B'),(60,-400,'#D2452D'),(-60,-620,'#D2452D'),(52,-655,'#E3B04B'),(4,-815,'#D2452D'),(200,-165,'#E3B04B'),(-215,-150,'#E3B04B')): c.drawCircle(x+dx,S(x)+dy+12,25,P(f)); c.drawPath(skia.Path().addArc(skia.Rect.MakeXYWH(x+dx-15,S(x)+dy-3,30,30),190,80),skia.Paint(AntiAlias=True,Style=skia.Paint.kStroke_Style,StrokeWidth=5,Color=skia.Color(255,250,240,200)))
tree(3400,S(3400)+90,230,520); tree(3250,S(3250)+120,120,270,'#5E8A76','#4F7765')
# near corner, darker and larger; a hare watches from the snow
poly('#E6E5DC',(0,2010),(520,1960),(1180,2110),(1700,H),(0,H)); tree(150,2250,430,980,'#17332B','#0F241E'); tree(430,2262,300,640,'#20443A','#17332B'); tree(640,2256,180,360,'#47705F','#3B6052')
c.save(); c.translate(1010,2100)
for a,f in ((14,'#D7CFC0'),(0,'#FBF9F3')): c.save(); c.translate(48+a*.6,-88); c.rotate(-8+a*1.6); c.drawOval(skia.Rect.MakeLTRB(-10,-78,10,6),P(f)); c.restore()
c.drawOval(skia.Rect.MakeLTRB(-78,-82,46,14),P('#FBF9F3')); c.drawOval(skia.Rect.MakeLTRB(16,-112,88,-46),P('#FBF9F3')); c.drawOval(skia.Rect.MakeLTRB(-92,-44,-58,-12),P('#FFFFFF')); c.drawOval(skia.Rect.MakeLTRB(-30,-6,70,16),P('#EDE7DA')); c.drawCircle(62,-84,5.5,P('#17332B')); c.drawCircle(87,-76,5,P('#C9583F')); c.restore()
for i in range(230):
    x,y=r.uniform(0,W),r.uniform(0,H); q=float(r.choice([5,8,12],p=[.55,.33,.12])); c.drawCircle(x,y,q,P('#FFFFFF',235))
a=np.asarray(s.makeImageSnapshot().toarray(colorType=skia.kRGBA_8888_ColorType))[...,:3].astype(float)                       # printed on paper: a little tooth in the ink
hh,ww=a.shape[:2]; g=r.normal(0,1,(hh,ww)); g2=np.asarray(Image.fromarray(r.normal(0,1,(hh//3,ww//3)).astype('float32')).resize((ww,hh),Image.BICUBIC)); a+=(g*1.9+g2*2.2)[...,None]
Image.fromarray(np.clip(a,0,255).astype('uint8')).save(sys.argv[1])
