#include <metal_stdlib>
using namespace metal;
// Everything is measured in points from the top left of the screen. Colours leave premultiplied.
struct Spot { float2 p, e, half_; float angle, alpha, tone, tile, soft, glow; };             // e = half of the streak it leaves in one exposure; tile: -1 a dot, -2 water, others a picture of a clump
struct Ledge { float2 origin; float width, radius; uint first, count; float top, seed, lean, slip, low, opacity; float2 span, axis; };
struct Column { float4 a, b; };                                                              // depth, overhang, how visible, height of the ledge itself; density
struct Stem { float2 a, b; float w, alpha, rank, pad; };
struct Cone { float2 p, d; float w, seed, hide, pad; };
struct U { float2 size; float scale, time, dark, look; float2 pad2; float4 sky; float lift; };    // lift: how far down the screen the pane begins; sky: the mean colour of the wallpaper, evened out in brightness
constant float GLASS = 1, STRATA = 2, GRAIN = 3, PIXEL = 4, REAL = 5, CELL = 3;                  // u.look: how flakes, frost and ice are drawn, Look.style in the app; REAL is any look that goes with photographs of flakes
constant float3 WHITE = float3(.992, .996, 1), COOL = float3(.845, .90, .965), INK = float3(.26, .37, .54), WATER = float3(.56, .74, .93);

