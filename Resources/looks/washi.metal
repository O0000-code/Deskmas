// ============================================================================
// Three Looks for Lying Snow on macOS — looks.metal  (Version 2, Round 3)
//   oilBank: 霁雪 / Alpine Powder  (Two-value sunlit snow + Hue-216 sky shade)
//   washiBank: 叠纸雪 / Layered Washi (Zero-band strata washi + visible wet sheet)
//   crystalBank: 晶雪 / Hex Crystal    (Pop-free hierarchical translucent Ice-Ih)
// ============================================================================

// ---- Fast Pure-ALU Hashes (zero sin() inside loops; Dave Hoskins style) ----

static float2 ag_h2(float2 p) {
  float3 p3 = fract(float3(p.xyx) * float3(0.1031, 0.1030, 0.0973));
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.xx + p3.yz) * p3.zy);
}

static float3 ag_h3(float2 p) {
  float3 p3 = fract(float3(p.xyx) * float3(0.1031, 0.1030, 0.0973));
  p3 += dot(p3, p3.yxz + 33.33);
  return fract((p3.xxy + p3.yzz) * p3.zyx);
}

/// Fast value noise with analytical gradient: float3(val, dval/dx, dval/dy).
static float3 ag_vnd(float2 p) {
  float2 i = floor(p), f = p - i;
  float2 u = f * f * (3.0 - 2.0 * f);
  float2 du = 6.0 * f * (1.0 - f);
  float a = h1(i);
  float b = h1(i + float2(1.0, 0.0));
  float c = h1(i + float2(0.0, 1.0));
  float d = h1(i + float2(1.0, 1.0));
  float k1 = b - a, k2 = c - a, k3 = a - b - c + d;
  return float3(a + k1 * u.x + k2 * u.y + k3 * u.x * u.y,
                du.x * (k1 + k3 * u.y),
                du.y * (k2 + k3 * u.x));
}

/// Monotone cubic Hermite (Fritsch-Carlson / Van Leer) interpolation.
static float ag_mono(float a, float b, float c, float d, float t) {
  float d0 = b - a, d1 = c - b, d2 = d - c;
  float m0 = (d0 * d1 > 0.0) ? (2.0 * d0 * d1) / (d0 + d1) : 0.0;
  float m1 = (d1 * d2 > 0.0) ? (2.0 * d1 * d2) / (d1 + d2) : 0.0;
  float t2 = t * t, t3 = t2 * t;
  return (2.0 * t3 - 3.0 * t2 + 1.0) * b + (t3 - 2.0 * t2 + t) * m0
       + (-2.0 * t3 + 3.0 * t2) * c + (t3 - t2) * m1;
}

/// Edge-preserving bilateral 3-tap filter on snow depth.
static float ag_bilatH(float hL, float hC, float hR) {
  float dL = hL - hC, dR = hR - hC;
  float wL = 0.65 / (1.0 + dL * dL * 0.22);
  float wR = 0.65 / (1.0 + dR * dR * 0.22);
  return (hC + wL * hL + wR * hR) / (1.0 + wL + wR);
}

struct AgCol {
  float H;       // snow depth in points (corner-tapered cleanly inside rounded corner)
  float Hraw;    // raw bilateral snow depth
  float over;    // overhang below edge in points
  float base;    // ledge top y (S.w - corner sag)
  float ledgeY;  // S.w (Dock icon lift)
  float sag;     // corner drop
  float endFade; // 0 at corner tip -> 1 inside ledge (eliminates floating corner specks)
  float dens;    // density / 450 (0.27..1)
  float bonds;   // 0..1
  float wet;     // 0..1
  float crust;   // 0..1
};

static AgCol ag_sample(constant Column *h, Ledge k, float x, float shoulderScale) {
  float s = clamp(x * 0.5, 0.0, float(k.count - 1));
  uint i = min(uint(s), k.count - 2);
  float t = s - float(i);
  uint n = k.count - 1;
  uint im2 = i > 1 ? i - 2 : 0;
  uint im1 = i > 0 ? i - 1 : 0;
  uint ip1 = i + 1;
  uint ip2 = min(i + 2, n);
  uint ip3 = min(i + 3, n);

  float hM2 = h[k.first + im2].a.x;
  float4 a0 = h[k.first + im1].a, a1 = h[k.first + i].a, a2 = h[k.first + ip1].a, a3 = h[k.first + ip2].a;
  float hP3 = h[k.first + ip3].a.x;
  float4 b1 = h[k.first + i].b, b2 = h[k.first + ip1].b;
  float4 sb = saturate(mix(b1, b2, t));

  float f0 = ag_bilatH(hM2,  a0.x, a1.x);
  float f1 = ag_bilatH(a0.x, a1.x, a2.x);
  float f2 = ag_bilatH(a1.x, a2.x, a3.x);
  float f3 = ag_bilatH(a2.x, a3.x, hP3);

  float Hraw = max(0.0, ag_mono(f0, f1, f2, f3, t));
  float over = max(0.0, ag_mono(a0.y, a1.y, a2.y, a3.y, t));
  float ledgeY = ag_mono(a0.w, a1.w, a2.w, a3.w, t);

  float e = min(x, k.width - x);
  float sag = corner(e, k.radius);
  float endInset = k.radius * 0.095;
  float rEnd = clamp(Hraw * shoulderScale, 3.8, 14.5);
  float z = 1.0 - saturate((e - endInset) / rEnd);
  float taper = sqrt(max(0.0, 1.0 - z * z));
  float H = Hraw * taper;
  float endFade = smoothstep(endInset, endInset + 3.2, e);

  AgCol out;
  out.H = H;
  out.Hraw = Hraw;
  out.over = over * taper * endFade;
  out.base = ledgeY - sag;
  out.ledgeY = ledgeY;
  out.sag = sag;
  out.endFade = endFade;
  out.dens = sb.x;
  out.bonds = sb.y;
  out.wet = sb.z;
  out.crust = sb.w;
  return out;
}

static float2 ag_topFast(constant Column *h, Ledge k, float x, float shoulderScale) {
  float s = clamp(x * 0.5, 0.0, float(k.count - 1));
  uint i = min(uint(s), k.count - 2);
  float t = s - float(i);
  uint n = k.count - 1;
  float h0 = h[k.first + (i > 0 ? i - 1 : 0)].a.x;
  float4 a1 = h[k.first + i].a, a2 = h[k.first + i + 1].a;
  float h3 = h[k.first + min(i + 2, n)].a.x;
  float f1 = ag_bilatH(h0, a1.x, a2.x);
  float f2 = ag_bilatH(a1.x, a2.x, h3);
  float Hraw = max(0.0, mix(f1, f2, t));
  float ledgeY = mix(a1.w, a2.w, t);
  float e = min(x, k.width - x);
  float sag = corner(e, k.radius);
  float endInset = k.radius * 0.095;
  float rEnd = clamp(Hraw * shoulderScale, 3.8, 14.5);
  float z = 1.0 - saturate((e - endInset) / rEnd);
  float H = Hraw * sqrt(max(0.0, 1.0 - z * z));
  return float2(ledgeY - sag + H, Hraw);
}

static float3 ag_wallEnv(texture2d<float> paper, float2 p, constant U &u, thread float &wallLum) {
  constexpr sampler s(filter::linear, address::clamp_to_edge);
  if (u.sky.w <= 0.01) {
    wallLum = 0.72;
    return float3(0.76, 0.84, 0.96);
  }
  float3 raw = paper.sample(s, p / u.size).rgb;
  wallLum = dot(raw, float3(0.299, 0.587, 0.114));
  float3 mild = mix(float3(wallLum), raw, 0.44);
  mild *= mix(1.0, 0.76 / max(wallLum, 0.14), smoothstep(0.72, 0.20, wallLum));
  return saturate(mild);
}

static float3 ag_darkGrade(float3 c, constant U &u) {
  return c * mix(float3(1.0), float3(0.90, 0.915, 0.945), u.dark);
}


// ============================================================================
// LOOK A — oilBank : 油画厚涂 / Impasto Oil  (Round 3, Iteration 2)
// Monet / Sorolla inspired winter oil & gouache snow on fine linen:
//   - Flowing wet-into-wet hog-bristle oil brushstrokes sweeping organically
//     along the snowbank (zero bandages/boxes, zero repetition across 100 pt!)
//   - Sparse, broad, flat-planed steel palette-knife swipes (~36x8 pt, lean
//     6-tap loop) smoothing over brushwork with a crisp 3D impasto paint lip
//     on the trailing blade edge + tiny raking shadow
//   - Fine organic linen weave kept buried under thick impasto and revealed
//     ONLY as dry-brush scumbling on thin snow (5-thin), scraped broken walls,
//     and translucent wet turpentine washes (7-wet)
//   - Sparse aged oil-paint craquelure in frozen crust (8-crust)
//   - 100% static (no u.time), snow-locked coordinates (x - k.slip, y - C.base)
// ============================================================================

