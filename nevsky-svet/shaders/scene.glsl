// Pass 1: draws the picture at 2x4 samples per character cell.
uniform sampler2D uPlates;   // 4 x 4 photos without the lantern
uniform sampler2D uDepths;   // r: depth, g: other street lanterns, b: their delay
uniform sampler2D uLight;    // light of the real lantern recorded on video, 5 samples per second, 4 heights
out vec4 frag;

const float PI = 3.14159265;

// ---------------- light ----------------
// part of the recording used at each place: start, end
const vec2 REC[14] = vec2[14](vec2(30.0, 43.4), vec2(83.0, 92.0), vec2(101.4, 102.2), vec2(0.5, 5.0), vec2(16.0, 29.0), vec2(6.6, 15.4), vec2(88.6, 100.4),
                              vec2(61.0, 76.0), vec2(80.0, 91.6), vec2(101.4, 102.2), vec2(27.0, 43.0), vec2(45.0, 60.0), vec2(101.4, 102.2), vec2(29.0, 42.0));
vec3 rec(int i, float t, float h){      // i: number of the stop
  float a = i == 0 ? T_LAND - 1.0 : mix(MID[i - 1], MID[i], 0.35), b = i == N - 1 ? T_BACK : mix(MID[i], MID[min(i + 1, N - 1)], 0.68);
  vec2 r = REC[uOrder[i]];
  float v = mix(r.x, r.y, clamp((t - a) / (b - a), 0.0, 1.0));
  return textureLod(uLight, vec2(v * 5.0 / 512.0, 0.125 + 0.75 * (1.0 - h)), 0.0).rgb;
}
vec3 lampAt(Cam c, float t, float h, float side){       // h: 0 bottom .. 1 top of the glass
  vec3 l = mix(rec(c.i, t, h), rec(min(c.i + 1, N - 1), t, h), c.b);
  float f = 0.62 * noise(vec2(side * 3.7 + t * 0.9, h * 1.6 - t * 1.7)) + 0.38 * noise(vec2(side * 9.1 - t * 2.3, h * 3.0 - t * 4.1));
  return l * (0.80 + 0.62 * f);
}

// ---------------- distance helpers ----------------
float capsule(vec3 p, vec3 a, vec3 b, float r){
  vec3 pa = p - a, ba = b - a;
  return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0)) - r;
}
float box3(vec3 p, vec3 b){ vec3 q = abs(p) - b; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0); }
float ring(vec2 q, float at, float r, float h){ q.y -= at; vec2 d = abs(q) - vec2(r, h); return length(max(d, 0.0)) - 0.025; }
vec2 hexFold(vec2 p){
  float s = PI / 3.0, a = atan(p.y, p.x);
  a = mod(a + 0.5 * s, s) - 0.5 * s;
  return length(p) * vec2(cos(a), sin(a));
}

// ---------------- the lantern; sizes come from the photos (tools/cams.json) ----------------
const float GB = 0.30, GT = 1.74;                       // glass: bottom, top
float glassR(float y){ return mix(0.485, 0.955, (y - GB) / (GT - GB)); }

