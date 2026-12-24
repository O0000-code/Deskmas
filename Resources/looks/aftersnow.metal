// Three banks. The common section deals only with the captured geometry and compositing.
// Heights are in points. All colour triples below are straight until the final over.
struct Shelf {
    float H, lip, y, x, phase, visible;
    float topAA, footAA, slope, lift, ramp;
    float4 state;
};

static Shelf shelfAt(BO i, Ledge k, constant Column *h, constant U &u, float soft) {
    Shelf f;
    float e = min(i.q.x, k.width - i.q.x);
    float fall = corner(e, k.radius);
    float strain = saturate((i.q.y + fall + 1.) / 15.);
    float x = i.q.x - k.lean * strain * strain;
    float s = clamp(x * .5, 0., float(k.count - 1));
    uint j = min(uint(s), k.count - 2);
    float t = s - j;
    constant Column *p = h + k.first;
    float4 a = p[j ? j - 1 : 0].a, b = p[j].a, c = p[j+1].a, d = p[min(j+2,k.count-1)].a;
    // Filter the endpoints independently. An empty pair stays empty even next
    // to a tall wall, and both incident intervals agree on their shared value.
    float edge = abs(c.x-b.x);
    float u0 = soft*(1.-smoothstep(1.2,4.,max(abs(b.x-a.x),edge)))*smoothstep(0.,.8,b.x);
    float u1 = soft*(1.-smoothstep(1.2,4.,max(abs(d.x-c.x),edge)))*smoothstep(0.,.8,c.x);
    float4 l = mix(b,(a+4.*b+c)/6.,u0);
    float4 r = mix(c,(b+4.*c+d)/6.,u1);
    float4 bend = .5*t*(1.-t)*mix(2.*b-a-c,2.*c-b-d,t);
    float4 v = clamp(mix(l,r,t)+bend*(1.-mix(u0,u1,t)),min(l,r),max(l,r));
    float shoulder = smoothstep(-.45,4.5,e);
    f.H = max(0.,v.x * (.25 + .75*shoulder));
    f.lift = v.w - fall;
    f.y = i.q.y - f.lift;
    f.lip = (2.48*v.y/(v.y+1.84) + .18) * smoothstep(0.,3.,f.H);
    f.slope = (mix(c.x,d.x,t)-mix(a.x,b.x,t))*.25;
    f.ramp = (mix(c.w,d.w,t)-mix(a.w,b.w,t))*.25;
    f.x = x - k.slip - (k.radius > 21. ? .5*k.width : 0.);
    f.phase = k.seed*6.1;
    f.state = saturate(mix(p[j].b,p[j+1].b,t));
    f.visible = shown(h,k,i.q.x)*smoothstep(-.25,.45,e)*smoothstep(.0,.45,f.H);
    float pixel = 1./u.scale;
    f.topAA = max(pixel,length(float2(dfdx(f.H-f.y),dfdy(f.H-f.y))));
    f.footAA = max(pixel,length(float2(dfdx(f.y+f.lip),dfdy(f.y+f.lip))));
    return f;
}

static float sfMask(float inside, float px) {
    return saturate(.5 + inside/px);
}
static float4 sfOver(Shelf f, float3 rgb, float opacity, float cap, float foot,
                     float contact, float border, constant U &u) {
    float top = sfMask(cap,f.topAA);
    float bottom = sfMask(foot,f.footAA);
    float body = top*bottom*opacity;
    float strength = smoothstep(.10,3.,f.H);
    float shade = contact * strength * saturate(1.+foot/1.9) * saturate(1.+foot/1.9)
                * (1.-bottom) * top * (1.-smoothstep(2.2,3.4,-f.y));
    float key = border * (1.-top) * sfMask(cap+.59*min(2.4,f.topAA*u.scale),f.topAA) * bottom;
    float4 film = float4(saturate(rgb)*(1.-.18*u.dark),1.)*body;
    film += float4(.135,.215,.33,1.)*shade + float4(.38,.51,.67,1.)*key;
    return film*f.visible;
}

