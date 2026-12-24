// Wintering in: a few houses and firs that stand on a ledge, in front of the desktop and behind its snow. Village.swift says where.
// A house is drawn in its own units, ten or so from foot to ridge, x along the ledge and z up. v is how it is drawn, Look.craft in the app.
struct Home { float2 p, clip; float size, kind, cap, lit, seed, far, up, alpha; };           // p: the foot; clip: what is not hidden by other windows; cap: how much snow lies on it; far: 0 near ... 1 in the haze; up: how much of it has come out of the ground
struct HO { float4 pos [[position]]; float2 q; uint id [[flat]]; };
constant float PAINT = 0, PAPER = 1, PANE = 2, DOTS = 3, PIXELS = 4;
constant float COTTAGE = 0, CHURCH = 1, FIR = 2, TREE = 3, LAMP = 4, TOWN = 5, HALL = 6, SNOWMAN = 7;

vertex HO homeV(uint v [[vertex_id]], uint i [[instance_id]], constant Home *b [[buffer(0)]], constant U &u [[buffer(1)]]) {
  Home k = b[i]; float2 c = float2(v & 1, v >> 1), lo = k.kind == COTTAGE ? float2(-6.4, 0) : k.kind == CHURCH ? float2(-4.2, 0) : k.kind == LAMP ? float2(-9, 0) : k.kind == TOWN ? float2(-3.6, 0) : k.kind == HALL ? float2(-6.6, 0) : k.kind == SNOWMAN ? float2(-3.6, 0) : float2(-5, 0), hi = k.kind == COTTAGE ? float2(12.4, 12.5) : k.kind == CHURCH ? float2(12.4, 24) : k.kind == LAMP ? float2(9, 19) : k.kind == TOWN ? float2(3.6, 16.5) : k.kind == HALL ? float2(6.6, 22) : k.kind == SNOWMAN ? float2(3.6, 9) : float2(5, 13);
  if (k.size < 0) { float t = lo.x; lo.x = -hi.x; hi.x = -t; }                                // a mirrored one
  float s = abs(k.size); HO o; o.q = mix(lo, hi, c) * s; o.pos = place(k.p + float2(o.q.x, -o.q.y), u); o.id = i; return o;
}
static float box(float2 q, float2 a, float2 b) { return min(min(q.x - a.x, b.x - q.x), min(q.y - a.y, b.y - q.y)); }                 // distance inside, like all below
static float lft(float2 q, float2 a, float2 b) { float2 d = normalize(b - a); return dot(q - a, float2(-d.y, d.x)); }                // left of the line from a to b
static float four(float2 q, float2 a, float2 b, float2 c, float2 d) { return min(min(lft(q, a, b), lft(q, b, c)), min(lft(q, c, d), lft(q, d, a))); }   // corners anticlockwise
static float stroke(float2 q, float2 a, float2 b, float r) { return r - segment(q, a, b); }
struct Paints { float3 wall, side, trim, roof, tree, glow, snow, dusk; };
static Paints paints(float v, float seed) {
  Paints p; p.glow = float3(1., .80, .44); p.snow = WHITE; p.dusk = float3(.74, .825, .925);
  if (v == PAINT) { float r = fract(seed * 7.31); p.wall = r < .36 ? float3(.50, .215, .175) : r < .7 ? float3(.52, .39, .30) : float3(.73, .67, .59); p.side = p.wall * float3(.66, .66, .74); p.trim = r < .36 ? float3(.88, .84, .79) : float3(.27, .20, .175); p.roof = float3(.29, .285, .33); p.tree = float3(.155, .275, .255); }
  else if (v == PIXELS) { p.wall = float3(.46, .56, .74); p.side = float3(.33, .42, .60); p.trim = float3(.22, .29, .45); p.roof = float3(.25, .32, .49); p.tree = float3(.21, .42, .47); }
  else { float r = fract(seed * 5.7); p.wall = mix(float3(.50, .63, .73), float3(.41, .53, .66), r); p.side = p.wall * float3(.70, .74, .80); p.trim = float3(.225, .325, .44); p.roof = float3(.315, .435, .555); p.tree = mix(float3(.27, .455, .54), float3(.33, .53, .60), r); }
  return p;
}
static void put(thread float4 &c, float3 k, float m) { c = float4(mix(c.rgb, k, m / max(m + c.a * (1 - m), 1e-4)), m + c.a * (1 - m)); }
static float edge(float d, float px) { return saturate(d / px + .5); }

