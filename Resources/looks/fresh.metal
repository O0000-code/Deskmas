// Two looks that take their light from the wallpaper: fresh snow, and hills in the mist.
// ---- the light of the picture behind the snow ----
struct LO { float4 pos [[position]]; float2 q, p; uint id [[flat]]; float3 sun [[flat]], sky [[flat]]; float4 dir [[flat]]; };          // dir: towards the light, and how strong it is against the rest of the sky
static float lum(float3 c) { return dot(c, float3(.3, .59, .11)); }
/// Snow has no colour of its own, it shows the light it stands in: the brightest part of the wallpaper is its sun, the rest its sky.
vertex LO litV(uint v [[vertex_id]], uint i [[instance_id]], constant Ledge *b [[buffer(0)]], constant U &u [[buffer(1)]], texture2d<float> paper [[texture(1)]]) {
  Ledge k = b[i]; float2 c = float2(v & 1, v >> 1), q = float2(mix(-6., k.width + 6, c.x), mix(k.top + 10, -(k.radius + 10) + min(0., k.low), c.y)); LO o; o.p = k.origin + float2(q.x, -q.y); o.pos = place(o.p, u); o.q = q; o.id = i;
  constexpr sampler s(filter::linear, address::clamp_to_edge); float3 sum = 0, hot = 0; float w = 0, x = 0; const bool on = u.sky.w > .01;
  for (int j = 0; j < 60; j++) { float2 t = float2((j % 10 + .5) / 10, (j / 10 + .5) / 6); float3 d = on ? paper.sample(s, t, level(0)).rgb : float3(.6, .66, .75); float l = lum(d), a = l * l * l * l + 1e-5; sum += d / 60; hot += d * a; w += a; x += (t.x - .5) * a; }
  hot /= w; x /= w; float m = lum(sum), h = lum(hot), key = saturate((h - m) * 1.6);                                                    // key: 0 overcast ... 1 one bright lamp
  o.sun = mix(float3(1), hot / max(max(hot.r, max(hot.g, hot.b)), .05), .20 + .25 * key); o.sun /= max(o.sun.r, max(o.sun.g, o.sun.b));
  float3 a = sum / max(m, .04); o.sky = clamp(mix(float3(1), a / max(max(a.r, max(a.g, a.b)), .05) * 1.12, .30 * smoothstep(.10, .45, m)), .7, 1.12);                                // shade is lit by the sky, and the sky of winter is blue
  float side = x < 0 ? -1 : 1; o.dir = float4(normalize(float3(side * mix(.45, .8, saturate(abs(x) * 5)), .62, .30)), mix(.75, 1., key)); return o;
}

// ---- the shape that both looks share ----
struct BankSlice {
  float x, y, seen, H, base, tilt, rise, edge, materialX, slope, skirt;
  float4 state;
};

// Interpolate slopes only between neighbours with the same sign. Limit each
// tangent to the smaller secant, so a cut cannot throw up a peak on either side.
static float2 bankTangent(float2 a, float2 b) {
  return .5 * (sign(a) + sign(b)) * min(abs(a), abs(b));
}
static BankSlice bankSlice(LO in, constant Column *h, Ledge k) {
  BankSlice s;
  s.seen = shown(h, k, in.q.x); // clipping stays in window space during shear
  float e = min(in.q.x, k.width - in.q.x), sag = corner(e, k.radius);
  float radius = max(1., k.radius);
  float end = 1 - saturate((e - .12 * radius) / (.58 * radius));
  float hold = 1 - end * end * end;
  s.x = in.q.x - k.lean * pow(saturate((in.q.y + sag) / 14), 1.3);
  s.materialX = s.x - k.slip + 91 * k.seed;
  float u = clamp(.5 * s.x, 0., float(k.count - 1));
  uint i = min(uint(u), k.count - 2), j = k.first + i;
  float t = u - i;
  float2 a = h[i ? j - 1 : j].a.xw, b = h[j].a.xw, c = h[j + 1].a.xw;
  float2 d = h[k.first + min(i + 2, k.count - 1)].a.xw;
  b.x = min(b.x, max(a.x, c.x) + .2); c.x = min(c.x, max(b.x, d.x) + .2);                    // a lone column beside a cut is no peak
  float2 v = c - b, m = bankTangent(b - a, v), n = bankTangent(v, d - c);
  float2 p = b + t * (m + t * (3*v - 2*m - n + t * (m + n - 2*v)));
  float smoothBase = mix((a.y + 4*b.y + c.y) / 6, (b.y + 4*c.y + d.y) / 6, t);
  float2 cuts = smoothstep(1., 4., max(abs(float2(b.x-a.x,d.x-c.x)), abs(v.x)));
  float2 smoothH = float2(a.x - b.x + v.x, d.x - c.x - v.x) * (1-cuts) * .125;
  float2 shape = float2(p.x + mix(smoothH.x, smoothH.y, t), mix(p.y,smoothBase,.86));
  s.H = max(0.,shape.x) * hold;
  s.base = shape.y - sag;
  s.y = in.q.y - s.base;
  s.edge = mix(h[j].a.y, h[j+1].a.y, t) * hold;
  s.state = mix(h[j].b, h[j+1].b, t);
  // The recorded base has repeated columns where an icon grows. Bridge
  // the small wedge over a lifted corner without lowering a flat toolbar.
  float liftSlope = mix(c.y-a.y, d.y-b.y, t) * .25;
  s.skirt = smoothstep(0.,1.5,shape.y) * (.24 + 2.05*smoothstep(.07,.54,abs(liftSlope)));
  float dir = in.q.x < .5*k.width ? 1. : -1.;
  float roundSlope = dir * max(0.,radius-e) / max(1.,radius-sag);
  s.tilt = liftSlope + roundSlope;
  s.rise = mix(c.x-a.x, d.x-b.x, t) * .25 * hold;
  float tangent = .5 * (m.x + t*(6*v.x-4*m.x-2*n.x + 3*t*(m.x+n.x-2*v.x)) + smoothH.y-smoothH.x);
  s.slope = clamp(s.tilt + tangent*hold + dir * shape.x*3*end*end/(.58*radius), -5., 5.);
  return s;
}