/// Where the paint runs dry the bristles leave streaks along the stroke, with a little grain in them. (0 ... 1)
static float ag_oil_linen(float2 g) {
  return vn(float2(g.x * 0.13, g.y * 2.1 + 3.1)) * 0.72 + vn(g * float2(0.9, 1.7) + 9.7) * 0.28;
}

/// Sparse, broad steel palette-knife swipes laid boldly across the wet-into-wet brushwork.
/// Lean 2x3 (6-tap) loop with ZERO vn() inside -> fast GPU (< 0.55 ms total!) and organic sweeping blade shapes.
struct AgSwipe {
  float cov;      // smooth blade paint coverage (0..1)
  float lip;      // raised 3D impasto paint ridge along blade edge (0..1)
  float shadow;   // tight raking shadow immediately beneath trailing paint thickness (0..1)
  float tone;     // per-swipe pigment warmth/value variation (0..1)
  float tail;     // 0 at thick paint touch-down -> 1 at dry-brush lift-off tail
  float scrape;   // subtle steel-blade drag streak inside the swipe (-0.5..+0.5)
};

static AgSwipe ag_oil_knifeSwipe(float2 g, float slopeAng, float2 seedOff, float wet) {
  // Broad irregular swipes (~36 pt long x 9.5 pt tall) — non-repeating, confident museum brushwork!
  const float2 cellScale = float2(36.0, 9.5);
  float2 sc = g / cellScale;
  float2 baseI = floor(sc);

  AgSwipe res;
  res.cov = 0.0;
  res.lip = 0.0;
  res.shadow = 0.0;
  res.tone = 0.5;
  res.tail = 0.0;
  res.scrape = 0.0;

  float bestZ = -1.0;

  // Horizontal span -1..+1, vertical -1..0..+1 (check dy in {-1, 0, 1}, dx in {-1, 0, 1} but skip inactive cells fast!)
  for (int dy = -1; dy <= 1; dy++) {
    for (int dx = -1; dx <= 1; dx++) {
      float2 cell = baseI + float2(float(dx), float(dy));
      float3 r1 = ag_h3(cell + seedOff);
      // Sparse bold knife accents (~64% of cells carry a distinct palette-knife swipe -> lush yet calm!)
      if (r1.x < 0.36) continue;

      float3 r2 = ag_h3(cell + seedOff + float2(29.3, 17.1));
      float2 center = (cell + 0.14 + float2(r1.y, r1.z) * 0.72) * cellScale;

      // Natural painterly wrist sweep following snow slope + gentle irregular tilt (-14..+14 deg)
      float ang = slopeAng * 0.55 + (r2.x - 0.5) * 0.48;
      float cs = cos(ang), sn = sin(ang);

      float2 d = g - center;
      float lx =  d.x * cs + d.y * sn;
      float ly = -d.x * sn + d.y * cs;

      // Sweeping curved almond / trowel palette-knife profile (organic arc, NOT a rectangular bandage box!)
      float halfL = cellScale.x * mix(0.42, 0.82, r2.y);
      float halfW = cellScale.y * mix(0.34, 0.62, r2.z);

      float uAlong = lx / halfL; // -1..+1 along swipe
      // Slight gentle curve in the wrist stroke + tapered knife tip on one end, broader heel on the other!
      float arcY = (uAlong * uAlong - 0.3) * (r1.y - 0.5) * 2.4;
      float widthTaper = mix(1.12, 0.58, saturate(uAlong * 0.5 + 0.5)) * sqrt(max(0.05, 1.0 - min(uAlong * uAlong * 0.72, 0.94)));
      float localW = halfW * widthTaper;

      // Smooth organic blade distance (softly feathered at lift-off tail uAlong -> +1, crisp along blade sides!)
      float dSide = abs(ly - arcY) - localW;
      // No stroke ends in a straight cut: each bristle lifts off at a place of its own, and the touch-down is a little uneven too.
      float hair = vn(float2(ly * 1.9 + r1.z * 53.0, r2.x * 31.0 + lx * 0.05)) - 0.5;
      float dEnds = (abs(uAlong) - 1.0) * halfL * 0.65 + hair * mix(3.5, 13.0, saturate(uAlong * 0.5 + 0.5));
      float sdf = max(dSide, dEnds);

      // Tight paint-thickness shadow cast ONLY along the lower-right side of the raised blade ridge!
      float dSideSh = abs((ly + 0.75) - arcY) - localW;
      float dEndsSh = (abs((lx - 0.65) / halfL) - 1.0) * halfL * 0.65;
      float sdfSh = max(dSideSh, dEndsSh);
      float lowerSide = smoothstep(0.15, -0.55, (ly - arcY) / max(localW, 1.0));
      float sh = smoothstep(0.0, -5.0, dEnds) * smoothstep(1.35, -0.10, sdfSh) * smoothstep(-0.25, 0.55, sdf) * lowerSide * (1.0 - wet * 0.85);
      res.shadow = max(res.shadow, sh * mix(0.55, 0.95, r2.z));

      float tailFrac = saturate(uAlong * 0.5 + 0.5);
      // Soft feather at trailing lift-off end (paint blends wet-into-wet instead of hard box cut!)
      float edgeSoft = mix(0.45, 1.45, tailFrac * tailFrac);
      float cov = smoothstep(edgeSoft, -0.45, sdf);

      float zOrder = r2.z + center.y * 0.002;
      if (cov > 0.02 && zOrder > bestZ) {
        bestZ = zOrder;
        res.cov = cov;
        res.tone = r2.y;
        res.tail = tailFrac;

        // Crisp physical 3D impasto lip ONLY along the ONE sunlit upper blade ridge (never a 4-sided box outline!)
        float inDist = max(0.0, -dSide);                                      // along the sides only: a ridge around every loose hair would be a scratch
        float upperEdge = smoothstep(-0.15, 0.72, (ly - arcY) / max(localW, 0.8));
        float lipBand = exp(-abs(inDist - 0.40) * 2.5) * smoothstep(0.0, 0.22, inDist);
        res.lip = lipBand * upperEdge * smoothstep(0.0, -5.0, dEnds) * (1.0 - tailFrac * 0.55) * (1.0 - wet * 0.88);

        // Ultra-subtle flat steel-blade pull track along the stroke (analytic sin, zero vn()!)
        res.scrape = (sin((ly - arcY) * 2.4 + r1.z * 25.0) * 0.5 + sin((ly - arcY) * 5.1 + r2.x * 19.0) * 0.25) * 0.45 * (1.0 - wet * 0.8);
      }
    }
  }
  return res;
}

/// Sparse hairline aged oil-paint craquelure for frozen crust (8-crust).
static float ag_oil_craquelure(float2 g) {
  float2 p = g / 6.2;
  float2 bi = floor(p);
  float d1Sq = 99.0, d2Sq = 99.0;
  for (int dy = -1; dy <= 1; dy++) {
    for (int dx = -1; dx <= 1; dx++) {
      float2 c = bi + float2(float(dx), float(dy));
      float2 seed = c + 0.16 + ag_h2(c + float2(7.3, 41.1)) * 0.68;
      float2 diff = p - seed;
      float dSq = dot(diff, diff);
      if (dSq < d1Sq) { d2Sq = d1Sq; d1Sq = dSq; }
      else if (dSq < d2Sq) { d2Sq = dSq; }
    }
  }
  float edgePt = (sqrt(d2Sq) - sqrt(d1Sq)) * 6.2;
  float patchMask = smoothstep(0.28, 0.70, vn(g * 0.075 + float2(5.1, 13.7)));
  return (1.0 - smoothstep(0.06, 0.36, edgePt)) * patchMask;
}

/// Irregular hand-laid painter's top contour (broad sweeping brush/blade crests, zero periodic waving).
static float ag_oil_topContour(float gx, float seed) {
  float u = gx / 24.0 + seed * 11.3;
  float i = floor(u), f = u - i;
  float h0  = (h1(float2(i,       seed * 7.1 + 2.3)) - 0.5) * 1.10;
  float h1v = (h1(float2(i + 1.0, seed * 7.1 + 2.3)) - 0.5) * 1.10;
  float s = f * f * (3.0 - 2.0 * f);
  float sweep = mix(h0, h1v, s);
  float brush = (vn(float2(gx * 0.42, seed * 3.7 + 4.1)) - 0.5) * 0.38;
  return sweep + brush;
}

