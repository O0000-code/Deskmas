// The decorations: pictures, strokes, small shapes and light. TrimEasel.swift says what goes where.
struct Dab { float2 p, uv; float4 c, k; };                                                   // the same layout as in TrimEasel.swift; c: colour, premultiplied; k.x: which kind of mark
struct DabOut { float4 pos [[position]]; float2 q, uv; float4 c, k; };
vertex DabOut trimV(uint v [[vertex_id]], constant Dab *d [[buffer(0)]], constant float4 &view [[buffer(1)]]) {
    DabOut o; o.q = d[v].p; o.pos = float4(d[v].p.x / view.x * 2 - 1, 1 - d[v].p.y / view.y * 2, 0, 1); o.uv = d[v].uv; o.c = d[v].c; o.k = d[v].k; return o; }
fragment float4 trimF(DabOut i [[stage_in]], constant float4 &view [[buffer(1)]], constant float4 *hide [[buffer(2)]], texture2d<float> pic [[texture(0)]]) {
    constexpr sampler smoothly(filter::linear, mip_filter::linear, address::clamp_to_zero), crisply(filter::nearest, address::clamp_to_zero);
    const float px = view.z; float4 c = i.c; const int kind = int(i.k.x + 0.5);
    float4 t = view.w > 0.5 ? pic.sample(crisply, i.uv) : pic.sample(smoothly, i.uv, bias(-0.5));                // sampled for every kind: a sampler inside a branch would have no derivatives
    if (kind == 0) c *= saturate(i.k.y);                                                                          // a plain shape; k.y runs from 1 to 0 across its soft edge
    else if (kind == 1) c *= t;                                                                                   // a picture
    else if (kind == 2) c *= t.a;                                                                                 // only its outline
    else if (kind == 3) { float r = length(i.uv); c *= r < 0.25 ? mix(1.0, 0.42, r * 4) : r < 1 ? mix(0.42, 0.0, (r - 0.25) / 0.75) : 0.0; }      // candle light
    else if (kind == 4) { float r = length(i.uv); c *= saturate((1 - r) / max(fwidth(r), 1e-4) + 0.5); }          // an ellipse
    else if (kind == 5) { float d = length(float2(max(i.uv.x, 0.0), i.uv.y)) - i.k.y; c *= saturate(0.5 - d * px * i.k.z); }                      // a stroke with round ends
    for (int n = 0, m = int(hide[0].x); n < m; n++) {                                                             // windows that lie in front
        float4 r = hide[1 + n]; float2 h = r.zw * 0.5, a = abs(i.q - r.xy - h) - h + hide[0].y; float d = length(max(a, 0.0)) + min(max(a.x, a.y), 0.0) - hide[0].y; c *= saturate(d * px + 0.5); }
    return c; }