/// Snow on a slope from a to b: a cushion t thick that hangs a little over the lower end.
static float cushion(float2 q, float2 a, float2 b, float t, float s) {
  float2 d = b - a; float l = length(d); d /= l; float2 n = float2(-d.y, d.x); if (n.y < 0) n = -n; float x = dot(q - a, d), y = dot(q - a, n); if (x < -.5 || x > l + .5) return -1; float e = saturate(min(x + .5, l + .5 - x) / .9);
  return min(t * sqrt(e) * (.86 + .22 * sin(x * 1.7 + s * 9)) - y, y + .16);
}
static void pane(thread float4 &c, Paints p, float2 q, float2 at, float2 r, float px, float on, float arch, float v) {
  float2 d = q - at; float w = arch > 0 ? min(min(r.x - abs(d.x), d.y + r.y), d.y > r.y - r.x ? r.x - length(d - float2(0, r.y - r.x)) : 9) : min(r.x - abs(d.x), r.y - abs(d.y)); if (w < -.6) return;
  put(c, p.trim, edge(w + .26, px)); float3 g = mix(p.trim * .8, mix(p.glow * float3(1, .86, .72), p.glow + float3(0, .10, .22), saturate(.5 + d.y / r.y * .45)), on); put(c, g, edge(w, px));
  if (v != PIXELS && px < .3) put(c, p.trim, max(edge(.07 - abs(d.x), px), edge(.07 - abs(d.y - .1), px)) * edge(w, px) * .85);
}
static float4 cottage(float2 q, constant Home &k, Paints p, float px, float v) {
  float4 c = 0; float t = k.cap; float2 G = float2(0, 7.7), L = float2(-4.6, 3.35), R = float2(4.6, 3.35), E = float2(6.5, 7.7), F = float2(10.7, 3.6); float s = k.seed, two = fract(s * 3.7);
  put(c, p.side * 1.05, edge(box(q, float2(5.0, 5.6), float2(6.3, 9.5)), px)); if (t > .02) put(c, p.snow, edge(min(.12 + .52 * t - length((q - float2(5.65, 9.5)) * float2(.62, 1)) , q.y - 9.4), px));       // chimney
  put(c, p.side, edge(box(q, float2(3.4, -2), float2(9.9, 4.2)), px));
  pane(c, p, q, float2(5.6, 2.35), float2(.62, .86), px, k.lit, 0, v); pane(c, p, q, float2(7.95, 2.35), float2(.62, .86), px, saturate(k.lit * step(.35, two)), 0, v);
  float tiles = four(q, float2(4.2, 3.6), F, E, G); put(c, p.roof, edge(tiles, px)); if (v != PIXELS) put(c, p.roof * .84, edge(min(tiles, .10 - abs(fract(q.y * .9) - .5) * 1.1), px) * .5);
  float gable = min(min(min(lft(q, R, G), lft(q, G, L)), min(q.x + 3.85, 3.85 - q.x)), q.y + 2); put(c, p.wall, edge(gable, px));
  if (v == PAINT) put(c, p.wall * .87, edge(min(gable, .07 - abs(fract(q.x * 1.1) - .5) * .9), px) * .55);                                                                      // boards
  put(c, p.trim, edge(box(q, float2(-.92, -2), float2(.92, 2.75)), px)); put(c, mix(p.trim, p.wall, .45), edge(box(q, float2(-.62, -2), float2(.62, 2.45)), px));
  pane(c, p, q, float2(-2.35, 2.5), float2(.68, .92), px, k.lit, 0, v); pane(c, p, q, float2(2.35, 2.5), float2(.68, .92), px, k.lit, 0, v); pane(c, p, q, float2(0, 4.75), float2(.62, .78), px, k.lit * step(.2, fract(s * 9.1)), 1, v);
  put(c, p.trim, max(edge(stroke(q, G, L, .30), px), edge(stroke(q, G, R, .30), px)));
  if (t > .02) {                                                                              // the blanket on the roof slides down as it melts; the eaves wear a soft edge
    float low = 3.75 + (1 - smoothstep(0., .55, t)) * 3.2 + .22 * sin(q.x * 2.1 + s * 7) + .12 * sin(q.x * 4.7); float sheet = min(min(lft(q, F + float2(.35, .1), E + float2(.35, .1)), lft(q, G, float2(4.2, 3.6))), min(q.y - low, 7.7 + (.22 + .62 * t) * smoothstep(-.6, 1.2, q.x) * smoothstep(7.6, 5.9, q.x) - q.y));
    put(c, p.snow, edge(sheet, px)); put(c, p.dusk, edge(min(sheet, low + .42 - q.y), px) * .8);
    float2 up = float2(0, .22); float a = cushion(q, G + up, L + up, .86 * t + .12, s), b = cushion(q, G + up, R + up, .86 * t + .12, s + .4), m = max(max(a, b), .2 + .74 * t - length((q - G - float2(0, .28)) * float2(.72, 1.05)));
    put(c, p.snow, edge(m, px)); put(c, p.dusk, edge(min(m, .30 - m), px) * edge(G.y - .2 - .94 * abs(q.x) + .45 - q.y, px) * .75); }
  return c;
}
static float4 church(float2 q, constant Home &k, Paints p, float px, float v) {
  float4 c = 0; float t = k.cap, s = k.seed; float2 A = float2(2.2, 8.3), B = float2(8.6, 8.3), C = float2(10.6, 4.6);
  put(c, p.side, edge(box(q, float2(1.8, -2), float2(9.9, 5)), px)); for (int i = 0; i < 3; i++) pane(c, p, q, float2(4.0 + 2.2 * i, 2.7), float2(.5, 1.15), px, k.lit, 1, v);
  float roof = four(q, float2(2.2, 4.6), C, B, A); put(c, p.roof, edge(roof, px));
  if (t > .02) { float low = 4.75 + (1 - smoothstep(0., .55, t)) * 3. + .2 * sin(q.x * 2.3 + s * 5), m = min(min(lft(q, C + float2(.3, .1), B + float2(.3, .1)), q.x - 2.), min(q.y - low, 8.3 + (.3 + .9 * t) * smoothstep(9.4, 7.8, q.x) - q.y)); put(c, p.snow, edge(m, px)); put(c, p.dusk, edge(min(m, low + .4 - q.y), px) * .8); }
  float tower = box(q, float2(-2.3, -2), float2(2.3, 11.6)); put(c, p.wall, edge(tower, px)); put(c, p.wall * .82, edge(min(tower, q.x - 1.1), px) * .6); put(c, p.trim, edge(box(q, float2(-2.55, 11.2), float2(2.55, 11.8)), px));
  pane(c, p, q, float2(0, 9.2), float2(.72, 1.15), px, k.lit, 1, v); put(c, p.trim, edge(.95 - length(q - float2(0, 6.4)), px)); put(c, mix(p.snow, p.glow, .35), edge(.72 - length(q - float2(0, 6.4)), px)); put(c, p.trim, edge(max(stroke(q, float2(0, 6.4), float2(0, 6.95), .07), stroke(q, float2(0, 6.4), float2(.35, 6.25), .07)), px));
  put(c, p.trim, edge(box(q, float2(-.95, -2), float2(.95, 3.1)), px)); put(c, mix(p.trim, p.wall, .4), edge(box(q, float2(-.62, -2), float2(.62, 2.75)), px));
  float spire = min(min(lft(q, float2(2.75, 11.7), float2(0, 19.4)), lft(q, float2(0, 19.4), float2(-2.75, 11.7))), q.y - 11.7); put(c, p.roof, edge(spire, px)); put(c, p.roof * .8, edge(min(spire, q.x - .1), px) * .5);
  if (t > .02) { float w = (19.4 - q.y) * .357; put(c, p.snow, edge(min(spire + .22, min(q.x + w + .1, (.5 + 1.5 * t) * (.45 + .1 * (19.4 - q.y)) - (q.x + w))), px) * smoothstep(11.6, 12.3, q.y)); put(c, p.snow, edge(cushion(q, float2(-2.6, 11.75), float2(2.6, 11.75), .6 * t + .08, s), px)); }
  put(c, mix(p.trim, p.glow, .55), max(edge(stroke(q, float2(0, 19.3), float2(0, 21.6), .13), px), edge(stroke(q, float2(-.6, 20.8), float2(.6, 20.8), .13), px))); return c;
}
/// The same made of squares: two cells wider at every third row, snow on the tips and on the side the wind comes from.
static float4 firCells(float2 q, constant Home &k, Paints p, bool festive) {
  float s = abs(k.size) / CELL; float2 c = q * s; int n = int(round(10.6 * s)), r = n - 1 - int(floor(c.y)), x = int(floor(abs(c.x))), w = int(floor(.27 * r)) + (r % 3 == 2 ? 1 : 0);
  if (festive && (r == -1 || r == 0) && x == 0) return float4(1., .84, .46, 1);
  if (r < 0) return 0; if (r >= n - 1) return x == 0 ? float4(.36, .31, .34, 1) : float4(0); if (x > w) return 0;
  bool snow = k.cap > .15 && (r == 0 || (r % 3 == 2 && x == w) || (k.cap > .5 && r % 3 == 0 && c.x < 0)); float h = h1(floor(c) + floor(k.seed * 50));
  if (festive && !snow && h > .74) return float4(h > .92 ? float3(.93, .45, .38) : p.glow, 1);
  return float4(snow ? (c.x > 0 ? p.dusk : p.snow) : p.tree * (c.x > 0 ? .80 : 1.), 1);
}
/// A fir: branches in steps, each with its own snow. A decorated one carries small lights and a star.
static float4 fir(float2 q, constant Home &k, Paints p, float px, float v, bool festive) {
  if (v == PIXELS) return firCells(q, k, p, festive);
  float4 c = 0; float t = k.cap, s = k.seed, n = festive ? 5 : 4 + step(.5, fract(s * 4.3)), top = 10.6; put(c, float3(.30, .24, .22) * (v == PAINT ? 1. : 1.15), edge(box(q, float2(-.38, -2), float2(.38, 1.4)), px));
  q.x += .16 * sin(q.y * .8 + s * 20) * (v == PIXELS ? 0 : 1);
  for (int i = 0; i < int(n); i++) { float f = float(i) / n, z = 1. + f * (top - 1.9), w = mix(3.5, 1.0, pow(f, .92)) * (.94 + .12 * fract(s * (13.1 + i * 3.7))), h = (top - z) * mix(.46, .98, f);
    float x = abs(q.x), sag = z - .34 * smoothstep(0., w, x) + .20 * abs(sin(q.x * 3.6 + i * 2.1 + s * 8)), d = min((h * (1 - x / w) - (q.y - z)) * w / length(float2(w, h)), q.y - sag);
    float3 g = p.tree * (.86 + .26 * f + .10 * saturate(-q.x)); put(c, g * .66, edge(min(d, sag + .42 - q.y), px)); put(c, g, edge(min(d, q.y - sag - .28), px));
    if (t > .02) { float hang = .35 + .30 * sin(q.x * 4.1 + i * 1.9 + s * 11), m = min(d + .13, min((.55 + 1.0 * t) * (.55 + .55 * hang) - d, q.y - sag - .30 - .45 * (1 - t))) ; put(c, mix(p.dusk, p.snow, saturate(.55 - q.x * .5 + .3)), edge(min(m, .2 + x * 2.2 - .3 * (1 - t)), px) * smoothstep(.02, .2, t)); } }
  if (festive) {
    for (int i = 0; i < 9; i++) { float z = 1.5 + i * .92, w = 2.9 * (1 - z / 11.4), a = float(i) * 2.4 + s * 6; float2 d = q - float2(sin(a) * w, z); float3 g = i % 3 == 0 ? float3(.93, .42, .34) : i % 3 == 1 ? p.glow : float3(1., .93, .78); float on = .72 + .28 * sin(k.lit * 40 + a * 3); put(c, g, exp(-dot(d, d) * 3.2) * .5 * on * c.a); put(c, g, edge(.30 - length(d), px) * on); }
    float2 d = q - float2(0, 10.9); float a = atan2(d.x, d.y), r = length(d); put(c, p.glow, exp(-r * r * .9) * .45); put(c, float3(1., .87, .55), edge(.95 * (.52 + .48 * pow(abs(cos(a * 2.5)), 1.6)) - r, px)); }
  return c;
}
static float4 lamp(float2 q, constant Home &k, Paints p, float px, float v) {
  float4 c = 0; float2 o = float2(0, 11.3); float r = length(q - o); if (v < DOTS) put(c, p.glow, exp(-r * r / 11) * .42 * k.lit);
  put(c, p.trim * .8, max(edge(box(q, float2(-.20, -2), float2(.20, 10.2)), px), edge(box(q, float2(-.55, 9.9), float2(.55, 10.3)), px)));
  float glass = four(q, float2(-.62, 10.3), float2(.62, 10.3), float2(.95, 12.3), float2(-.95, 12.3)); put(c, mix(p.trim, p.glow + float3(0, .1, .25), k.lit), edge(glass, px)); put(c, p.trim * .8, edge(four(q, float2(-1.2, 12.3), float2(1.2, 12.3), float2(.25, 13.2), float2(-.25, 13.2)), px));
  if (k.cap > .02) put(c, p.snow, edge(cushion(q, float2(-1.05, 12.5), float2(1.05, 12.5), .75 * k.cap + .1, k.seed) , px)); return c;
}
/// A narrow town house: gable to the street, a shop or a door below, two windows on every floor. No two of the same height, width, gable and colour.
static float4 townhouse(float2 q, constant Home &k, Paints p, float px, float v) {
  float4 c = 0; float t = k.cap, s = k.seed, W = 2.25 + .45 * fract(s * 33.1), H = 6.6 + 2.15 * floor(fract(s * 59.3) * 2.99), form = fract(s * 77.7), r = fract(s * 41.3);
  if (v == PAINT) { p.wall = r < .2 ? float3(.52, .245, .20) : r < .4 ? float3(.70, .565, .385) : r < .6 ? float3(.385, .455, .50) : r < .8 ? float3(.755, .70, .61) : float3(.435, .50, .425); p.trim = r < .2 || (r >= .4 && r < .6) || r >= .8 ? float3(.86, .83, .78) : float3(.30, .22, .19); p.roof = float3(.235, .235, .27); }
  else if (v != PIXELS) p.wall *= .88 + .24 * r;
  float x = abs(q.x), top = form < .36 ? 2.9 : form < .7 ? 3.2 : 2.3;
  put(c, p.wall, edge(box(q, float2(-W, -2), float2(W, H)), px));
  if (form < .36) { float g = min(lft(q, float2(W, H), float2(0, H + top)), lft(q, float2(0, H + top), float2(-W, H))); put(c, p.wall, edge(min(g, q.y - H + .1), px)); put(c, p.trim, edge(min(min(g, .30 - g), q.y - H + .05), px)); }          // a plain gable
  else if (form < .7) for (int i = 0; i < 4; i++) { float w = W * (1 - i * .25), z = H + i * .8; put(c, p.wall, edge(box(q, float2(-w, z - .1), float2(w, z + .8)), px)); }                                    // one in steps
  else { put(c, p.side * 1.02, edge(box(q, float2(W * .30, H), float2(W * .30 + .9, H + top + 1.5)), px)); put(c, p.roof, edge(four(q, float2(-W - .15, H), float2(W + .15, H), float2(W - .75, H + top), float2(-W + .75, H + top)), px)); put(c, p.wall, edge(box(q, float2(-.8, H), float2(.8, H + 1.5)), px)); }     // a steep roof with a dormer and a chimney
  put(c, p.trim, edge(box(q, float2(-W - .12, H - .22), float2(W + .12, H + .12)), px)); put(c, p.trim, edge(box(q, float2(-W, 3.05), float2(W, 3.25)), px) * .7);
  for (float z = 4.55; z < H - .9; z += 2.15) for (int i = -1; i < 2; i += 2) pane(c, p, q, float2(i * W * .47, z), float2(.52, .74), px, k.lit * step(.42, fract(s * 91.7 + z * 3.31 + i * 1.7)), 0, v);
  pane(c, p, q, float2(0, H + (form < .7 ? 1.05 : .75)), float2(.40, .52), px, k.lit * step(.5, fract(s * 17.9)), 1, v);
  float d = fract(s * 23.9) < .5 ? -1 : 1; put(c, p.trim, edge(box(q, float2(d * W * .5 - .72, -2), float2(d * W * .5 + .72, 2.5)), px)); put(c, mix(p.trim, p.side, .6), edge(box(q, float2(d * W * .5 - .46, -2), float2(d * W * .5 + .46, 2.2)), px)); pane(c, p, q, float2(-d * W * .44, 1.75), float2(.82, .82), px, k.lit, 0, v);
  if (t > .02) { float u = .75 * t + .12;
    if (form < .36) { float m = max(cushion(q, float2(0, H + top + .1), float2(-W, H + .1), u, s), cushion(q, float2(0, H + top + .1), float2(W, H + .1), u, s + .4)); put(c, p.snow, edge(m, px)); }
    else if (form < .7) for (int i = 3; i >= 0; i--) { float w = W * (1 - i * .25), a = i == 3 ? 0. : W * (1 - (i + 1) * .25), z = H + (i + 1) * .8; put(c, p.snow, edge(min(box(float2(x, q.y), float2(a - .02, z - .1), float2(w + .12, z + u * .8)), 1.), px)); }
    else { float low = H + .3 + (1 - smoothstep(0., .5, t)) * 1.6 + .2 * sin(q.x * 2.6 + s * 30); put(c, p.snow, edge(min(four(q, float2(-W - .25, H), float2(W + .25, H), float2(W - .70, H + top + .1), float2(-W + .70, H + top + .1)), q.y - low), px) * (1 - edge(box(q, float2(-.8, H), float2(.8, H + 1.5)), px))); put(c, p.snow, edge(cushion(q, float2(-W + .7, H + top), float2(W - .7, H + top), u, s), px)); put(c, p.snow, edge(cushion(q, float2(-1., H + 1.5), float2(1., H + 1.5), u * .8, s), px)); }
    put(c, p.snow, edge(cushion(q, float2(-W - .1, H + .1), float2(W + .1, H + .1), .32 * t + .05, s + .2), px) * step(form, .7) * step(W * .74, x)); put(c, p.dusk, edge(cushion(q, float2(-W * .44 * d - 1., 2.72), float2(-W * .44 * d + 1., 2.72), .3 * t + .06, s), px)); }
  return c;
}
/// The town hall: a long roof and a tower in the middle with a clock that is lit at night.
static float4 hall(float2 q, constant Home &k, Paints p, float px, float v) {
  float4 c = 0; float t = k.cap, s = k.seed; if (v == PAINT) { p.wall = float3(.60, .50, .405); p.side = float3(.50, .405, .33); p.trim = float3(.87, .84, .78); p.roof = float3(.25, .335, .325); }
  put(c, p.side, edge(box(q, float2(-5.6, -2), float2(5.6, 5.7)), px)); float roof = four(q, float2(-6., 5.7), float2(6., 5.7), float2(4.6, 8.6), float2(-4.6, 8.6)); put(c, p.roof, edge(roof, px)); put(c, p.trim, edge(box(q, float2(-5.9, 5.45), float2(5.9, 5.8)), px));
  for (int i = 0; i < 4; i++) { float x = (i < 2 ? -1 : 1) * (i % 2 ? 4.5 : 2.85); pane(c, p, q, float2(x, 1.75), float2(.50, 1.05), px, k.lit, 1, v); pane(c, p, q, float2(x, 4.25), float2(.45, .62), px, k.lit * step(.35, fract(s * 31 + i * .37)), 0, v); }
  if (t > .02) { float low = 5.95 + (1 - smoothstep(0., .55, t)) * 2. + .2 * sin(q.x * 2.3 + s * 5); put(c, p.snow, edge(min(four(q, float2(-6.15, 5.7), float2(6.15, 5.7), float2(4.65, 8.7), float2(-4.65, 8.7)), q.y - low), px)); put(c, p.snow, edge(cushion(q, float2(-4.6, 8.6), float2(4.6, 8.6), .7 * t + .1, s), px)); }
  put(c, p.wall, edge(box(q, float2(-1.75, -2), float2(1.75, 13)), px)); put(c, p.wall * .84, edge(min(box(q, float2(-1.75, -2), float2(1.75, 13)), q.x - .9), px) * .7); put(c, p.trim, edge(box(q, float2(-2.05, 12.7), float2(2.05, 13.2)), px));
  put(c, p.trim, edge(1.22 - length(q - float2(0, 10.9)), px)); put(c, mix(p.snow, p.glow, .5 * k.lit), edge(.95 - length(q - float2(0, 10.9)), px)); put(c, p.side * .5, max(edge(stroke(q, float2(0, 10.9), float2(0, 11.6), .10), px), edge(stroke(q, float2(0, 10.9), float2(.48, 10.7), .10), px)));
  put(c, p.trim, edge(box(q, float2(-.98, -2), float2(.98, 3.0)), px)); put(c, mix(p.trim, p.side, .6), edge(box(q, float2(-.66, -2), float2(.66, 2.65)), px)); pane(c, p, q, float2(0, 7.4), float2(.55, .95), px, k.lit, 1, v);
  put(c, p.wall, edge(box(q, float2(-1.1, 13), float2(1.1, 15.3)), px)); pane(c, p, q, float2(0, 14.2), float2(.5, .8), px, k.lit, 1, v); float cap = min(min(lft(q, float2(1.5, 15.3), float2(0, 18.6)), lft(q, float2(0, 18.6), float2(-1.5, 15.3))), q.y - 15.3); put(c, p.roof, edge(cap, px)); put(c, mix(p.trim, p.glow, .55), edge(stroke(q, float2(0, 18.5), float2(0, 20.2), .12), px));
  if (t > .02) { put(c, p.snow, edge(max(cushion(q, float2(0, 18.5), float2(-1.5, 15.4), .5 * t + .08, s), cushion(q, float2(0, 18.5), float2(1.5, 15.4), .34 * t + .06, s)), px)); put(c, p.snow, edge(cushion(q, float2(-2.1, 13.2), float2(-1.0, 13.2), .5 * t + .08, s), px)); put(c, p.snow, edge(cushion(q, float2(1.0, 13.2), float2(2.1, 13.2), .5 * t + .08, s), px)); }
  return c;
}
/// He is there when enough snow has fallen, and goes with it.
static float4 snowman(float2 q, constant Home &k, Paints p, float px, float v) {
  float4 c = 0; float g = smoothstep(.10, .55, k.cap); if (g < .02) return 0; q /= float2(.55 + .45 * g, g); float3 wool = v == PAINT ? float3(.56, .20, .18) : p.trim, coal = v == PAINT ? float3(.20, .19, .21) : p.trim * .8;
  float a = 1.95 - length((q - float2(0, 1.45)) * float2(.96, 1.05)), b = 1.42 - length(q - float2(.05, 3.95)), h = 1.02 - length(q - float2(0, 5.95)), m = max(a, max(b, h));
  put(c, coal, max(edge(stroke(q, float2(1.2, 4.2), float2(2.9, 5.3), .13), px), edge(stroke(q, float2(-1.1, 4.2), float2(-2.8, 4.9), .13), px)));
  put(c, p.snow, edge(m, px)); float dark = max(max(min(a, .9 - dot(q - float2(0, 1.45), float2(-.75, .66))), min(b, .5 - dot(q - float2(.05, 3.95), float2(-.75, .66)) - .2)), min(h, .25 - dot(q - float2(0, 5.95), float2(-.75, .66)))); put(c, p.dusk, edge(min(m, dark - .55), px) * .9);
  put(c, wool, max(edge(min(min(1.12 - abs(q.x), .30 - abs(q.y - 5.02 + .10 * q.x)), 1.), px), edge(box(q, float2(.35, 3.4), float2(.88, 5.0)), px)));
  put(c, coal, max(edge(.15 - length(q - float2(-.34, 6.15)), px), edge(.15 - length(q - float2(.34, 6.15)), px))); put(c, float3(.88, .50, .24), edge(four(q, float2(0, 5.68), float2(1.05, 5.72), float2(1.05, 5.78), float2(0, 5.98)), px));
  put(c, coal, max(edge(box(q, float2(-1.05, 6.72), float2(1.05, 6.95)), px), edge(box(q, float2(-.68, 6.9), float2(.68, 8.1)), px))); put(c, wool, edge(box(q, float2(-.68, 6.95), float2(.68, 7.22)), px)); if (k.cap > .3) put(c, p.snow, edge(cushion(q, float2(-.6, 8.1), float2(.6, 8.1), .35 * k.cap, k.seed), px));
  return c;
}
static float4 home(float2 q, constant Home &k, float px, float v) {
  Paints p = paints(v, k.seed); if (k.kind != LAMP) { float3 haze = v == PAINT ? float3(.60, .69, .78) : float3(.72, .815, .895); p.tree = mix(p.tree, haze, k.far); p.dusk = mix(p.dusk, haze, k.far * .4); p.snow = mix(p.snow, haze, k.far * .45); }
  return k.kind == COTTAGE ? cottage(q, k, p, px, v) : k.kind == CHURCH ? church(q, k, p, px, v) : k.kind == LAMP ? lamp(q, k, p, px, v) : k.kind == TOWN ? townhouse(q, k, p, px, v) : k.kind == HALL ? hall(q, k, p, px, v) : k.kind == SNOWMAN ? snowman(q, k, p, px, v) : fir(q, k, p, px, v, k.kind == TREE);
}
fragment float4 homeF(HO i [[stage_in]], constant Home *b [[buffer(0)]], constant U &u [[buffer(1)]]) {
  constant Home &k = b[i.id]; float v = u.pad2.y, s = abs(k.size), x = k.p.x + i.q.x; if (x < k.clip.x || x > k.clip.y || i.q.y < 0) discard_fragment();
  float2 q = i.q; float sink = (1 - k.up) * s * (k.kind == CHURCH || k.kind == HALL ? 22 : k.kind == TOWN ? 17 : 12), px = 1 / (u.scale * s); float mirror = k.size < 0 ? -1 : 1; float4 c;
  if (v == PIXELS) { q = (floor(q / CELL) + .5) * CELL; c = home(float2(q.x * mirror, q.y + sink) / s, k, .02, v); if (c.a < .5) discard_fragment(); c.a = 1; }
  else if (v == DOTS) { const float g = 1.35; float2 n = floor(q / g); float a = 0; float3 col = 0;
    for (int m = 0; m < 9; m++) { float2 r = n + float2(m % 3 - 1, m / 3 - 1), o = (r + .5 + (float2(h1(r + 3), h1(r + 17)) - .5) * .5) * g; float4 e = home(float2(o.x * mirror, o.y + sink) / s, k, .02, v); float z = cover(g * .56 - length(q - o), u) * e.a; if (z > a) { a = z; col = e.rgb; } } c = float4(col, a); }
  else c = home(float2(q.x * mirror, q.y + sink) / s, k, px, v);
  if (c.a < .004) discard_fragment();
  if (v == PAINT) c.rgb *= .965 + .07 * vn(i.q * 1.7 + k.seed * 90);
  if (v == PANE) { float glow = smoothstep(.25, .5, c.r - c.b); c.rgb = mix(mix(c.rgb, float3(.90, .94, .985), .52), c.rgb, glow); c.a *= mix(.93, 1., glow); }
  c.rgb = mix(c.rgb, shade(c.rgb, u), .8); return float4(c.rgb * c.a, c.a) * k.alpha;
}