// material: 1 metal, 2 glass, 3 LED plate
vec2 lantern(vec3 p){
  vec2 h = hexFold(p.xz);
  float d, m = 1.0;
  float R = glassR(clamp(p.y, GB, GT));
  float face = (h.x - 0.866 * R) * 0.955;
  float slab = abs(p.y - 0.5 * (GB + GT)) - 0.5 * (GT - GB);
  float glass = max(face + 0.03, slab);
  float edge = R * 0.5 - abs(h.y);
  float post = max(max(face, slab), min(edge - 0.070, min(p.y - GB - 0.05, GT - 0.07 - p.y)));
  d = max(post, -(face + 0.12));
  if (glass < d) { d = glass; m = 2.0; }

  float ys = clamp(p.y, -0.02, GB);
  float sk = (h.x - 0.866 * mix(0.63, 0.485, (ys + 0.02) / (GB + 0.02))) * 0.90;
  float skirt = max(max(sk, -(sk + 0.045)), abs(p.y - 0.14) - 0.16);
  if (skirt < d) { d = skirt; m = 1.0; }
  float led = max(h.x - 0.47, abs(p.y - 0.13) - 0.03);
  if (led < d) { d = led; m = 3.0; }

  float eave = max(h.x - 0.866 * mix(1.12, 0.60, clamp((p.y - 1.86) / 0.20, 0.0, 1.0)), abs(p.y - 1.90) - 0.16) * 0.72;
  float yr = clamp((p.y - 2.02) / 0.58, 0.0, 1.0);
  float roof = max(h.x - 0.866 * mix(0.56, 0.24, pow(yr, 0.8)), abs(p.y - 2.31) - 0.30) * 0.75;
  eave = min(eave, roof); if (eave < d) { d = eave; m = 1.0; }

  // forged cresting on the corners and between them
  vec2 k = hexFold(vec2(p.x * 0.8660254 - p.z * 0.5, p.x * 0.5 + p.z * 0.8660254));
  vec3 c = vec3(k.x - 0.98, p.y - 1.86, k.y);
  float cr = capsule(c, vec3(0.06, 0.0, 0.0), vec3(0.17, 0.42, 0.0), 0.024);
  cr = min(cr, length(vec2(length(c.xy - vec2(-0.03, 0.16)) - 0.085, c.z)) - 0.022);
  cr = min(cr, length(vec2(length(c.xy - vec2(0.03, 0.33)) - 0.055, c.z)) - 0.022);
  vec3 e = vec3(h.x - 0.86, p.y - 1.90, abs(h.y));
  cr = min(cr, length(vec2(length(e.zy - vec2(0.22, 0.05)) - 0.07, e.x)) - 0.020);
  cr = min(cr, capsule(e, vec3(0.0), vec3(0.0, 0.24, 0.0), 0.030));

  // stem, cross piece, finials
  vec2 q = vec2(length(p.xz), p.y);
  float st = min(cr, max(q.x - 0.090, abs(q.y - 3.25) - 0.75));
  st = min(st, ring(q, 2.62, 0.17, 0.02)); st = min(st, ring(q, 2.95, 0.11, 0.05)); st = min(st, ring(q, 3.30, 0.12, 0.03));
  st = min(st, ring(q, 3.48, 0.13, 0.02)); st = min(st, ring(q, 3.62, 0.12, 0.02));
  st = min(st, box3(p - vec3(0.0, 3.90, 0.0), vec3(0.13, 0.18, 0.13)));
  st = min(st, ring(q, 4.14, 0.11, 0.02));
  st = min(st, length(p - vec3(0.0, 4.33, 0.0)) - 0.075);
  st = min(st, length((p - vec3(-0.44, 3.90, 0.0))) - 0.075);
  vec2 a = vec2(length(p.zy - vec2(0.0, 3.90)), p.x);
  st = min(st, max(a.x - 0.070, abs(a.y - 1.2) - 1.6));
  st = min(st, ring(a, 0.30, 0.12, 0.04)); st = min(st, ring(a, 0.44, 0.13, 0.02)); st = min(st, ring(a, 0.60, 0.11, 0.02));

  // curved brace
  vec3 b = p - vec3(1.55, 2.84, 0.0);
  if (b.x > 0.0 && b.y > 0.0) st = min(st, length(vec2(length(b.xy) - 0.73, b.z)) - 0.048);
  st = min(st, capsule(p, vec3(2.28, 2.84, 0.0), vec3(2.28, 0.0, 0.0), 0.050));
  st = min(st, capsule(p, vec3(1.55, 3.57, 0.0), vec3(0.72, 3.57, 0.0), 0.050));
  st = min(st, length(p - vec3(0.63, 3.57, 0.0)) - 0.080);
  st = min(st, min(length(p - vec3(0.86, 3.57, 0.0)), length(p - vec3(1.12, 3.57, 0.0))) - 0.095);
  st = min(st, min(capsule(p, vec3(0.86, 3.57, 0.0), vec3(0.86, 3.9, 0.0), 0.045), capsule(p, vec3(1.12, 3.57, 0.0), vec3(1.12, 3.9, 0.0), 0.045)));
  st = min(st, length(p - vec3(2.28, -0.12, 0.0)) - 0.085);
  vec3 cl = vec3(p.x, abs(p.y - 1.30) - 1.0, p.z); cl.y = abs(cl.y) - 0.13;
  st = min(st, min(length(cl - vec3(2.28, 0.0, 0.0)) - 0.095, capsule(cl, vec3(2.28, 0.0, 0.0), vec3(2.79, 0.0, 0.0), 0.045)));

  // pole, its head and spire, floodlights below
  vec3 pp = p - vec3(2.786, 0.0, 0.0); vec2 pq = vec2(length(pp.xz), p.y);
  float pole = max(pq.x - (p.y < 2.5 ? 0.165 : 0.140), p.y - 3.6);
  pole = min(pole, ring(pq, 2.50, 0.165, 0.10)); pole = min(pole, ring(pq, 0.40, 0.17, 0.30)); pole = min(pole, ring(pq, 3.58, 0.20, 0.04));
  pole = min(pole, box3(pp - vec3(0.0, 3.98, 0.0), vec3(0.19, 0.33, 0.19)));
  pole = min(pole, ring(pq, 4.40, 0.17, 0.02)); pole = min(pole, length(pp - vec3(0.0, 4.64, 0.0)) - 0.15);
  pole = min(pole, max(pq.x - mix(0.095, 0.035, clamp((p.y - 4.7) / 0.9, 0.0, 1.0)), abs(p.y - 5.15) - 0.45) * 0.95);
  pole = min(pole, min(capsule(pp, vec3(0.1, 3.9, 0.0), vec3(0.34, 3.9, 0.0), 0.045), length(pp - vec3(0.36, 3.9, 0.0)) - 0.075));
  pole = min(pole, ring(pq, -2.10, 0.31, 0.05));
  vec3 f1 = pp - vec3(-0.52, -2.55, 0.25); f1.xy = mat2(0.94, 0.34, -0.34, 0.94) * f1.xy; pole = min(pole, box3(f1, vec3(0.12, 0.42, 0.30)) * 0.9);
  vec3 f2 = pp - vec3(0.50, -3.05, -0.10); f2.xy = mat2(0.90, -0.43, 0.43, 0.90) * f2.xy; pole = min(pole, box3(f2, vec3(0.14, 0.36, 0.30)) * 0.9);
  st = min(st, pole);
  if (st < d) { d = st; m = 1.0; }
  return vec2(d, m);
}