// Distance samples for low-frequency light and height use linear filtering.
// Keeping them between the supplied values avoids a shadow beyond a cut.
static float4 bankSample(constant Column *h, Ledge k, float x) {
  float t = clamp(.5*x, 0., float(k.count-1));
  uint i = min(uint(t), k.count-2);
  return mix(h[k.first+i].a, h[k.first+i+1].a, t-i);
}

// The shadow falls on the support only. Stop it before the toolbar buttons.
static float4 bankOver(float3 col, float a, float gap, float strength, float seen) {
  float shadow = strength * smoothstep(-.7,.15,gap) * exp(-max(0.,gap)*.95)
               * (1 - smoothstep(1.,3.,gap)) * (1-a);
  return float4(col*a + float3(.11,.16,.23)*shadow, a+shadow) * seen;
}

fragment float4 freshBank(LO in [[stage_in]], constant Ledge *b [[buffer(0)]],
    constant U &u [[buffer(1)]], constant Column *h [[buffer(2)]],
    texture2d<float> paper [[texture(1)]]) {
  Ledge k = b[in.id];
  BankSlice s = bankSlice(in,h,k);
  float H = s.H, y = s.y;
  if (s.seen <= 0 || H < .01 || y > H + 4.6/u.scale + .95 || y < -5.6) discard_fragment();
  float wet = s.state.z, ice = s.state.w;
  float packed = smoothstep(.29,.82,s.state.x), depth = smoothstep(.1,7.,H);
  float loose = (1 - .75*wet) * (1 - .52*ice) * (1 - .42*packed) * (1.12 - .12*s.state.y);
  float2 g = float2(s.materialX, y + k.seed*17);
  float grain = (vn(g * 1.27) - .5) * saturate(u.scale * .60), skim = vn(g * .56 + 36.) - .5;
  float ridgelet = vn(float2(g.x * .24, k.seed)) - .5;
  float fringe = (.22 + .78*loose) * saturate(H*.53);
  float da = (.38*grain + .34*skim + .38*ridgelet) * fringe;
  float lip = (.19 + min(1.56, .48 * s.edge) + s.skirt) * depth;
  lip = clamp(lip + (.35 * skim + .34 * ridgelet) * fringe, 0., 2.6);
  float top = H - y + da, bottom = y + lip;
  float slope = s.slope;
  float pixel = 1 / u.scale;
  float aa = .70 * pixel + .084 * loose;
  float a = smoothstep(-aa,aa,top * rsqrt(1 + slope*slope))
          * smoothstep(-aa,aa,bottom * rsqrt(1 + s.tilt*s.tilt));
  a *= smoothstep(.0,.5,H) * (1 - .46 * exp(-H*.70));
  if (a <= 0) {
    if (bottom > 0) discard_fragment();
    return bankOver(0,0,-bottom,.24*depth,s.seen);
  }

  // The upper plane sees the open sky. In the rounded transition a few
  // shallow troughs run down the face. They do not rotate with the sky.
  float2 z = float2(g.x + 1.6*vn(g*.08), g.y) * float2(.15,.092);
  float ripple = vn(z) - .5;
  float flood = vn(float2(g.x*.039, k.seed+9.)) - .5;
  float fold = vn(z + float2(.35,.03)) - vn(z - float2(.35,.03));
  float hollowScale = vn(float2(g.x*.071,g.y*.056+7.)) - .5;
  float wind = vn(float2(g.x*.022+2.7, k.seed)) - .5;
  float scale = max(1.25, (.455 + .44*flood + .51*wind)*H + .74);
  float d = (H - y) / scale;
  // Where the light grazes the face every grain counts: the border between light and shade is broken up by them, it is no gradient.
  const float2x2 turned = float2x2(.8,.6,-.6,.8);
  float powder = vn(turned*g*1.9+3.) + .6*vn(turned*g*.83+17.) - .8;
  float broken = (.34*powder*saturate(u.scale*.6) + .42*(vn(turned*g*.29+5.)-.5)) * loose * depth;
  float turn = 1 - smoothstep(.10,1.16,d - .37*hollowScale - .145*ripple*loose - broken);
  float shoulder = 4*turn*(1-turn);
  float wall = smoothstep(.64,2.6,abs(s.rise));
  float key = saturate((in.dir.w - .75)*4.);
  float sunX = in.dir.x * (.47 + .53*key);
  float side = -s.rise * rsqrt(1+s.rise*s.rise);
  float high = turn * (1-.80*wall);
  float4 l = bankSample(h,k,s.x-6), r = bankSample(h,k,s.x+6);
  float4 ll = bankSample(h,k,s.x-14), rr = bankSample(h,k,s.x+14);
  // Sky access is measured relative to the crest. A tall neighbour on
  // the lit side also cuts out part of the directional light.
  float2 hills = (float2(l.x, r.x) - H) * depth;
  float block = smoothstep(1.,8.,mix(hills.x,hills.y,.5 + .5*in.dir.x));
  float hollow = saturate((max(0.,hills.x)+max(0.,hills.y))*.075);
  float atFoot = exp(-max(0.,bottom)/1.18);
  float track = vn(float2(z.x*1.76, z.y*1.24+11.))-.5;
  float pocket = smoothstep(.10,.44,track + .36*ripple) * (1-high) * loose;
  float longSlope = (l.x-r.x + ll.x-rr.x) / 24.;
  float sweep = clamp(longSlope + .12*(l.y-r.y)*depth,-.61,.61);
  // View along +z from the face. The surface rolls toward the zenith,
  // except on a steep fracture, where its normal turns sideways.
  float nx = side*(.19 + .45*high + .38*wall) + .91*sweep
           + fold*(.16 + .17*shoulder)*loose;
  float ny = high + .08 + (.10*ripple + .12*flood + .14*hollowScale)*loose
           + .21*wind - .20*atFoot*depth;
  float3 normal = normalize(float3(nx,ny,1.-.82*high));
  float3 keyDir = normalize(float3(sunX,.75,.12));
  float hemi = .5 + .5*normal.y;
  float direct = saturate((dot(normal,keyDir)+.16)/1.16) * (1-.74*block);
  float open = saturate(mix(hemi,direct,.34+.28*key) - .15*hollow
              - .046*pocket - .112*atFoot*depth + .048*high);

  constexpr sampler skySampler(filter::linear, address::clamp_to_edge);
  float3 back = u.sky.w > .01 ? paper.sample(skySampler, (in.p-float2(0,20))/u.size,level(0)).rgb : float3(.6);
  float pale = smoothstep(.74,.97,lum(back)) * (1 - .75*smoothstep(.05,.25,max(back.r,max(back.g,back.b))-min(back.r,min(back.g,back.b))));
  float3 shade = float3(.578,.696,.838) * mix(float3(1), in.sky,.34);
  shade += clamp(back-lum(back),-.24,.24)*.064;
  float3 white = float3(.995,.992,.987) * mix(float3(1),in.sun,.22);
  float3 c = mix(shade,white,open);
  c -= pale * float3(.116,.088,.046) * (.62 + .38*high);                                    // under a white sky snow is a little darker than the sky, that is how it stays visible
  float tooth = (grain*.046 + skim*.030) * (.34 + .57*shoulder + .24*depth) * loose;
  float glint = smoothstep(.36,.57,grain + skim*.34) * (.018 + .052*key) * direct * loose * (1-.7*pale);
  c += glint;
  c += tooth + ripple * .013 * loose;
  c *= 1 - wet * (.030 + .057 * (1-high)) - .032*packed;
  // Catch light in isolated fragments of crust. Bound the reflection
  // by the light still available, including on a white desktop.
  float fleck = smoothstep(.17,.45,skim + .32*grain);
  float3 frost = float3(.998,1.,1.) - pale*float3(.041,.032,.012);
  c += max(float3(0),frost-c) * ice * (.085 + .62*fleck) * (high + .35*shoulder);
  c = saturate(c) * mix(1.,.84,u.dark);
  return bankOver(c,a,-bottom,.24*depth,s.seen);
}