static float h1(float2 p) { p = fract(p * float2(.1031, .1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
static float vn(float2 p) { float2 i = floor(p), f = p - i; f = f * f * (3 - 2 * f);
  return mix(mix(h1(i), h1(i + float2(1, 0)), f.x), mix(h1(i + float2(0, 1)), h1(i + 1), f.x), f.y); }
static float fbm(float2 p) { return vn(p) * .55 + vn(p * 2.13 + 7) * .28 + vn(p * 4.4 + 19) * .17; }
static float4 place(float2 p, constant U &u) { return float4(p / u.size * float2(2, -2) + float2(-1, 1), 0, 1); }
static float cover(float d, constant U &u) { return saturate(d * u.scale + .5); }                    // d: distance inside the edge
static float segment(float2 p, float2 a, float2 b) { float2 d = b - a, q = p - a; return length(q - d * saturate(dot(q, d) / max(dot(d, d), 1e-4))); }

// ---- flakes, lumps, powder, drops ----
struct FO { float4 pos [[position]]; float2 q; float2 e [[flat]]; float2 h [[flat]]; float4 k [[flat]]; float tile [[flat]]; };
vertex FO flakeV(uint v [[vertex_id]], uint i [[instance_id]], constant Spot *f [[buffer(0)]], constant U &u [[buffer(1)]]) {
  Spot k = f[i]; float2 c = float2(v & 1, v >> 1) * 2 - 1, a = abs(k.half_); FO o;
  if (u.look != REAL && k.tile >= 0) { a = float2(min(5., a.x * .52), min(5., a.y * .52)); k.half_ = a; k.tile = -3; k.e *= .5; k.soft = .12; }    // the flat looks know only simple flakes
  o.e = k.e; o.h = k.half_; o.k = float4(k.angle, k.alpha, k.tone, k.soft); o.tile = k.tile;
  if (u.look == PIXEL) { float r = max(a.x, a.y) > 2.7 ? CELL * 1.5 : CELL * .5; float2 p = (floor(k.p / CELL) + .5) * CELL; o.q = c * r; o.pos = place(p + o.q, u); return o; }
  float r = (k.tile < 0 ? max(a.x, a.y) * (1 + k.soft) : length(a)) + 1, l = length(k.e); float2 d = l > .01 ? k.e / l : float2(1, 0), n = float2(-d.y, d.x);
  float2 q = d * c.x * (r + l) + n * c.y * r; o.pos = place(k.p + q, u); o.q = q; return o;
}
static float3 snowTone(float t) { return t < .5 ? mix(float3(.54, .63, .77), float3(.80, .865, .945), t * 2) : mix(float3(.80, .865, .945), WHITE, t * 2 - 1); }
fragment float4 flakeF(FO i [[stage_in]], constant U &u [[buffer(1)]], texture2d<float> atlas [[texture(0)]]) {
  float cs = cos(i.k.x), sn = sin(i.k.x), a, tone = i.k.z; bool flat = u.look != REAL;
  if (i.tile == -2) {                                                                    // water
    if (u.look == PIXEL) return float4(WATER, 1) * i.k.y;
    float2 q = i.q; float ee = dot(i.e, i.e); if (ee > 1e-4) q -= i.e * clamp(dot(q, i.e) / ee, -1., 1.); q /= i.h; float d = length(q); a = cover((1 - d) * i.h.x, u) * i.k.y;
    if (flat) return float4(mix(WATER, WHITE, u.look == GLASS ? .45 : .12) * a * .92, a * .92);
    float3 c = mix(float3(.42, .55, .70), float3(.80, .89, .97), saturate(.5 + q.y * .6)); c = mix(c, float3(1), smoothstep(.45, .1, length(q - float2(-.3, -.35)))); a *= mix(.62, .9, d); return float4(c * a, a);
  }
  if (flat) {
    float3 c = i.tile == -3 ? snowTone(tone) : mix(COOL, WHITE, smoothstep(.2, .8, tone));
    if (u.look == PIXEL) { if (i.h.x > 2.7 && min(abs(i.q.x), abs(i.q.y)) > CELL * .5) discard_fragment(); a = smoothstep(.12, .3, i.k.y); return float4(c * a, a); }
    float ee = dot(i.e, i.e), size = i.h.x; float2 q = i.q;
    if (u.look == STRATA && i.tile == -3 && size > 1.9) {                                // a flake as a map would mark it: three strokes
      q = float2(q.x * cs + q.y * sn, -q.x * sn + q.y * cs); float d = 9; for (int k = 0; k < 3; k++) { float t = k * M_PI_F / 3; float2 r = float2(cos(t), sin(t)) * size * 1.25; d = min(d, segment(q, -r, r)); }
      a = cover(.36 - d, u) * i.k.y; return float4(c * a, a); }
    if (ee > 1e-4) q -= i.e * clamp(dot(q, i.e) / ee, -1., 1.);
    a = cover(size * (u.look == GRAIN ? .86 : 1) - length(q), u) * size / (size + sqrt(ee) * .8) * i.k.y * (u.look == GLASS && i.tile == -3 ? .72 : 1); return float4(c * a, a);
  }
  if (i.tile < 0) {                                                                      // a small dot, a little lumpy
    float ee = dot(i.e, i.e), size = i.h.x, px = 1 / (u.scale * size), soft = i.k.w; float2 q = i.q; if (ee > 1e-4) q -= i.e * clamp(dot(q, i.e) / ee, -1., 1.);
    q = float2(q.x * cs + q.y * sn, -q.x * sn + q.y * cs); q.y *= i.h.x / i.h.y;
    float d = length(q) / size, an = atan2(q.y, q.x), lump = 1 - .20 * (.5 + .5 * sin(an * 3 + i.k.x * 5)) - .15 * (.5 + .5 * sin(an * 5 - i.k.x * 3));
    a = (1 - smoothstep(max(0., 1 - soft - px), 1 + soft + px, d / mix(lump, 1., soft))) * size / (size + sqrt(ee) * .8);                  // the same light spread along the streak
  } else {                                                                               // a picture of a real clump (scripts/flakes.py), smeared along its path
    constexpr sampler s(filter::linear, mip_filter::linear, address::clamp_to_edge);
    float2 cell = float2(fmod(i.tile, 12.), floor(i.tile / 12)), grid = float2(1. / 12, 1. / 8); float lod = log2(max(1., 64 / (2 * abs(i.h.y) * u.scale))); a = 0;
    int n = dot(i.e, i.e) * u.scale * u.scale > .5 ? 2 : 0;
    for (int k = -n; k <= n; k++) { float2 q = i.q - (n ? i.e * float(k) / float(n) : float2(0)); q = float2(q.x * cs + q.y * sn, -q.x * sn + q.y * cs) / i.h * .5 + .5;
      if (all(q > 0) && all(q < 1)) a += atlas.sample(s, (cell + clamp(q, .02, .98)) * grid, level(min(lod, 4.))).r; }
    a = saturate(a / float(2 * n + 1) * 1.12);
  }
  a *= i.k.y; return float4(snowTone(tone) * a, a);
}

// ---- hoar frost ----
struct SO { float4 pos [[position]]; float x, along, alpha, w; float len [[flat]]; float2 a [[flat]]; float2 b [[flat]]; };
vertex SO stemV(uint v [[vertex_id]], uint i [[instance_id]], constant Stem *s [[buffer(0)]], constant U &u [[buffer(1)]]) {
  Stem k = s[i]; if (u.look != REAL) k.w *= k.rank < .5 ? 1.35 : 1.15;
  float2 d = k.b - k.a; float l = length(d); d = l > 1e-4 ? d / l : float2(0, -1); float2 n = float2(-d.y, d.x); float side = float(v & 1) * 2 - 1, t = float(v >> 1), r = u.look == PIXEL ? 4 : k.w + .7 + 1 / u.scale;
  SO o; o.pos = place(mix(k.a, k.b, t) + n * side * r + (u.look == PIXEL ? d * (t * 2 - 1) * 3 : float2(0)), u); o.x = side * r; o.along = t; o.alpha = k.alpha; o.w = k.w; o.len = l; o.a = k.a; o.b = k.b; return o;
}
fragment float4 stemF(SO i [[stage_in]], constant U &u [[buffer(1)]]) {
  if (u.look == PIXEL) { float2 p = (floor((i.pos.xy + float2(0, u.lift)) / u.scale / CELL) + .5) * CELL; if (segment(p, i.a, i.b) > 1.35) discard_fragment(); float a = smoothstep(.2, .5, i.alpha); return float4(WHITE * a, a); }
  float w = i.w * (1 - .75 * i.along), px = .5 / u.scale, x = abs(i.x), k = i.alpha * (1 - .25 * i.along), a = (1 - smoothstep(w - px, w + px, x)) * k;
  if (u.look == GRAIN) { float s = 1.7, q = (fract(i.along * i.len / s) - .5) * s; a = cover(.62 * (1 - .3 * i.along) - length(float2(q, x)), u) * k; return float4(WHITE * a, a); }
  float rim = (1 - smoothstep(w, w + .7, x)) * (u.look == REAL ? .26 : .20) * k * (1 - a);                          // clear ice is darker at its edge; that keeps it readable in front of a white window
  float3 c = u.look == REAL ? mix(float3(.80, .88, .97), float3(1), .35 + .65 * i.along) : WHITE; if (u.look == GLASS) a *= .74; return float4(c * a + float3(.42, .58, .80) * rim, a + rim);
}

// ---- icicles ----
struct CO { float4 pos [[position]]; float2 q; float2 k [[flat]]; float seed [[flat]]; float hide [[flat]]; float2 p [[flat]]; float2 d [[flat]]; };
vertex CO coneV(uint v [[vertex_id]], uint i [[instance_id]], constant Cone *s [[buffer(0)]], constant U &u [[buffer(1)]]) {
  Cone k = s[i]; float l = max(length(k.d), .01), r = k.w * 1.3 + (u.look == PIXEL ? 4 : 1.5); float2 d = k.d / l, n = float2(-d.y, d.x), c = float2(float(v & 1) * 2 - 1, v >> 1), q = float2(c.x * r, mix(-1., l + 2, c.y));
  CO o; o.pos = place(k.p + n * q.x + d * q.y, u); o.q = q; o.k = float2(k.w, l); o.seed = k.seed; o.hide = k.hide; o.p = k.p; o.d = d; return o;
}
/// Half the width at y down from the root: the shape icicles settle into, three quarters power of the distance from the tip, with the shallow rings real ones have.
static float taper(float w, float l, float y, float rings) { float t = saturate(1 - y / l); return w * pow(t, .75) * (1 + rings * sin(y * 2.4)) + .28 * step(0., y); }
fragment float4 coneF(CO i [[stage_in]], constant U &u [[buffer(1)]]) {
  float2 q = i.q; float w = i.k.x, l = i.k.y; if (q.y > l * i.hide) discard_fragment();
  if (u.look == PIXEL) { float2 c = (floor((i.pos.xy + float2(0, u.lift)) / u.scale / CELL) + .5) * CELL - i.p; q = float2(dot(c, float2(-i.d.y, i.d.x)), dot(c, i.d)); if (q.y < -1 || q.y > l || abs(q.x) > max(1.5, taper(w, l, q.y, 0))) discard_fragment(); return float4(q.x < 0 ? WHITE : COOL, 1); }
  float r = taper(w, l, q.y, u.look == REAL ? .07 : 0), d = min(min(r - abs(q.x), l - q.y), q.y + .2), a = cover(d, u), x = q.x / max(r, .2);
  if (u.look == REAL) {                                                                  // clear ice: bright where it gathers the sky, dark at the edge, milky in the middle
    float ring = .5 + .5 * sin(q.y * 2.4 + 1.2); float3 c = mix(float3(.60, .72, .86), float3(.93, .965, 1), smoothstep(1., .15, abs(x + .15))); c = mix(c, float3(1), smoothstep(.22, .02, abs(x + .42)) * .9 * (.6 + .4 * ring));
    a *= mix(.90, .60, smoothstep(.1, .9, abs(x)) * .6 + .4 * q.y / l); return float4(c * a, a); }
  float line = saturate((d + .55) * u.scale) * (1 - a) * .26;
  if (u.look == GRAIN) { float s = 1.5; float2 g = floor(q / s); a = 0; for (int m = 0; m < 9; m++) { float2 c = g + float2(m % 3 - 1, m / 3 - 1), o = (c + .5 + (float2(h1(c + i.seed), h1(c + i.seed + 9)) - .5) * .7) * s; if (abs(o.x) < taper(w, l, o.y, 0) + .2 && o.y > -.5 && o.y < l) a = max(a, cover(.70 - length(q - o), u)); } return float4(WHITE * a, a); }
  float3 c = u.look == GLASS ? WHITE : mix(COOL, WHITE, .55 - .45 * x); if (u.look == GLASS) a *= mix(.46, .9, smoothstep(.45, 1., abs(x)));
  if (u.look == STRATA) c = mix(c, INK, .38 * smoothstep(.22, .0, abs(fract(q.y / 2.6) - .5) * 2.6 - .1) * step(1.5, w));                  // the rings it grew by
  return float4(c * a + INK * line, a + line);
}

// ---- lying snow ----
struct BO { float4 pos [[position]]; float2 q, p; uint id [[flat]]; };
// Keep the material coordinates of a falling piece, including its neighbours for lighting.
static float2 bankVertex(uint v, Ledge k, thread float2 &q) {
  float2 bounds = k.span.y > k.span.x ? k.span : float2(-6., k.width + 6);
  q = float2(bounds[v & 1], (v >> 1) ? -(k.radius + 10) + min(0., k.low) : k.top + 10);
  return k.origin + k.axis * q.x + float2(k.axis.y, -k.axis.x) * q.y;
}
vertex BO bankV(uint v [[vertex_id]], uint i [[instance_id]], constant Ledge *b [[buffer(0)]], constant U &u [[buffer(1)]]) {
  BO o; o.p = bankVertex(v, b[i], o.q); o.pos = place(o.p, u); o.id = i; return o;
}
/// One quantity at x, through a smooth curve.
static float4 at(constant Column *h, Ledge k, float x) {
  float s = clamp(x / 2, 0., float(k.count - 1)); uint i = min(uint(s), k.count - 2); float f = s - i;
  float4 a = h[k.first + (i ? i - 1 : 0)].a, b = h[k.first + i].a, c = h[k.first + i + 1].a, d = h[k.first + min(i + 2, k.count - 1)].a, r = b + .5 * f * (c - a + f * (2 * a - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a)));
  return float4(max(r.xyz, 0.), r.w);
}
static float corner(float e, float r) { float c = max(0., r - max(e, 0.)); return r - sqrt(max(0., r * r - c * c)); }

/// Where another window lies in front, the snow ends exactly at its edge.
static float shown(constant Column *h, Ledge k, float x) { float s = clamp(x / 2, 0., float(k.count - 1)); uint i = min(uint(s), k.count - 2); return k.opacity * smoothstep(.3, .7, mix(h[k.first + i].a.z, h[k.first + i + 1].a.z, s - i)); }

// The flat looks share one clean outline: the same snow, evened out over a few points, so that a cut keeps its walls and loses its crumbs.
struct Face { float H, top, low, seen, d, up; float2 g; };                                    // d: distance inside the edge, up: 0 at the foot ... 1 at the surface, g: a place in the snow itself
static float4 even(constant Column *h, Ledge k, float x) {
  float s = clamp(x / 2, 0., float(k.count - 1)); int i = int(s), n = int(k.count) - 1; float f = s - i; const float w[7] = {0, 1, 3, 4, 3, 1, 0}; float4 r = 0;
  for (int j = -2; j <= 3; j++) r += h[k.first + clamp(i + j, 0, n)].a * mix(w[j + 3], w[j + 2], f);
  return r / 12;
}
static float4 outline(constant Column *h, Ledge k, float x) {                                  // depth, top, bottom, how visible
  float e = min(x, k.width - x), sag = corner(e, k.radius); float4 S = even(h, k, x); float r = clamp(S.x * .9, 3., 15.), z = 1 - saturate((e + 1) / r), H = S.x * sqrt(max(0., 1 - z * z)) * smoothstep(0., 3.5, e);       // round shoulders, and nothing on the very end, where it would hang beside the corner as a speck
  return float4(H, S.w - sag + H, S.w - sag - S.y * .8 - .4 * saturate(H - 1), shown(h, k, x));
}
static Face face(constant Column *h, Ledge k, float2 q) {
  float seen = shown(h, k, q.x); q.x -= k.lean * pow(saturate((q.y + 2) / 14), 1.3); float4 o = outline(h, k, q.x), r = outline(h, k, q.x + 1), l = outline(h, k, q.x - 1); Face f; float s = (r.y - l.y) / 2, t = (r.z - l.z) / 2;
  f.H = o.x; f.top = o.y; f.low = o.z; f.seen = seen; f.d = min((f.top - q.y) / sqrt(1 + s * s), (q.y - f.low) / sqrt(1 + t * t)); f.up = saturate((q.y - f.low) / max(f.top - f.low, .5)); f.g = float2(q.x - k.slip, q.y); return f;
}
static float3 shade(float3 c, constant U &u) { return c * mix(1., .80, u.dark); }
/// Colour with a hairline outside its edge, so that white snow can be told from a white window.
static float4 lined(float3 c, float a, Face f, constant U &u, float strength) { float line = saturate((f.d + .6) * u.scale) * (1 - saturate(f.d * u.scale + .5)) * strength; return float4(c * a + INK * line, a + line) * f.seen; }

fragment float4 glassBank(BO in [[stage_in]], constant Ledge *b [[buffer(0)]], constant U &u [[buffer(1)]], constant Column *h [[buffer(2)]], texture2d<float> paper [[texture(1)]]) {
  Face f = face(h, b[in.id], in.q); if (f.H < .12 || f.seen < .01 || f.d < -1.5) discard_fragment(); constexpr sampler s(filter::linear, address::clamp_to_edge);
  float3 c = u.sky.w > .01 ? paper.sample(s, in.p / u.size).rgb : COOL * .92; float l = dot(c, float3(.3, .59, .11)); c = saturate(mix(float3(l), c, 1.3) * mix(1., .58 / max(l, .1), .75 * smoothstep(.62, .3, l))); c = mix(c, WHITE, .69 + .18 * f.up);        // the colour of the wallpaper, dark ones lifted to a middle tone, then much lighter: what macOS does with its own panels
  float rim = saturate(1.3 - abs(f.d - .5) * 1.1) * smoothstep(.45, .8, f.up); c = mix(c, float3(1), rim * .95); float a = cover(f.d, u) * mix(.84, 1., rim); return lined(shade(c, u), a, f, u, .26);
}
fragment float4 strataBank(BO in [[stage_in]], constant Ledge *b [[buffer(0)]], constant U &u [[buffer(1)]], constant Column *h [[buffer(2)]], constant float4 *m [[buffer(3)]]) {
  Ledge k = b[in.id]; Face f = face(h, k, in.q); if (f.H < .12 || f.seen < .01 || f.d < -1.5) discard_fragment();
  float s = clamp(f.g.x + k.slip, 0., float(k.count - 1) * 2) / 2; int i = int(s), n = int(k.count) - 1; float t = s - i, age = 0, line = 0, y = in.q.y - (f.top - f.H); const float w[7] = {0, 1, 3, 4, 3, 1, 0}; float4 A = 0, B = 0;
  for (int j = -2; j <= 3; j++) { uint c = (k.first + clamp(i + j, 0, n)) * 2; float q = mix(w[j + 3], w[j + 2], t) / 12; A += m[c] * q; B += m[c + 1] * q; }
  for (int j = 0; j < 8; j++) { float L = j < 4 ? A[j] : B[j - 4]; if (L < .25) continue; age += saturate((L - y) * u.scale + .5); if (L < f.H - .5) line = max(line, saturate((.34 - abs(L - y)) * u.scale + .5)); }
  float3 c = mix(float3(.60, .715, .855), WHITE, pow(.76, age)); c = mix(c, INK, line * .42); return lined(shade(c, u), cover(f.d, u), f, u, .34);                              // each layer below is one weather older
}
fragment float4 grainBank(BO in [[stage_in]], constant Ledge *b [[buffer(0)]], constant U &u [[buffer(1)]], constant Column *h [[buffer(2)]]) {
  Ledge k = b[in.id]; float s = 1.9; float4 o = outline(h, k, in.q.x); if (o.x < .12 || o.w < .01 || in.q.y > o.y + 6) discard_fragment(); float2 g = float2(in.q.x - k.slip, in.q.y), c = floor(g / s); float a = 0; float3 col = WHITE;
  for (int n = 0; n < 9; n++) { float2 q = c + float2(n % 3 - 1, n / 3 - 1), r = float2(h1(q + k.seed), h1(q + k.seed + 41)), p = (q + .5 + (r - .5) * .85) * s; float4 O = outline(h, k, p.x + k.slip); float e = O.y - p.y;
    if (e < 0 || p.y < O.z - .3 || (e < 2.2 && r.x + r.y > 1.25)) continue;                                      // the surface comes apart into single grains
    float z = cover(s * mix(.40, .66, r.y) - length(g - p), u); if (z > a) { a = z; col = mix(COOL, WHITE, r.x > .78 ? .2 : smoothstep(14., 1., e) * .6 + .4); } }
  float under = smoothstep(1.2, 5., o.y - in.q.y) * smoothstep(-.2, 1., in.q.y - o.z) * .86; float A = max(a, under); col = mix(mix(COOL, WHITE, .15), col, A > 0 ? saturate(a / A) : 1); A *= o.w; return float4(shade(col, u) * A, A);
}
fragment float4 pixelBank(BO in [[stage_in]], constant Ledge *b [[buffer(0)]], constant U &u [[buffer(1)]], constant Column *h [[buffer(2)]]) {
  Ledge k = b[in.id]; float2 c = floor(in.q / CELL); float4 o = outline(h, k, (c.x + .5) * CELL); if (o.x < .12 || shown(h, k, in.q.x) < .5 * k.opacity) discard_fragment(); float y = (c.y + .5) * CELL, deep = o.y + .6 - y; bool in0 = deep > 0 && y > o.z - .6 * CELL;
  if (!in0) { float l = outline(h, k, (c.x - .5) * CELL).y + .6, r = outline(h, k, (c.x + 1.5) * CELL).y + .6; bool next = y > o.z && (deep > -CELL || l > y || r > y); if (!next) discard_fragment(); return float4(INK, 1) * .13 * k.opacity; }        // a faint step around it, for white windows
  const float bayer[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5}; int bx = int(c.x + 4000) & 3, by = int(c.y + 4000) & 3; float t = y < o.z + .6 * CELL ? 2 : min(.52, (deep - CELL) / 17); return float4(shade((bayer[by * 4 + bx] + .5) / 16 < t ? float3(.735, .845, .96) : WHITE, u), 1) * k.opacity;
}

// Realistic: seen from the front, a bank is a cushion with light on it.