// ---------------- the place, exactly as photographed ----------------
const float GAIN[14] = float[14](1.0, 1.5, 0.95, 1.60, 1.35, 1.35, 1.85, 1.10, 1.15, 0.95, 1.90, 1.90, 1.10, 1.25);
const int WALL = 12348;                                          // bits of the places without sky: 2 3 4 5 12 13
vec3 plate(int stop, vec2 uv, Cam c, float t, vec3 spill){
  int i = uOrder[stop];
  float hh = viewH(i) * push(t - MID[stop]);
  vec2 p = vec2(mix(LAMP[i].x, VIEW[i].x, tall()), VIEW[i].y) + vec2(uv.x, -uv.y) * hh;
  // true turn of the camera, damped so that the photo never ends
  float F = LAMP[i].z * POSE[i].w; vec2 raw = vec2(c.az - radians(POSE[i].x), c.el - radians(POSE[i].y)) * F * 0.62;
  float lim = i == 6 ? 170.0 : 290.0; vec2 sh = lim * raw / (lim + abs(raw)) * vec2(1.0, 0.7);
  vec2 tile = vec2(float(i % 4), float(i / 4)), P = vec2(2400.0, 1600.0), q = p + sh;
  vec3 dep = vec3(0.0);
  for (int j = 0; j < 4; j++){
    vec2 a = clamp(q / P, 0.006, 0.994);
    dep = textureLod(uDepths, (tile + a) / 4.0, 0.0).rgb;
    q = p + sh * (1.0 - 0.85 * dep.r);
  }
  q = q / P;
  q = 1.0 - abs(1.0 - mod(q, 2.0));                              // mirrored edge
  vec2 a = clamp(q, 0.004, 0.996);
  dep = textureLod(uDepths, (tile + a) / 4.0, 0.0).rgb;
  vec3 col = textureLod(uPlates, (tile + a) / 4.0, 0.6).rgb;
  col = pow(col, vec3(1.06)) * GAIN[i];
  if ((WALL >> i & 1) == 0) col *= mix(0.62, 1.0, ss(0.02, 0.12, dep.r));                  // the sky steps back, the lantern leads
  float l = dot(col, vec3(0.3, 0.6, 0.1)); col = max(mix(vec3(l), col, 1.08), 0.0);
  if (i == 6) col += dep.g * (col * lampAt(c, t - dep.b * 7.0, 0.5, dep.b * 20.0) * 2.0 - col);   // the whole street plays
  return col * (1.0 + spill);
}