// Three distances in a small amount of vertical space. A near snowfield
// can hide a saddle in the next range, as in a landscape seen across a valley.
static float foothill(float x, float row) {
  float2 p = float2(x, 11.7*row + .5);
  float v = vn(p)*.67 + vn(p*2.31 + 6.1)*.25 + vn(p*4.63+8)*.08;
  return clamp(1.6*(v-.5),-.50,.50);
}
fragment float4 ridgeBank(LO in [[stage_in]], constant Ledge *b [[buffer(0)]],
    constant U &u [[buffer(1)]], constant Column *h [[buffer(2)]],
    texture2d<float> paper [[texture(1)]]) {
  Ledge k = b[in.id];
  BankSlice s = bankSlice(in,h,k);
  float H = s.H, y = s.y;
  if (s.seen <= 0 || H < .01 || y > H*1.05 + 4.3/u.scale || y < -5.6) discard_fragment();
  float wet = s.state.z, ice = s.state.w;
  float g = s.materialX, deep = smoothstep(1.,8.,H);
  float back = foothill(g*.010,0.), middle = foothill(g*.020+14.,1.), front = foothill(g*.014-8.,2.);
  float top = H * (.975 + .147 * back);
  float low = -(.29 + s.skirt) * deep;
  float width = .82 / u.scale;
  float slope = s.slope;
  float topD = (top - y) * rsqrt(1 + slope*slope);
  float baseD = (y - low) * rsqrt(1 + s.tilt*s.tilt);
  float a = smoothstep(-width,width,min(topD,baseD)) * smoothstep(0.,.68,H);
  float contact = .20 * smoothstep(0.,5.,H);
  if (a <= 0) {
    if (y > 0) discard_fragment();
    return bankOver(0,0,low-y,contact,s.seen);
  }

  constexpr sampler skySampler(filter::linear, address::clamp_to_edge);
  float3 sky = u.sky.w > .01 ? paper.sample(skySampler,(in.p-float2(0,22))/u.size,level(0)).rgb : float3(.57,.69,.85);
  float light = lum(sky);
  float3 ambient = clamp(sky-light, -.24, .24);
  const float warm = saturate((sky.r - sky.b) * 2.2);                                         // in front of a warm picture the far range keeps the blue of the cold, else it turns to dust
  float3 dusk = mix(float3(.498,.642,.820), float3(.520,.624,.800), warm) + mix(.38,.05,warm)*ambient + .104*(light-.52);
  dusk = mix(dusk, float3(.528,.664,.847), .79*smoothstep(.7,.96,light));
  float3 snow = float3(.990,.993,1.) - .036*wet
              - smoothstep(.66,.97,light)*float3(.031,.021,.009);
  float3 fog = mix(snow,dusk,.14+.15*wet);
  float f = saturate((y-low)/max(.55,top-low));
  float4 wideL = bankSample(h,k,s.x-12), wideR = bankSample(h,k,s.x+12);
  float4 closeL = bankSample(h,k,s.x-5), closeR = bankSample(h,k,s.x+5);
  float4 mean = (wideL + wideR + 2*(closeL+closeR))/6;
  float adjust = clamp((mean.x-H)*.44 + (mean.w-s.base)*.50, -.26*H, .26*H);
  float share = mix(1.,(H + adjust)/max(1.,top),deep);
  float midH = min(.985,(.660 + middle*1.02)*share);
  float nearH = max(.10, .355 + front*.95) * (.4 + .6*share);
  float mist = smoothstep(.04,.82,1-f+.23*front);
  float3 far = mix(dusk,fog,.13 + mist*.45 + .21*exp(-max(0.,topD)*1.47));
  float clearing = smoothstep(.03,.58,midH-f);
  float3 mid = mix(dusk,snow,.513 + .245*clearing + .11*exp(-abs(midH-f)*H*1.7));
  float3 near = mix(snow,fog,smoothstep(.00,.50,nearH-f));
  float soft = max(width,.59) + wet*.23 - .06*ice;
  float proj = rsqrt(1+s.tilt*s.tilt);
  float m = smoothstep(-soft,soft,(midH-f)*top*proj) * smoothstep(2.5,6.7,H);
  float n = smoothstep(-width,width,(nearH-f)*top*proj) * smoothstep(1.,4.5,H);
  float3 c = mix(mix(far,mid,m),near,n);
  c = mix(c, mix(fog,snow,f), .45*(1-deep));
  c = mix(c, snow, .40*ice*n);
  c += (vn(float2(g,y)*1.34) - .5) * .010;
  a *= mix(mix(.86,.97,warm), 1., max(max(m, n), 1 - deep));                                              // the furthest range lets the picture behind it through
  return bankOver(saturate(c)*mix(1.,.83,u.dark),a,low-y,contact,s.seen);
}