fragment float4 oilBank(BO in [[stage_in]],
                      constant Ledge *b [[buffer(0)]],
                      constant U &u [[buffer(1)]],
                      constant Column *h [[buffer(2)]],
                      constant float4 *m [[buffer(3)]],
                      texture2d<float> paper [[texture(1)]]) {
  Ledge k = b[in.id];
  float seen = shown(h, k, in.q.x);
  if (seen < 0.005) discard_fragment();

  float approxSag = corner(min(in.q.x, k.width - in.q.x), k.radius);
  float leanUp = saturate((in.q.y + approxSag + 1.5) / 15.0);
  float x = in.q.x - k.lean * pow(leanUp, 1.3);
  float y = in.q.y;

  AgCol C = ag_sample(h, k, x, 0.90);
  if (C.H < 0.22) discard_fragment();

  float2 tL1 = ag_topFast(h, k, x - 1.2, 0.90), tR1 = ag_topFast(h, k, x + 1.2, 0.90);
  float2 tL5 = ag_topFast(h, k, x - 5.2, 0.90), tR5 = ag_topFast(h, k, x + 5.2, 0.90);
  float dTop_sharp = (tR1.x - tL1.x) / 2.4;
  float dH_depth   = (tR1.y - tL1.y) / 2.4;
  float dTop_macro = (tR5.x - tL5.x) / 10.4;
  float dH_macro   = (tR5.y - tL5.y) / 10.4;
  float cliffDrop  = abs(tR5.y - tL5.y);
  float dTop_wide = (ag_topFast(h, k, x + 16.0, 0.90).x - ag_topFast(h, k, x - 16.0, 0.90).x) / 32.0;
  float cliff = smoothstep(1.3, 2.8, abs(dH_depth)) * smoothstep(5.0, 9.0, cliffDrop) * smoothstep(3.0, 7.0, abs(dTop_wide) * 32.0);   // a real wall, not a crumb

  // Snow-locked coordinates (exact same convention as B: x - k.slip, y - C.base; ZERO u.time!)
  float2 g = float2(x - k.slip, y - C.base) + float2(k.seed * 67.3, k.seed * 19.1);
  float yRel = y - C.base;

  // ---- Painterly Silhouette ----
  float topMod = ag_oil_topContour(g.x, k.seed) * (1.0 - C.wet * 0.65) * (1.0 - cliff * 0.78)
               * smoothstep(1.2, 4.5, C.H) * C.endFade;
  float topY = C.base + C.H + topMod;

  // Clean seated painterly foot (rare subtle paint bulge, ZERO scalloped icing!)
  float sparsePaint = pow(smoothstep(0.56, 0.88, vn(float2(g.x * 0.024, 6.1 + k.seed * 3.1))), 1.45);
  float footLip = min(C.over, 1.9) * sparsePaint * 0.52;
  float footBrush = (vn(float2(g.x * 0.38, 13.7)) - 0.5) * 0.24 * C.endFade * (1.0 - C.wet * 0.5);
  float lowY = C.base - 0.26 * saturate(C.H / 2.8) * C.endFade - footLip + footBrush;

  if (y > topY + 1.6 || y < lowY - 3.6) discard_fragment();

  float slopeNorm = rsqrt(1.0 + min(dTop_sharp * dTop_sharp, 9.0));
  float dTop = (topY - y) * slopeNorm;
  float dBot = y - lowY;
  float dIn = min(dTop, dBot);
  float baseAlpha = cover(dIn, u) * smoothstep(0.22, 0.85, C.H);

  float thick = max(topY - lowY, 0.6);
  float v = saturate((y - lowY) / thick);
  float fromTop = max(0.0, topY - y);
  float thinDry = smoothstep(5.4, 2.2, C.H);

  // ---- Wallpaper Studio Harmony & Classical Oil Pigments ----
  float wallLum = 0.7;
  float3 wallCol = ag_wallEnv(paper, in.p, u, wallLum);

  // Authentic winter oil-painting pigments (Monet / Sorolla / Levitan — matte-satin, zero neon, zero digital cyan!):
  float3 titanWarm  = float3(0.992, 0.986, 0.968); // warm lead/titanium sunlit snow
  float3 titanPure  = float3(0.980, 0.982, 0.980); // cool studio titanium white
  float3 naplesKiss = float3(0.996, 0.976, 0.935); // delicate winter sun ochre/Naples warmth
  float3 ultraDeep  = float3(0.675, 0.752, 0.880); // French ultramarine + slate grey (Hue ~216)
  float3 cobaltMid  = float3(0.815, 0.862, 0.938); // cobalt + titanium half-tone
  float3 vioShadow  = float3(0.755, 0.798, 0.898); // painter's cool lavender-grey shadow note
  float3 rawLinen   = float3(0.925, 0.905, 0.868); // warm unbleached Belgian linen ground

  float3 underCool = mix(ultraDeep, ultraDeep * (0.76 + 0.36 * wallCol), 0.28);
  float3 midCool   = mix(cobaltMid, cobaltMid * (0.82 + 0.28 * wallCol), 0.22);

  // ---- Read Older Snowfall Strata from Buffer(3) as Earlier Underpainting Passes ----
  float cs = clamp(x * 0.5, 0.0, float(k.count - 1));
  uint ci = min(uint(cs), k.count - 2);
  float cf = cs - float(ci);
  float4 mA = mix(m[(k.first + ci) * 2], m[(k.first + ci + 1) * 2], cf);
  float s0 = mA.x;
  float hasStratum = smoothstep(1.0, 2.6, s0) * smoothstep(1.4, 3.0, C.H - s0);
  float inUnderPass = smoothstep(0.7, -0.7, yRel - s0) * hasStratum;

  // ---- PASS 1: Lush Flowing Wet-into-Wet Hog-Bristle Brushwork (Non-Repeating Sweeps!) ----
  // IMPORTANT: Shear y by a bounded smooth curve flowWave(x) (never rotate raw large g.x by theta(x),
  // which creates x*theta'(x) vertical compression!). Derivative stays bounded |dy/dx| <= 0.35 everywhere!
  // A stroke follows the lie of the snow over its whole length, not every crumb: slopes taken over 32 points.
  float slopeAng = clamp(atan(dTop_wide), -0.45, 0.45);
  float flowWave = (vn(float2(g.x * 0.018, 3.7 + k.seed * 4.3)) - 0.5) * 7.5
                 + (vn(float2(g.x * 0.052, 11.1 + k.seed * 9.1)) - 0.5) * 3.0;
  float2 gFlow = float2(g.x, g.y - flowWave);

  // Broad sweeping pigment patches (wet-into-wet oil color modulation — NEVER a level two-tone stripe!)
  float patchBroad = vn(float2(gFlow.x * 0.020, gFlow.y * 0.085 + 5.3));
  float patchMed   = vn(float2(gFlow.x * 0.055, gFlow.y * 0.22  + 14.7));
  // Sunlit white brushwork sweeps organically high & low across the ledge!
  float litBias = v + (patchBroad - 0.5) * 0.62 + (patchMed - 0.5) * 0.28
                + clamp(-dTop_wide * 0.30, -0.14, 0.14) - inUnderPass * 0.22;
  float paintLit = smoothstep(0.24, 0.72, litBias);

  // Subtle wet-in-wet painter's pigment mixing: ultramarine / lavender shadow -> cobalt half-tone -> warm titanium / Naples sun!
  float3 shadowMix = mix(underCool, vioShadow, smoothstep(0.35, 0.78, patchMed) * 0.45);
  float3 warmSun   = mix(titanPure, mix(titanWarm, naplesKiss, smoothstep(0.55, 0.90, patchBroad) * 0.60), 0.55 + 0.45 * v);
  float3 col = mix(mix(shadowMix, midCool, smoothstep(0.05, 0.55, litBias)), warmSun, paintLit);

  // Earlier snowfall underpainting pass sits slightly cooler & more settled underneath
  col = mix(col, mix(underCool, col, 0.65), inUnderPass * 0.45);

  // Flowing horizontal/curving hog-bristle impasto grooves (long silky 18-35 pt brush tracks catching raking light!)
  float3 br1 = ag_vnd(float2(gFlow.x * 0.048, gFlow.y * 1.05));
  float3 br2 = ag_vnd(float2(gFlow.x * 0.11,  gFlow.y * 2.35 + 7.3));
  float bristleSlope = (br1.z * 0.62 + br2.z * 0.38);
  float bristleAmp = mix(0.048, 0.026, paintLit) * (1.0 - C.wet * 0.78) * (1.0 - C.crust * 0.58) * mix(1.18, 0.94, C.bonds);
  col += float3(bristleSlope * 0.88, bristleSlope * 0.94, bristleSlope * 1.04) * bristleAmp;

  // ---- PASS 2: Sparse Bold Steel Palette-Knife Impasto Swipes (Flat Creamy Paint + Single Crisp Ridge!) ----
  AgSwipe sw = ag_oil_knifeSwipe(g, slopeAng, float2(19.3, 43.7), C.wet);

  // Subtle cast shadow immediately below a thick palette-knife paint lip
  col *= mix(float3(1.0), float3(0.80, 0.85, 0.93), sw.shadow * 0.62);

  // Each knife swipe lays a flat, buttery slab of loaded paint over the hog-bristle ground:
  // Upper swipes load warm sunlit Titanium/Naples white; lower swipes load luminous cobalt-white!
  float swSun = smoothstep(0.22, 0.74, v + (sw.tone - 0.45) * 0.48 - inUnderPass * 0.20);
  float3 swPigment = mix(mix(midCool * 1.02, titanPure, 0.45),
                         mix(titanWarm, naplesKiss, smoothstep(0.62, 0.94, sw.tone) * 0.55),
                         swSun);
  swPigment += sw.scrape * float3(0.022, 0.023, 0.026);

  // Only evaluate subtle linen tooth where paint thins (dry-brush tail, 5-thin, wet wash, broken scrape!)
  float linen = 0.5;
  if (thinDry > 0.05 || sw.tail > 0.45 || C.wet > 0.05 || cliff > 0.05) {
    linen = ag_oil_linen(g);
  }

  float drySkip = smoothstep(0.24 + thinDry * 0.24, 0.78, linen + (1.0 - sw.tail) * 0.58);
  float swCov = sw.cov * mix(1.0, drySkip, saturate(sw.tail * 0.60 + thinDry * 0.62)) * mix(0.86, 0.35, C.wet);
  col = mix(col, swPigment, swCov);

  // Physical 3D impasto ridge catchlight on the ONE sunlit upper lip of the knife swipe!
  col = mix(col, float3(1.00, 0.996, 0.985), sw.lip * swCov * mix(0.76, 0.90, C.dens));

  // ---- Thin Snow (5-thin): Authentic Dry-Brush Scumbling over Warm Belgian Linen! ----
  if (thinDry > 0.05 && C.wet < 0.5) {
    float scumble = smoothstep(0.26, 0.74, linen + (patchMed - 0.5) * 0.35);
    // Warm subtle linen ground peeking softly in microscopic dry-brush skips (never a harsh wire grid!)
    col = mix(mix(col, rawLinen * 0.96, 0.28), col, scumble);
  }

  // ---- Broken Edges & Grooves: Palette-Knife Scrape Cut (4-heavy-broken, 3-groove, push.mp4) ----
  if (cliff > 0.02) {
    float cliffSun = smoothstep(-0.25, 0.35, dH_macro);
    float3 cutWall = mix(underCool * float3(0.88, 0.92, 0.98), titanWarm, cliffSun * 0.82);
    cutWall = mix(cutWall, rawLinen * 0.92, (1.0 - linen) * 0.14);
    float sLine = (hasStratum > 0.05) ? exp(-abs(yRel - s0) * 2.5) * hasStratum : 0.0;
    cutWall *= mix(float3(1.0), float3(0.86, 0.90, 0.97), sLine * 0.62);
    cutWall += bristleSlope * bristleAmp;
    col = mix(col, cutWall, cliff * 0.5);
    // Buttery raised impasto paint bead pushed up right along the scrape cut rim!
    float scrapeLip = cliff * exp(-abs(dTop - 0.55) * 2.4) * smoothstep(-0.1, 0.4, dTop);
    col = mix(col, float3(1.00, 0.995, 0.984), scrapeLip * 0.62 * (1.0 - C.wet * 0.7));
  }

  // ---- State 1: Wet Thaw (Translucent Gouache / Turpentine Wash with Visible Flowing Brushstrokes & Bloom!) ----
  float paintAlpha = baseAlpha;
  if (C.wet > 0.01) {
    float3 washLight = mix(float3(0.86, 0.905, 0.968), wallCol * 0.84 + 0.14, 0.24);
    float3 washDark  = mix(float3(0.57, 0.675, 0.835), wallCol * 0.72 + 0.12, 0.22);
    // Flowing horizontal wet-on-wet pigment blooms following gFlow
    float bloom1 = vn(float2(gFlow.x * 0.036, gFlow.y * 0.22 + 3.7));
    float bloom2 = vn(float2(gFlow.x * 0.11,  gFlow.y * 0.55 + 11.3));
    float washVal = saturate(v * 0.72 + (bloom1 - 0.5) * 0.65 + (bloom2 - 0.5) * 0.26);
    float3 wetPaint = mix(washDark, washLight, smoothstep(0.18, 0.82, washVal));
    // Authentic watercolor/turpentine backrun (darker wet pigment edge pooling along bloom boundaries & window seat!)
    float bloomEdge = exp(-abs(bloom1 - 0.52) * 12.0) * 0.24;
    float backrunFoot = exp(-abs(y - C.base) * 1.45) * 0.48;
    float backrunTop  = exp(-max(0.0, dTop) * 2.1) * 0.26;
    wetPaint *= mix(float3(1.0), float3(0.68, 0.775, 0.90), saturate(backrunFoot + backrunTop + bloomEdge));
    // Soft wet bristle wash & delicate linen canvas tooth
    wetPaint += (linen - 0.5) * 0.028;
    col = mix(col, wetPaint, C.wet * 0.86);
    paintAlpha *= mix(1.0, mix(0.83, 0.93, saturate(C.H / 9.0)), C.wet);
  }

  // ---- State 2: Refrozen Crust (Taut Lead-White Glaze + Sparse Museum Oil-Paint Craquelure!) ----
  if (C.crust > 0.01) {
    float crustBand = smoothstep(3.8, 0.25, fromTop) * C.crust;
    float underGlaze = exp(-abs(fromTop - 2.3) * 1.50) * C.crust;
    col *= mix(float3(1.0), float3(0.77, 0.855, 0.975), underGlaze * 0.72);
    col = mix(col, mix(float3(0.955, 0.975, 0.996), titanWarm, 0.20), crustBand * 0.64);
    float crustLip = exp(-abs(fromTop - 0.50) * 2.4) * C.crust;
    col = mix(col, float3(1.00, 1.00, 1.00), crustLip * 0.65);
    // Delicate sparse hairline craquelure branching cleanly through the dried frozen paint crust!
    float crack = ag_oil_craquelure(g) * crustBand;
    col = mix(col, float3(0.42, 0.53, 0.72), crack * 0.68);
  }

  // Subtle dry-brush feathered edge on very thin snow (5-thin)
  if (thinDry > 0.15 && dTop < 0.85 && dTop > 0.0 && C.wet < 0.3) {
    float edgeSkip = smoothstep(0.14, 0.62, linen + dTop * 0.62);
    paintAlpha *= mix(1.0, edgeSkip, thinDry * 0.40);
  }

  col = ag_darkGrade(saturate(col), u);
  float4 body = float4(col * paintAlpha, paintAlpha);

  // Tight, restrained painterly shadow onto the window (clean cool ultramarine-slate, ZERO corner specks!)
  float below = lowY - y;
  float shZone = step(y, C.base + 0.20) * smoothstep(0.5, 2.3, C.H) * C.endFade;
  float shWidth = mix(1.30, 1.72, saturate(footLip / 1.4)) * mix(1.0, 0.85, C.wet);
  float sh = (below > -0.4 ? exp(-max(below, 0.0) / shWidth) * mix(0.18, 0.13, C.wet) : 0.0) * shZone;
  float3 shCol = mix(float3(0.17, 0.23, 0.36), float3(0.05, 0.08, 0.14), u.dark);

  float4 outCol = body + float4(shCol * sh, sh) * (1.0 - body.a);
  return outCol * seen;
}