float gRain = 0.0;                                              // tells the next pass to print random characters

vec3 scene(vec2 uv, vec4 rn, bool first, float t, float open){   // rn: rain, first: it falls from the logo
  Cam c = camera(t, uRain > 0 && !first ? rn.x : -1.0);          // the rain opens the next photo with its own lantern
  if (first) c = riding(c, t);
  vec2 v = uv + c.off;                                           // lantern is at 0
  float cr = cos(c.roll), sr = sin(c.roll);
  vec2 w = vec2(v.x * cr - v.y * sr, v.x * sr + v.y * cr) / c.s; // in lantern units
  vec3 f = -vec3(cos(c.az) * cos(c.el), sin(c.el), sin(c.az) * cos(c.el));
  vec3 r = vec3(sin(c.az), 0.0, -cos(c.az)), u = cross(r, f);
  vec3 T = vec3(0.0, 1.0, 0.0), ro = T - f * c.dist, rd = normalize(f * c.dist + r * w.x + u * w.y);

  float on = t < T_BACK ? (LOGO_JOIN > 0.0 && uIntro == 0 ? ss(T_FLY + 0.6, T_FLY + 2.3, t) : ss(T_LAND - 1.15, T_LAND + 0.2, t)) : 1.0 - ss(T_BACK, T_BACK + 2.6, t);
  float led = t < T_BACK ? on : 1.0 - ss(T_BACK + 1.0, T_BACK + 3.4, t);
  vec3 lamp = lampAt(c, t, 0.45, 0.0) * on;

  float d = c.dist - 7.0, m = 0.0; bool hit = false;
  vec3 col = vec3(0.0);
  float near = min(abs(w.x), 9.0);
  for (int i = 0; i < 90; i++){
    vec2 h = lantern(ro + rd * d);
    if (h.x < 0.006) { hit = true; m = h.y; break; }
    d += h.x * 0.92; if (d > c.dist + 9.0) break;
  }
  if (hit){
    vec3 p = ro + rd * d; vec2 e = vec2(0.006, 0.0);
    vec3 n = normalize(vec3(lantern(p + e.xyy).x - lantern(p - e.xyy).x, lantern(p + e.yxy).x - lantern(p - e.yxy).x, lantern(p + e.yyx).x - lantern(p - e.yyx).x));
    if (m > 2.5){
      vec2 g = mat2(0.80, 0.60, -0.60, 0.80) * p.xz, a = abs(g), q = fract(g * vec2(7.0, 6.0)) - 0.5;
      float dots = (a.x < 0.40 && a.y < 0.30) ? 0.38 + 0.75 * ss(0.42, 0.12, length(q)) : 0.16;
      col = vec3(1.0, 0.98, 0.92) * dots * led * (n.y < 0.0 ? 1.0 : 0.2);
    } else if (m > 1.5){
      float y = (p.y - GB) / (GT - GB), side = floor(atan(p.z, p.x) / (PI / 3.0) + 0.5); vec2 h = hexFold(p.xz);
      vec3 l = lampAt(c, t, clamp(y, 0.0, 1.0), side);
      float g = 0.60 + 0.50 * exp(-3.0 * (y - 0.45) * (y - 0.45)) * (1.0 - 0.5 * pow(abs(h.y) / (glassR(p.y) * 0.5), 2.0));
      g *= 0.78 + 0.22 * max(dot(n, -rd), 0.0);
      col = (l * g + 0.16 * g * g * g * dot(l, vec3(0.4))) * on;
    } else {
      vec3 L = vec3(0.0, 0.9, 0.0) - p; float l2 = dot(L, L);
      float dif = max(dot(n, normalize(L)), 0.0) / (0.35 + l2 * 0.30);
      float rim = pow(1.0 - max(dot(n, -rd), 0.0), 2.5);
      col = vec3(0.050, 0.070, 0.095) * (0.5 + 0.6 * max(dot(n, normalize(vec3(-0.4, 0.7, 0.3))), 0.0)) + vec3(0.07, 0.10, 0.14) * rim;
      col += lamp * dif * 0.75;
      if (p.y < 0.32 && length(p.xz) < 0.8) col += vec3(0.80, 0.82, 0.80) * led * 0.30 * ss(0.3, -0.05, p.y);
      col *= first && LOGO_JOIN > 0.0 && uIntro == 0 && (length(p.xz) > 1.25 || p.y > 2.7) ? gBack : open;     // bracket and pole come with the place
    }
  } else if (open > 0.0){
    vec3 spill = lamp * 0.35 * exp(-dot(w, w) * 0.07); int n = min(c.i + 1, N - 1);
    float mk = first ? 0.0 : uRain > 0 && c.i < N - 1 ? gBack : c.b;
    bool two = uRain > 0 && !first;                              // the old place stays with its own camera
    if (mk < 1.0) col += plate(c.i, uv + vec2(0.0, first ? 0.0 : 2.0 * rn.y), camera(t, two ? 0.0 : -1.0), t, spill) * (1.0 - mk) * (first ? 1.0 - 0.8 * rn.z : 1.0);
    if (mk > 0.0) col += plate(n, uv, camera(t, two ? 1.0 : -1.0), t, spill) * mk * (1.0 - 0.8 * rn.z);
    col *= first ? gBack : open;
  }
  // glow in the damp air
  float g0 = length(w * vec2(1.0, 0.85)), g1 = length(w + vec2(0.0, 0.95 * cos(c.el)));
  col += lamp * (0.17 * exp(-g0 * 0.95));
  col += vec3(0.90, 0.95, 1.0) * led * 0.17 * exp(-g1 * 2.2);
  float bl = hit ? 0.0 : black(floor(vec2(gl_FragCoord.x / 2.0, uGrid.y - gl_FragCoord.y / 4.0)), t, first ? 91.0 : float(c.i) * 7.0);
  col *= 1.0 - bl; rn.z *= 1.0 - bl;
  if (rn.z + rn.w > 0.0){                                       // the rain is lit by the lantern
    vec3 l = lampAt(c, t, 0.5, 0.0) + vec3(0.03, 0.07, 0.05); l /= max(l.r, max(l.g, l.b));
    if (first) l = mix(LOGO_LIGHT, l, ss(0.0, 0.25, firstRain(t)));
    float a = hit ? (m > 1.5 ? 0.25 : 0.6) : 1.0;
    if (hit && m > 1.5) col *= 1.0 - 0.6 * rn.z;                 // it runs over the glass, too
    col += (l * rn.z * 0.62 + mix(l, vec3(1.0), 0.6) * rn.w * 0.55) * a * (first ? 1.0 : open); gRain = max(gRain, max(rn.z, rn.w));
  }
  return col;
}