// A — After Snow. Resolve a sunlit shelf and a front face separately.
// The light looks further across the ledge than the silhouette filter.
fragment float4 aftersnowBank(BO i [[stage_in]], constant Ledge *b [[buffer(0)]],
                      constant U &u [[buffer(1)]], constant Column *h [[buffer(2)]],
                      texture2d<float> paper [[texture(1)]]) {
    Ledge k = b[i.id];
    Shelf f = shelfAt(i,k,h,u,.64);
    float down = f.H-f.y, up = f.y+f.lip;
    if (f.visible <= 0. || down < -1.8-f.topAA || up < -2.3-f.footAA) discard_fragment();
    float wet = f.state.z, ice = f.state.w, loose = 1.-f.state.y;
    float pack = smoothstep(.27,.66,f.state.x);
    float depth = smoothstep(.3,7.,f.H);
    float powder = (1.-.76*wet)*(1.-.65*ice)*(1.-.47*pack);
    float2 g = float2(f.x+f.phase,f.y+f.phase*.81);
    float drift = vn(float2(g.x*.034,3.21))-.5;
    float mound = vn(float2(g.x*.142,7.1))-.5;
    float chip = vn(g*float2(.53,.88))-.5;
    float grit = vn(g*1.27)-.5;
    float scale = saturate(u.scale-.65);
    float dust = vn(g*2.05+12.)-.5;
    float rim = depth*(1.35*mound+.58*chip)+.74*grit+scale*.49*dust;
    float cap = down+powder*rim*smoothstep(.3,2.4,f.H);
    float crumb = vn(g*float2(.36,.58)+21.7)-.5;
    float lobe = vn(float2(g.x*.073,48.6))-.5;
    float fray = (.35*chip+.98*grit+.57*dust*scale+.94*crumb)*(.46+.54*powder);
    float toe = up+depth*(fray*(.79+.63*lobe)+.88*lobe*powder);

    float x = i.q.x;
    float4 left = at(h,k,x-9.), right = at(h,k,x+7.);
    float4 closeL = at(h,k,x-3.6);
    // A projection from a broad light. A rise close by occludes more sky.
    float hood = .31*saturate((left.x+left.w-f.H-f.lift-2.1)*.138)
               + .69*saturate((closeL.x+closeL.w-f.H-f.lift-.85)*.168);
    float tilt = clamp((right.x-left.x)/11.,-.85,.85);
    float wind = .5+drift;
    float micro = (chip*.60+grit*.77+dust*scale*.52);
    float relief = vn(g*float2(.094,.167)+8.)-.5;
    float fold = vn(g*float2(.24,.39)+11.4)-.5;
    float bend = .466+.46*drift+.13*mound-.149*tilt+.095*lobe;
    float faceDepth = (down+depth*(.55*micro+2.2*relief+1.34*fold))/(f.H+f.lip+.05);
    float faceK = smoothstep(bend-.185,bend+.235,faceDepth);
    float cave = (1.-smoothstep(-.54,1.27+1.14*wind,toe+micro*.54+fold*.81))*depth;
    float cavities = smoothstep(.06,.61,-micro)*smoothstep(.26,.93,faceDepth);
    float side = smoothstep(.34,1.85,-f.slope)*smoothstep(.4,3.,up);
    constexpr sampler linearSky(filter::linear,address::clamp_to_edge);
    float3 sky = paper.sample(linearSky,i.p/u.size,level(0.)).rgb;
    float3 tint = clamp(sky-dot(sky,float3(.28,.58,.14)),-.32,.32)*u.sky.w;
    float3 capColor = float3(.983,.988,.985) + .038*tilt + tint*.020;
    float3 faceColor = float3(.744,.826,.916) + .082*tilt + tint*.12;
    faceColor += float3(.087,.072,.053)*(drift+.52*mound);
    float wash = vn(float2(g.x*.018,.32))-.5;
    float winter = 1.-max(ice,wet);
    float path = smoothstep(-.19,.28,faceDepth-.5+.26*wash-.35*mound);
    float3 col = mix(capColor,faceColor,.80*faceK+.20*path);
    // Soft cross-light on a broken lip. The sun-facing shoulders retain a little warm light.
    float scarp = saturate(.42*f.slope+tilt+.21);
    float3 light = float3(.142,.112,.082)*(wash+.62*scarp)*(.14+.86*faceK);
    col += light*depth;
    float footing = (1.-smoothstep(-.42,1.73,toe+.55*crumb)) * smoothstep(.9,7.,f.H);
    col -= footing*float3(.089,.074,.054)*(.59+.69*wind-.89*lobe);
    // Twin levels of light under a porous edge. Individual grains break the dark seam.
    col += smoothstep(.14,.40,grit+.3*chip)*footing*.102*powder*scale;
    col += float3(.088,.065,.047)*(relief+.61*fold)*depth + .019*(.5-faceK);
    float rake = smoothstep(-.23,.43,relief+.56*mound+crumb*.34);
    col += float3(.083,.061,.037)*(rake-.32)*faceK*depth;
    col -= float3(.128,.105,.086)*cave + float3(.145,.109,.086)*(hood*(1.-.32*faceK)+.68*side);
    col += (.016+.046*faceK)*micro*(.68+.32*powder);
    col -= (.045+.035*loose)*cavities + pack*float3(.064,.044,.022);
    col -= wet*float3(.088,.065,.033)*(.68+.56*faceK+.47*chip);
    float fissure = smoothstep(.225,.438,abs(fold+.32*crumb));
    col -= wet*(.032+.04*faceK)*fissure;
    // Air pockets join into broader, greyer depressions when the surface is soaked.
    col -= wet*float3(.098,.081,.052)*smoothstep(-.32,.41,-relief-.37*fold);
    col += .026*winter*powder*faceK*crumb;
    col += ice*(.030+.03*grit+.03*chip+.058*fissure);
    col += (wet*.105+ice*.19)*(1.-smoothstep(.08,.63,abs(cap-.67)))*smoothstep(-.12,.22,mound);
    col += smoothstep(.393,.52,grit+chip*.34)*(.063+ice*.149+wet*.066)*scale;
    return sfOver(f,col,1.-.12*wet,cap,toe,.315,.235,u);
}