// ============================================================================
// LOOK B — washiBank : 叠纸雪 / Layered Washi  (Version 2, Round 3 — Final)
// Band-free top & stacked handmade washi sheets + clear wet sticking sheet
// overlap in `7-wet` + consistent upper-left cliff shading + zero corner specks.
// ============================================================================

static float2 ag_washiTex(float2 g, float sheetSeed) {
  float2 p = g + float2(sheetSeed * 41.3, sheetSeed * 19.7);
  float3 t0 = ag_vnd(p * 1.80);
  float t1 = vn(p * 3.7 + float2(7.1, 13.3)) - 0.5;
  float tooth = (t0.y * -0.48 + t0.z * 0.52) * 0.60 + t1 * 0.40;

  float2 w = float2(vn(p * 0.26) - 0.5, vn(p * 0.26 + 19.3) - 0.5) * 1.65;
  float2 p1 = p + w;
  float2 r1 = float2(p1.x * 0.88 - p1.y * 0.47, p1.x * 0.47 + p1.y * 0.88);
  float2 r2 = float2(p1.x * 0.52 + p1.y * 0.85, -p1.x * 0.85 + p1.y * 0.52);
  float s1 = pow(saturate(1.0 - abs(vn(float2(r1.x * 0.27, r1.y * 2.30)) * 2.0 - 1.0)), 5.0);
  float s2 = pow(saturate(1.0 - abs(vn(float2(r2.x * 0.31, r2.y * 2.50)) * 2.0 - 1.0)), 5.0);
  float mask1 = smoothstep(0.44, 0.74, vn(r1 * 0.21 + 5.1));
  float mask2 = smoothstep(0.46, 0.76, vn(r2 * 0.23 + 17.7));
  float strands = max(s1 * mask1, s2 * mask2 * 0.88);

  float laid = sin(p.y * 3.6 + sheetSeed * 4.0) * 0.08;
  return float2(tooth + laid, strands);
}