void main(){
  vec2 cell = vec2(gl_FragCoord.x / 2.0, uGrid.y - gl_FragCoord.y / 4.0), ci = floor(cell);
  setup();
  float t = cycleT();
  vec3 col = vec3(0.0);
  vec2 sp = spotPos(t);
  float l = length((cell - sp) * vec2(1.0, 2.0)) / uGrid.x;
  float fp = firstRain(t); bool first = fp > 0.0 && fp < 1.0;
  bool early = first && LOGO_JOIN > 0.0 && uIntro == 0;     // the logo has a lantern: the one of the first place opens in it, the rest when the logo is gone
  vec4 rn = first && uIntro == 1 ? rainAt(ci, fp, 91.0, t, camera(T_LAND)) : vec4(0.0);
  // the spot itself: flies off the logo and becomes the light inside the lantern
  float fly = ss(T_FLY - 0.3, T_FLY + 0.9, t) * (1.0 - ss(T_LAND - 0.5, T_LAND + 0.9, t));
  float back = ss(T_BACK - 0.2, T_BACK + 2.4, t) * (1.0 - ss(T_LEN - 2.2, T_LEN - 0.3, t));
  if (uIntro != 1 && t < T_BACK) fly = ss(0.2, 1.6, t) * mix(1.0, 0.42, ss(1.6, 4.0, t) * (1.0 - ss(T_FLY - 3.0, T_FLY + 0.3, t))) * (1.0 - ss(T_LAND - 0.5, T_LAND + 0.9, t));
  if (uIntro == 0 && LOGO_JOIN > 0.0 && t < T_BACK) fly = ss(0.2, 1.6, t) * mix(mix(1.0, 0.80, ss(1.6, 4.0, t)), 1.15, ss(T_FLY, T_FLY + 1.5, t)) * (1.0 - ss(T_LAND - 0.5, T_LAND + 0.9, t));
  if (uIntro == 2 && t < T_BACK) fly = logoLit(t) * (1.0 - ss(T_LAND - 0.5, T_LAND + 0.9, t));
  float e = t - T_BACK; bool over = LOGO_OUTRO > 0.0 && e > 0.0;                                      // the light runs along the logo at the end
  float home = LOGO_STAY > 0.0 ? ss(T_LEN - 3.2 - LOGO_STAY, T_LEN - 2.0 - LOGO_STAY, t) : 0.0;           // it has come into the lantern of the logo and goes out there
  if (over) back *= mix(mix(1.0, 0.50, ss(4.6, 6.6, e)), 0.85, home);
  float birth = uIntro == 1 && t < 5.6 ? ss(0.25, 1.5, t) * (1.0 - ss(2.4, 5.4, t)) : 0.0;          // out of the dark: the light that becomes the logo
  Cam cm = riding(camera(t), t); vec2 uv = (cell - uGrid * 0.5) * vec2(1.0, -2.0) / uGrid.y;
  if (birth > 0.0){
    float q = l / mix(0.006, 0.070, ss(0.2, 3.2, t));
    col += LOGO_LIGHT * (exp(-q * q * 1.3) + 0.16 * exp(-q * 0.9)) * birth;
  }
  if (fly + back > 0.0){
    float k = ss(T_FLY, T_LAND - 0.4, t);
    vec3 tint = t < T_BACK ? mix(LOGO_LIGHT, lampAt(cm, T_LAND, 0.5, 0.0), k * k) : mix(LOGO_LAST, LOGO_LIGHT, ss(T_BACK + 1.0, T_LEN - 2.0, t));
    float lamp = cm.s * uGrid.y / uGrid.x * 0.5;                  // lantern unit in the same measure as l
    float rad = t < T_BACK ? mix(uIntro == 2 ? mix(0.006, 0.042, ss(T_FLY - 1.9, T_FLY - 0.3, t)) : uIntro == 0 ? mix(0.006, mix(0.062, 0.034, LOGO_JOIN * ss(2.6, 5.0, t)), ss(0.1, 2.8, t)) : 0.062, lamp * 0.95, k) : mix(lamp * 0.85, 0.020, ss(T_BACK, T_LEN - 1.0, t));
    if (over){ rad = mix(mix(lamp * 0.85, 0.022, ss(0.0, 4.0, e)), mix(0.055, 0.034, home), ss(4.0, 7.0, e)) * mix(1.0, 0.35, ss(T_LEN - 2.4, T_LEN - 0.3, t)); tint = mix(LOGO_LAST, LOGO_LIGHT, ss(1.0, 4.0, e)); }
    float q = l / rad;
    col += tint * (exp(-q * q * 1.3) * 1.0 + 0.16 * exp(-q * 0.9)) * (fly + back);
  }
  if (fp > 0.0 && t < T_BACK + 4.5){
    float far = length(uv + cm.off);                             // the light opens the place around the lantern
    float open = 1.0;
    if (first && uIntro == 1) open = rn.x;                       // the rain opens the first place
    if (first && uIntro != 1){                                   // or the light: the lantern, then softly everything around it
      open = ss(0.0, 1.0, (t - T_FLY - 0.3) / 1.7 - max(far - cm.s, 0.0)); gBack = ss(0.0, 1.0, (t - T_FLY - 1.1) / 3.6 - max(far - 0.2, 0.0) * 0.50);
      if (early){
        float rest = t - T_FLY - 2.2, body = 1.0 - ss(1.25, 1.5, far / cm.s);
        gBack = ss(0.0, 1.0, (rest - 0.9 * far - 0.5 * noise(ci * vec2(0.035, 0.07) + 3.0) - 1.1 * hash(ci + 5.0)) / 1.2);      // character by character, away from the lantern
        open = max(max(body * ss(0.3, 1.9, t - T_FLY), gBack), 0.0001);
      }
    }
    if (t > T_BACK - 5.0) open = ss(0.0, 1.0, 1.0 + (T_BACK - 1.6 - t) / 2.6 + (1.6 - far) * 0.55);
    if (!first && uRain > 0 && cm.i < N - 1) 
      rn = rainAt(ci, clamp((cm.x - 0.17) / 0.72, 0.0, 1.0), float(cm.i) * 7.0, t, camera(mix(MID[cm.i], MID[cm.i + 1], 0.24), 0.0));
    col += scene(uv, rn, first, t, open);
  }
  frag = vec4(clamp(col, 0.0, 1.0), gRain);
}