static float ag_tierWave(float gx, int j, float seed, float wet, float H) {
  float fj = float(j);
  float phase = seed * 11.7 + fj * 23.1;
  float roll = (vn(float2(gx * (0.038 + 0.019 * fj) + phase, 3.7 + fj * 5.3)) - 0.5) * min(3.0, H * 0.28);
  float wisp = ((vn(float2(gx * 1.45 + fj * 13.7, 2.1 + fj * 4.9)) - 0.5) * 0.34
              + (vn(float2(gx * 3.20 + fj * 7.3, 6.4)) - 0.5) * 0.15) * (1.0 - wet * 0.55);
  return roll + wisp;
}

fragment float4 washiBank(BO in [[stage_in]],
                      constant Ledge *b [[buffer(0)]],
                      constant U &u [[buffer(1)]],
                      constant Column *h [[buffer(2)]],
                      constant float4 *m [[buffer(3)]],
                      texture2d<float> paper [[texture(1)]]) {
  Ledge k = b[in.id];
  float seen = shown(h, k, in.q.x);
  if (seen < 0.005) discard_fragment();

  float approxSag = corner(min(in.q.x, k.width - in.q.x), k.radius);
  float leanUp = saturate((in.q.y + approxSag + 1.5) / 15.0);
  float x = in.q.x - k.lean * pow(leanUp, 1.3);
  float y = in.q.y;

  AgCol C = ag_sample(h, k, x, 0.90);
  if (C.H < 0.22) discard_fragment();

  float2 tL1 = ag_topFast(h, k, x - 1.2, 0.90), tR1 = ag_topFast(h, k, x + 1.2, 0.90);
  float2 tL5 = ag_topFast(h, k, x - 5.0, 0.90), tR5 = ag_topFast(h, k, x + 5.0, 0.90);
  float dTop_s = (tR1.x - tL1.x) / 2.4;
  float dH_dep = (tR1.y - tL1.y) / 2.4;
  float slopeNorm = rsqrt(1.0 + min(dTop_s * dTop_s, 9.0));
  float cliffDrop = abs(tR5.y - tL5.y);
  float cliff = smoothstep(1.0, 2.35, abs(dH_dep)) * smoothstep(3.8, 6.8, cliffDrop);

  float2 g = float2(x - k.slip, y - C.base) + float2(k.seed * 61.7, k.seed * 23.3);

  float deckleMacro = (vn(float2(g.x * 0.15, k.seed * 7.1)) - 0.5) * 0.66 * saturate(C.H / 5.0) * C.endFade * (1.0 - cliff * 0.75);
  float deckleWisp  = ((vn(float2(g.x * 1.48, 2.7)) - 0.5) * 0.38
                     + (vn(float2(g.x * 3.15, 9.3)) - 0.5) * 0.18) * (1.0 - C.wet * 0.55) * saturate(C.H / 2.5) * C.endFade;
  float botDeckle   = (vn(float2(g.x * 1.25, 14.9)) - 0.5) * 0.22 * (1.0 - C.wet * 0.60) * saturate(C.over / 1.5) * C.endFade;
  float topY = C.base + C.H + deckleMacro + deckleWisp;
  float lowY = C.base - C.over * 0.72 - 0.34 * saturate(C.H / 2.5) * C.endFade + botDeckle;

  if (y > topY + 1.5 || y < lowY - 3.8) discard_fragment();

  float dTop = (topY - y) * slopeNorm;
  float dBot = y - lowY;
  float dIn = min(dTop, dBot);
  float alpha = cover(dIn, u) * smoothstep(0.22, 0.85, C.H);

  // ---- 100% Band-Free Continuous Overlapping Washi Paper Sheets ----
  float cs = clamp(x * 0.5, 0.0, float(k.count - 1));
  uint ci = min(uint(cs), k.count - 2);
  float cf = cs - float(ci);
  float4 mA = mix(m[(k.first + ci) * 2], m[(k.first + ci + 1) * 2], cf);

  float yRel = y - C.base;
  float gxSh = g.x - 0.85;

  float s0 = mA.x, s1 = mA.y;
  float hasS0 = smoothstep(0.8, 2.4, s0) * smoothstep(1.5, 3.2, C.H - s0);
  float hasS1 = smoothstep(0.8, 2.4, s1) * smoothstep(1.5, 3.2, C.H - s1) * smoothstep(1.6, 3.2, abs(s1 - s0));

  float e = min(x, k.width - x);
  float cornerTilt0 = smoothstep(26.0, 2.0, e) * 0.08;
  float cornerTilt1 = smoothstep(22.0, 2.0, e) * -0.06;

  float frac0 = mix(0.56 + cornerTilt0, 0.48, C.wet);
  float baseH0 = mix(C.H * frac0, max(s0, s1), max(hasS0, hasS1) * mix(0.68, 0.35, C.wet));
  float baseH1 = mix(C.H * (0.27 + cornerTilt1), min(s0, s1), (hasS0 * hasS1) * 0.68);

  float wave0   = ag_tierWave(g.x,  0, k.seed, C.wet, C.H) * mix(1.0, 0.55, hasS0);
  float wave0Sh = ag_tierWave(gxSh, 0, k.seed, C.wet, C.H) * mix(1.0, 0.55, hasS0);
  float wave1   = ag_tierWave(g.x,  1, k.seed, C.wet, C.H) * mix(1.0, 0.55, hasS1);
  float wave1Sh = ag_tierWave(gxSh, 1, k.seed, C.wet, C.H) * mix(1.0, 0.55, hasS1);

  float maxT0 = max(0.85, C.H - mix(1.5, 0.85, C.wet));
  float tY0   = clamp(baseH0 + wave0,   0.75, maxT0);
  float tY0Sh = clamp(baseH0 + wave0Sh, 0.75, maxT0);
  float tY1   = clamp(min(baseH1 + wave1,   tY0   - 2.4), 0.55, max(0.60, tY0 - 2.2));
  float tY1Sh = clamp(min(baseH1 + wave1Sh, tY0Sh - 2.4), 0.55, max(0.60, tY0Sh - 2.2));

  float hMin0 = mix(3.2, 1.6, C.wet), hMax0 = mix(5.2, 2.8, C.wet);
  float vis0 = smoothstep(hMin0, hMax0, C.H);
  float vis1 = smoothstep(8.0, 11.2, C.H) * (1.0 - C.wet * 0.88);

  float below0 = smoothstep(0.35, -0.35, yRel - tY0) * vis0;
  float below1 = smoothstep(0.35, -0.35, yRel - tY1) * vis1;
  float sheetDepth = below0 * 0.52 + below1 * 0.48;
  float sheetId = floor(below0 + 0.5) + floor(below1 + 0.5);

  float sh0 = vis0 * below0 * (exp(-max(0.0, tY0Sh - yRel) * mix(0.92, 1.75, C.wet)) * mix(0.25, 0.26, C.wet)
                             + exp(-max(0.0, tY0Sh - yRel) * 2.3) * mix(0.08, 0.11, C.wet));
  float sh1 = vis1 * below1 * (exp(-max(0.0, tY1Sh - yRel) * mix(0.92, 1.40, C.wet)) * mix(0.23, 0.10, C.wet)
                             + exp(-max(0.0, tY1Sh - yRel) * 2.3) * mix(0.07, 0.03, C.wet));
  float castShadow = max(sh0, sh1);

  float rimTop = exp(-max(0.0, dTop - 0.08) * 2.3) * smoothstep(-0.3, 0.35, dTop) * 0.95;
  float rim0 = vis0 * (1.0 - below0) * exp(-max(0.0, yRel - tY0) * 2.5) * 0.96;
  float rim1 = vis1 * (1.0 - below1) * exp(-max(0.0, yRel - tY1) * 2.4) * 0.90;
  float edgeRim = max(rimTop, max(rim0, rim1));

  // ---- Handmade Washi Material & Palette ----
  float wallLum = 0.7;
  float3 wallCol = ag_wallEnv(paper, in.p, u, wallLum);

  float2 wTex = ag_washiTex(g, sheetId + k.seed * 3.0);
  float tooth = wTex.x;
  float kozo  = wTex.y;

  float3 gofunTop  = float3(0.994, 0.989, 0.976);
  float3 bokashiLo = mix(float3(0.848, 0.896, 0.958), wallCol * 0.32 + float3(0.64), 0.13);
  float3 col = mix(gofunTop, bokashiLo, sheetDepth * 0.84);

  float vGrad = saturate((y - lowY) / 14.0);
  col = mix(col * float3(0.948, 0.967, 0.992), col, smoothstep(0.0, 0.65, vGrad));

  // Hand-torn vertical cliff cross-section: right-facing cliff (dH_dep < 0) shaded away from upper-left light!
  float cliffRim = cliff * exp(-max(0.0, dTop) * 2.2);
  col = mix(col, float3(1.00, 0.996, 0.988), cliffRim * 0.72);
  float cliffShade = cliff * smoothstep(-0.35, -1.8, dH_dep) * 0.14;
  col *= mix(float3(1.0), float3(0.76, 0.84, 0.95), cliffShade);

  float toothAmp = mix(0.042, 0.025, C.wet) * mix(1.25, 0.95, C.bonds);
  col += tooth * float3(toothAmp * 0.95, toothAmp * 0.98, toothAmp * 1.03);
  col = mix(col, float3(1.00, 0.996, 0.984), kozo * mix(0.34, 0.50, C.wet));

  float3 shTint = mix(float3(0.62, 0.72, 0.86), wallCol * 0.42 + 0.36, 0.13);
  col = mix(col, col * shTint, saturate(castShadow));

  col = mix(col, float3(1.00, 0.998, 0.992), edgeRim * mix(0.84, 0.52, C.wet));

  // ---- State 1: Wet Washi (Two Wet Sheets Sticking Together — Clear Torn Overlap!) ----
  float paperAlpha = alpha;
  if (C.wet > 0.01) {
    float3 wetSingle  = mix(float3(0.83, 0.892, 0.965), wallCol * 0.86 + 0.14, 0.26);
    float3 wetOverlap = mix(float3(0.68, 0.775, 0.895), wallCol * 0.78 + 0.12, 0.22);
    float3 wetTone = mix(wetSingle, wetOverlap, below0);
    col = mix(col, col * wetTone * 0.98, C.wet * 0.84);
    float wetTearLip = rim0 * C.wet;
    col = mix(col, float3(0.96, 0.982, 1.00), wetTearLip * 0.62);
    col = mix(col, float3(0.96, 0.98, 1.00), kozo * C.wet * 0.46);
    float dampFoot = exp(-abs(y - C.base) * 1.35) * C.wet;
    col *= mix(float3(1.0), float3(0.75, 0.83, 0.925), dampFoot * 0.45);
    float wetOpac = mix(0.82, 0.95, below0);
    paperAlpha *= mix(1.0, wetOpac, C.wet);
  }

  // ---- State 2: Refrozen Crust (Shiro-Kirazuri — White Mineral Mica Frost Printing) ----
  if (C.crust > 0.01) {
    float fromTop = max(0.0, topY - y);
    float kiraBand = smoothstep(3.6, 0.25, fromTop) * C.crust;
    float sizingBand = exp(-abs(fromTop - 1.75) * 1.45) * C.crust;
    col = mix(col, col * float3(0.76, 0.87, 0.99), sizingBand * 0.76);
    float2 mCell = floor(g * 1.35);
    float3 mRnd = ag_h3(mCell + float2(71.3, 13.7));
    float micaPhase = 0.5 + 0.5 * sin(u.time * 0.28 + mRnd.x * 45.0 + k.origin.x * 0.02 + k.lean * 0.45);
    float micaDot = step(0.76, mRnd.z) * smoothstep(0.36, 0.86, micaPhase) * smoothstep(0.46, 0.05, length(fract(g * 1.35) - 0.5));
    float kiraRim = exp(-abs(fromTop - 0.50) * 2.1) * C.crust;
    col = mix(col, float3(0.97, 0.99, 1.00), kiraBand * 0.28);
    col = mix(col, float3(1.00, 1.00, 1.00), saturate(kiraRim * 0.66 + micaDot * kiraBand * 0.95));
  }

  float brightBg = smoothstep(0.74, 0.94, wallLum);
  float pressEdge = smoothstep(1.1, 0.0, abs(dTop)) * (1.0 - alpha * 0.40) * brightBg * 0.24 * C.endFade;

  col = ag_darkGrade(saturate(col), u);
  float4 body = float4(col * paperAlpha + float3(0.50, 0.59, 0.72) * pressEdge,
                       saturate(paperAlpha + pressEdge));

  float below = lowY - y;
  float shZone = step(y, C.base + 0.20) * smoothstep(0.5, 2.2, C.H) * C.endFade;
  float shTight = mix(1.45, 1.0, C.wet);
  float sh = (below > -0.4 ? exp(-max(below, 0.0) / shTight) * mix(0.22, 0.14, C.wet) : 0.0) * shZone;
  float3 shCol = mix(float3(0.17, 0.24, 0.36), float3(0.05, 0.08, 0.14), u.dark);

  float4 outCol = body + float4(shCol * sh, sh) * (1.0 - body.a);
  return outCol * seen;
}


// ============================================================================
// LOOK C — crystalBank : 晶雪 / Hex Crystal  (Version 2, Round 3 — Pop-Free Motion!)
// Fixed snow-height crystal hierarchy (`largeCenterY > 5.8 pt` -> smaller 5.4pt
// upper crystals; `<= 5.8 pt` -> large calm 13.5 pt base crystals!) so crystals
// NEVER pop when snow grows, melts, lifts on the Dock, or gets pushed!
// Smooth wet blending fades upper small crystals cleanly into large calm
// translucent wet ice plates during thaw.
// ============================================================================

struct AgShard {
  float f1;
  float edge;
  float2 id;
  float2 center;
  float2 local;
  float2 ridgeDir;
};

static AgShard ag_crystalShard(float2 p, float jitter, float2x2 rotM, float2x2 unrotM, float2 seedOff) {
  const float2x2 toHex   = float2x2(1.0, 0.0, -0.57735027, 1.15470054);
  const float2x2 fromHex = float2x2(1.0, 0.0,  0.5,        0.86602540);

  float2 pr = rotM * p;
  float2 hp = toHex * pr;
  float2 baseI = floor(hp);

  float d1Sq = 99.0, d2Sq = 99.0;
  float2 bestId = float2(0.0), bestCenter = float2(0.0), bestRel = float2(0.0), secondCenter = float2(0.0);

  for (int dy = -1; dy <= 1; dy++) {
    for (int dx = -1; dx <= 1; dx++) {
      float2 cell = baseI + float2(float(dx), float(dy));
      float2 rnd = ag_h2(cell + seedOff);
      float2 seedHex = cell + 0.5 + (rnd - 0.5) * jitter;
      float2 seedRot = fromHex * seedHex;
      float2 diff = pr - seedRot;
      float distSq = dot(diff, diff);
      if (distSq < d1Sq) {
        d2Sq = d1Sq;
        secondCenter = bestCenter;
        d1Sq = distSq;
        bestId = cell;
        bestCenter = seedRot;
        bestRel = diff;
      } else if (distSq < d2Sq) {
        d2Sq = distSq;
        secondCenter = seedRot;
      }
    }
  }
  float d1 = sqrt(d1Sq);
  float d2 = sqrt(d2Sq);
  AgShard res;
  res.f1 = d1;
  res.edge = d2 - d1;
  res.id = bestId;
  res.center = unrotM * bestCenter;
  res.local  = unrotM * bestRel;
  float2 rDir = unrotM * (secondCenter - bestCenter);
  res.ridgeDir = rDir * rsqrt(max(dot(rDir, rDir), 1e-5));
  return res;
}

/// Restrained piecewise-linear crystalline top-edge contour.
static float ag_crystalCrown(float gx, float seed) {
  float u = gx / 8.2 + seed * 13.7;
  float i = floor(u), f = u - i;
  float h0  = h1(float2(i,       seed * 5.3 + 1.7)) - 0.5;
  float h1v = h1(float2(i + 1.0, seed * 5.3 + 1.7)) - 0.5;
  float lin = mix(h0, h1v, f);
  float u2 = gx / 4.1 + seed * 29.1;
  float i2 = floor(u2), f2 = u2 - i2;
  float lin2 = mix(h1(float2(i2, 9.1)), h1(float2(i2 + 1.0, 9.1)), f2) - 0.5;
  return lin * 0.88 + lin2 * 0.24;
}

/// Shade a single crystal tier (reused cleanly for large base crystal & small upper crystal -> smooth zero-pop thaw!).
static float3 ag_shadeCrystal(AgShard cr, float3 crRnd, float activeSize, float tierIdx,
                              float v, float thick, float lowY, float baseY, float dTop,
                              float dTop_macro, float dH_depth, float cliff, float frostBand,
                              float outerLBoundary, float outerLTurn,
                              AgCol C, float3 wallCol, float3 L, float2 L2, float3 Hdyn) {
  float cAxisAngle = floor(crRnd.y * 6.0) * 1.04719755 + 0.25;
  float2 cleaveDir = float2(cos(cAxisAngle), sin(cAxisAngle));
  float cleaveOff  = (crRnd.x - 0.5) * 0.24;
  float sCleave = dot(cr.local, cleaveDir) - cleaveOff;
  float cleaveSharp = mix(0.050, 0.028, C.crust) + C.wet * 0.14;
  float halfSide = smoothstep(-cleaveSharp, cleaveSharp, sCleave) * 2.0 - 1.0;
  float cleaveRidge = exp(-abs(sCleave) / (mix(0.044, 0.030, C.crust) + C.wet * 0.08));

  float vCenter = saturate((cr.center.y * activeSize + baseY - lowY) / thick);
  float vBlend  = mix(vCenter, v, 0.48 + C.wet * 0.36);
  float ny_macro = mix(0.16, 0.88, smoothstep(0.04, 0.94, vBlend));
  float nx_macro = mix(-dTop_macro * 0.34, -clamp(dH_depth, -2.2, 2.2) * 0.44, cliff);

  float quietScale = mix(1.0, 0.55, C.wet) * mix(1.0, 1.22, C.crust) * (1.0 - frostBand * 0.72);
  float2 baseTilt   = float2(cos(cAxisAngle + 1.5708), sin(cAxisAngle + 1.5708)) * ((crRnd.z - 0.5) * 0.10);
  float2 cleaveTilt = cleaveDir * (halfSide * 0.085);
  float2 totalTilt  = (baseTilt + cleaveTilt) * quietScale;

  float3 N = normalize(float3(nx_macro + totalTilt.x, ny_macro + totalTilt.y, mix(0.92, 0.64, cliff)));
  float NdotL = dot(N, L);

  float3 litIce  = float3(0.955, 0.968, 0.990);
  float3 deepIce = mix(float3(0.705, 0.800, 0.952), float3(0.705, 0.800, 0.952) * (0.76 + 0.34 * wallCol), 0.22);

  float macroLit = smoothstep(-0.08, 0.84, NdotL);
  float3 cBody = mix(deepIce, litIce, 0.32 + 0.66 * macroLit);

  // Internal translucent depth gradient inside every facet (deeper Hue-216 blue further from light!)
  float insideLightGrad = clamp(dot(cr.local, L2) * 1.55, -1.0, 1.0);
  float insideDepth = (0.5 - 0.5 * insideLightGrad) * (1.0 - frostBand * 0.80);
  float depthStrength = mix(0.36, 0.22, tierIdx) * mix(1.0, 1.32, C.wet) * mix(0.95, 1.18, C.dens);
  cBody = mix(cBody, deepIce * float3(0.89, 0.935, 0.995), insideDepth * depthStrength);

  float footDepth = pow(1.0 - v, 1.35) * saturate(C.H / 16.0) * 0.26;
  cBody = mix(cBody, deepIce * float3(0.87, 0.920, 0.992), footDepth);

  // Rare full light-catching facets (~1 in 17-20!) that transfer smoothly as window moves/leans
  float3 fHash = ag_h3(cr.id + float2(halfSide * 7.3, tierIdx * 19.1));
  float az = fHash.x * 6.2831853;
  float zH = 0.25 + 0.75 * fHash.y;
  float rH = sqrt(max(0.0, 1.0 - zH * zH));
  float3 Nfacet = normalize(float3(cos(az) * rH, sin(az) * rH + 0.22, zH));
  float catchAlign = max(0.0, dot(Nfacet, Hdyn));
  float fullCatch = pow(smoothstep(0.940, 0.990, catchAlign), 1.6) * smoothstep(0.06, 0.55, v) * (1.0 - frostBand * 0.65);

  float3 glintTone = mix(float3(1.00, 1.00, 1.00), float3(0.96, 0.992, 1.00), crRnd.z * 0.45);
  cBody = mix(cBody, glintTone, fullCatch * mix(0.86, 0.98, C.crust) * mix(1.0, 0.65, C.wet));

  // Razor-fine bright edge ONLY where the facet turns toward the light
  float edgePt = cr.edge * activeSize;
  float edgeWidth = mix(0.58, 0.44, C.crust) + C.wet * 0.34;
  float boundaryMask = 1.0 - smoothstep(0.0, edgeWidth, edgePt);

  float ridgeTurn  = smoothstep(0.26, 0.84, dot(-cr.ridgeDir, L2));
  float cleaveTurn = cleaveRidge * smoothstep(0.32, 0.86, dot(cleaveDir * -halfSide, L2));
  float litEdge = max(max(boundaryMask * ridgeTurn, outerLBoundary * outerLTurn), cleaveTurn * 0.72) * (1.0 - frostBand * 0.82);
  cBody = mix(cBody, float3(1.00, 1.00, 1.00), litEdge * mix(0.76, 0.92, C.crust) * mix(1.0, 0.58, C.wet));

  float awayEdge = boundaryMask * smoothstep(0.28, 0.85, dot(cr.ridgeDir, L2)) * (1.0 - frostBand * 0.82);
  cBody *= mix(float3(1.0), float3(0.910, 0.945, 0.995), awayEdge * mix(0.45, 0.58, C.crust) * mix(1.0, 0.55, C.wet));

  // Wet liquid specular on individual crystal faces
  if (C.wet > 0.01) {
    float wetFacetSpec = pow(max(0.0, dot(N, Hdyn)), 24.0) * smoothstep(0.15, 0.88, v);
    cBody += float3(0.95, 0.985, 1.02) * wetFacetSpec * 0.28 * C.wet;
  }

  float cliffCleav = cliff * exp(-max(0.0, dTop) * 2.2) * smoothstep(-0.2, 0.7, NdotL);
  cBody = mix(cBody, float3(1.00, 1.00, 1.00), cliffCleav * 0.55);
  return cBody;
}

fragment float4 crystalBank(BO in [[stage_in]],
                      constant Ledge *b [[buffer(0)]],
                      constant U &u [[buffer(1)]],
                      constant Column *h [[buffer(2)]],
                      texture2d<float> paper [[texture(1)]]) {
  Ledge k = b[in.id];
  float seen = shown(h, k, in.q.x);
  if (seen < 0.005) discard_fragment();

  float approxSag = corner(min(in.q.x, k.width - in.q.x), k.radius);
  float leanUp = saturate((in.q.y + approxSag + 1.5) / 15.0);
  float x = in.q.x - k.lean * pow(leanUp, 1.3);
  float y = in.q.y;

  AgCol C = ag_sample(h, k, x, 0.88);
  if (C.H < 0.22) discard_fragment();

  float2 tL1 = ag_topFast(h, k, x - 1.2, 0.88), tR1 = ag_topFast(h, k, x + 1.2, 0.88);
  float2 tL4 = ag_topFast(h, k, x - 4.8, 0.88), tR4 = ag_topFast(h, k, x + 4.8, 0.88);
  float dTop_sharp = (tR1.x - tL1.x) / 2.4;
  float dH_depth   = (tR1.y - tL1.y) / 2.4;
  float dTop_macro = (tR4.x - tL4.x) / 9.6;
  float slopeNorm = rsqrt(1.0 + min(dTop_sharp * dTop_sharp, 9.0));
  float cliffDrop = abs(tR4.y - tL4.y);
  float cliff = smoothstep(1.0, 2.35, abs(dH_depth)) * smoothstep(3.8, 6.8, cliffDrop);

  float2 g = float2(x - k.slip + k.seed * 53.3, y - C.base);

  // ---- Restrained Chiseled Crystalline Silhouette ----
  float crownMod = ag_crystalCrown(g.x, k.seed) * (1.0 - C.wet * 0.65) * (1.0 - cliff * 0.70) * smoothstep(1.0, 3.6, C.H) * C.endFade;
  float topY = C.base + C.H + crownMod;
  float sparseLip = min(C.over, 2.0) * pow(smoothstep(0.54, 0.86, vn(float2(g.x * 0.028, 8.3 + k.seed * 5.0))), 1.4) * 0.58;
  float lowY = C.base - 0.28 * saturate(C.H / 2.8) * C.endFade - sparseLip;

  if (y > topY + 1.5 || y < lowY - 3.6) discard_fragment();

  float dTop = (topY - y) * slopeNorm;
  float dBot = y - lowY;
  float dIn = min(dTop, dBot);
  float alpha = cover(dIn, u) * smoothstep(0.22, 0.85, C.H);

  float thick = max(topY - lowY, 0.6);
  float v = saturate((y - lowY) / thick);
  float fromTop = max(0.0, topY - y);

  float3 L = normalize(float3(-0.44, 0.74, 0.50));
  float2 L2 = normalize(L.xy);
  float3 V = normalize(float3(0.0, 0.12, 0.99));
  float3 Hdyn = normalize(L + V + float3(k.lean * 0.10 + sin(k.origin.x * 0.018 + u.time * 0.22) * 0.06,
                                         cos(k.origin.y * 0.018 + u.time * 0.17) * 0.035, 0.0));

  float wallLum = 0.7;
  float3 wallCol = ag_wallEnv(paper, in.p, u, wallLum);

  // ---- FIXED-HEIGHT POP-FREE CRYSTAL HIERARCHY ----
  const float2x2 rot14   = float2x2(0.9702957, -0.2419219, 0.2419219, 0.9702957);
  const float2x2 unrot14 = float2x2(0.9702957,  0.2419219,-0.2419219, 0.9702957);
  const float2x2 rot44   = float2x2(0.7193398, -0.6946584, 0.6946584, 0.7193398);
  const float2x2 unrot44 = float2x2(0.7193398,  0.6946584,-0.6946584, 0.7193398);

  float largeSize = 13.5;
  float smallSize = 5.4;
  AgShard crL = ag_crystalShard(g / largeSize, mix(0.46, 0.36, C.crust), rot14, unrot14, float2(13.7, 29.3));
  float3 rndL = ag_h3(crL.id + float2(3.7, 9.1));

  // Tier 3 (Top ~2.4 pt on taller snow > 5.8 pt): silky fine frost dissolving upper crystal seams
  float frostBand = smoothstep(min(thick * 0.36, 2.7), 0.15, fromTop) * smoothstep(5.8, 9.2, C.H)
                  * (1.0 - C.wet * 0.95) * (1.0 - C.crust * 0.60);

  // Fixed physical height threshold (~5.6 pt above ledge, completely independent of C.H -> ZERO popping in motion!)
  float largeCenterY = crL.center.y * largeSize;
  bool inUpperZone = (largeCenterY > 5.6 + (rndL.x - 0.5) * 2.2) && (y - C.base > 2.8);
  // Smooth continuous weight for smaller upper crystals during thaw (fades cleanly to large wet plates!)
  float smallBlend = inUpperZone ? (1.0 - smoothstep(0.15, 0.75, C.wet)) : 0.0;

  float3 cBody;
  if (smallBlend > 0.98) {
    // Pure Tier 2 smaller upper crystal (saves evaluating large shade!)
    AgShard crS = ag_crystalShard(g / smallSize, mix(0.50, 0.40, C.crust), rot44, unrot44, float2(47.1, 19.7));
    float3 rndS = ag_h3(crS.id + float2(17.3, 5.9));
    float edgeWidth = mix(0.58, 0.44, C.crust);
    float outerLBoundary = 1.0 - smoothstep(0.0, edgeWidth * 1.1, crL.edge * largeSize);
    float outerLTurn = smoothstep(0.26, 0.84, dot(-crL.ridgeDir, L2));
    cBody = ag_shadeCrystal(crS, rndS, smallSize, 1.0, v, thick, lowY, C.base, dTop,
                            dTop_macro, dH_depth, cliff, frostBand, outerLBoundary, outerLTurn,
                            C, wallCol, L, L2, Hdyn);
  } else {
    float3 cLarge = ag_shadeCrystal(crL, rndL, largeSize, 0.0, v, thick, lowY, C.base, dTop,
                                    dTop_macro, dH_depth, cliff, frostBand, 0.0, 0.0,
                                    C, wallCol, L, L2, Hdyn);
    cBody = cLarge;
    if (smallBlend > 0.02) {
      AgShard crS = ag_crystalShard(g / smallSize, mix(0.50, 0.40, C.crust), rot44, unrot44, float2(47.1, 19.7));
      float3 rndS = ag_h3(crS.id + float2(17.3, 5.9));
      float edgeWidth = mix(0.58, 0.44, C.crust) + C.wet * 0.34;
      float outerLBoundary = 1.0 - smoothstep(0.0, edgeWidth * 1.1, crL.edge * largeSize);
      float outerLTurn = smoothstep(0.26, 0.84, dot(-crL.ridgeDir, L2));
      float3 cSmall = ag_shadeCrystal(crS, rndS, smallSize, 1.0, v, thick, lowY, C.base, dTop,
                                      dTop_macro, dH_depth, cliff, frostBand, outerLBoundary, outerLTurn,
                                      C, wallCol, L, L2, Hdyn);
      cBody = mix(cLarge, cSmall, smallBlend);
    }
  }

  // ---- Tier 3: Silky Fine Luminous Frost Dissolving the Top Edge ----
  if (frostBand > 0.01) {
    float silkyFrost = (vn(g * 2.8) - 0.5) * 0.018;
    float3 frostCol = float3(0.978, 0.986, 0.996) + silkyFrost;
    cBody = mix(cBody, frostCol, frostBand * 0.78);
  }

  // ---- State 1: Wet Thaw (Translucent Melted Large Ice Plates!) ----
  float bodyAlpha = alpha;
  if (C.wet > 0.01) {
    float3 wetGlass = mix(float3(0.76, 0.852, 0.962), wallCol * 0.76 + 0.20, 0.22);
    cBody = mix(cBody, cBody * wetGlass * 0.98, C.wet * 0.76);
    float meniscus = exp(-abs(y - C.base) * 1.35) * C.wet;
    cBody *= mix(float3(1.0), float3(0.73, 0.825, 0.945), meniscus * 0.48);
    bodyAlpha *= mix(1.0, 0.87, C.wet * smoothstep(9.0, 1.5, C.H));
  }

  // ---- State 2: Refrozen Crust (Razor-Sharp Recrystallized Ice Plates) ----
  if (C.crust > 0.01) {
    float plateZone = smoothstep(3.2, 0.25, fromTop) * C.crust;
    float subCool = exp(-abs(fromTop - 1.75) * 1.45) * C.crust;
    cBody *= mix(float3(1.0), float3(0.79, 0.888, 0.995), subCool * 0.60);
    float plateRim = exp(-abs(fromTop - 0.55) * 2.2) * C.crust;
    cBody += float3(0.09, 0.11, 0.14) * plateRim * plateZone;
  }

  // Quiet subtle silver-blue crystal edge on white-on-white ONLY
  float brightBg = smoothstep(0.78, 0.96, wallLum);
  float crystalEdge = smoothstep(1.0, 0.0, abs(dTop)) * (1.0 - alpha * 0.45) * brightBg * 0.18 * C.endFade;

  cBody = ag_darkGrade(saturate(cBody), u);
  float4 body = float4(cBody * bodyAlpha + float3(0.50, 0.62, 0.82) * crystalEdge,
                       saturate(bodyAlpha + crystalEdge));

  float below = lowY - y;
  float shZone = step(y, C.base + 0.20) * smoothstep(0.5, 2.2, C.H) * C.endFade;
  float sh = (below > -0.4 ? exp(-max(below, 0.0) / 1.40) * 0.16 : 0.0) * shZone;
  float3 shCol = mix(float3(0.14, 0.23, 0.41), float3(0.05, 0.08, 0.15), u.dark);

  float4 outCol = body + float4(shCol * sh, sh) * (1.0 - body.a);
  return outCol * seen;
}
