// Pass 3: prints the characters, the zoom of the word, the glow.
uniform sampler2D uScene;
uniform sampler2D uCells;
uniform sampler2D uLogo;
uniform sampler2D uAtlas;    // 16 x 6 characters
uniform sampler2D uGlyphs;   // the logo as 190 x 42 characters, r: number, g: how much of the cell is filled
out vec4 frag;

vec3 soft(vec2 uv, float lod){                       // smooth lookup in a small mip level
  vec2 s = vec2(textureSize(uScene, int(lod))); vec2 o = 0.5 / s;
  return 0.25 * (textureLod(uScene, uv + o, lod).rgb + textureLod(uScene, uv - o, lod).rgb
       + textureLod(uScene, uv + vec2(o.x, -o.y), lod).rgb + textureLod(uScene, uv + vec2(-o.x, o.y), lod).rgb);
}

float letter(float id, vec2 f, float cellPx){          // f: place inside the character 0..1
  vec2 inset = vec2(0.5 / 40.0, 0.5 / 80.0);
  float g = textureLod(uAtlas, (vec2(mod(id, 16.0), floor(id / 16.0)) + clamp(f, inset, 1.0 - inset)) / (vec2(textureSize(uAtlas, 0)) / vec2(40.0, 80.0)), max(clamp(log2(80.0 / cellPx), 0.0, 3.0) - 0.35, 0.0)).r;
  return cellPx > 80.0 ? clamp((g - 0.45) * cellPx / 80.0 + 0.45, 0.0, 1.0) : g;   // sharp in close-up
}

// Every character of the logo hangs in space on its own. The camera turns around them, comes closer and flies through.
const vec2 GRID = vec2(190.0, 68.0);
const int LAYERS = 9;
// how far the light has uncovered this place of the logo. at, light: places on the sheet, widths from its middle; h: any number 0..1
float shown(vec2 at, vec2 light, float t, float h){
  if (uIntro == 2){                                      // all over the sheet, one by one; the lantern goes last
    float on = 0.4 + (T_FLY - 3.6) * pow(h, 0.8), off = T_FLY - 0.7 + 1.3 * hash(at * 91.0 + 3.1);
    float held = (1.0 - ss(0.19, 0.24, length((at - light) * vec2(1.7, 1.0)))) * (1.0 - ss(-0.35, 0.35, t - T_LAND + 0.3 - 0.5 * h));
    return ss(on, on + 0.9, t) * max(1.0 - ss(off, off + 0.6, t), held);
  }
  float d = length(at - light), behind = (at.x - light.x) * lampSide(), r = mix(0.03, 0.15, ss(0.5, 3.0, t));
  float grow = max(t - 0.9, 0.0) * (0.20 + 0.05 * LOGO_JOIN), m = max(exp(-d * d / (r * r)), ss(-0.02, 0.20, behind) * (1.0 - ss(grow - 0.12, grow, d)));     // first way: stays behind the light
  if (LOGO_JOIN > 0.0){ float g = max(t - 3.7, 0.0) * 0.32; m = max(m, 1.0 - ss(g - 0.14, g, d)); }                                              // from the lantern it uncovers the rest
  float edge = mix(1.10, 0.0, LOGO_JOIN > 0.0 ? ss(7.6, T_LAND - 0.2, t) : ss(6.4, T_LAND - 0.9, t));                                          // way back: goes out from the edges
  float gone = ss(edge, edge * 1.25 + 0.03, d + 0.18 * edge * (h - 0.5));
  if (LOGO_JOIN > 0.0) gone *= 1.0 - (1.0 - ss(0.19, 0.24, length((at - light) * vec2(1.7, 1.0)))) * (1.0 - ss(-0.35, 0.35, t - T_LAND + 0.3 - 0.5 * h));   // ... but the lantern of the logo stays until the first one is there
  return ss(-0.10, 0.10, m - 0.12 - 0.74 * h) * (1.0 - gone);
}
// at the end only the characters under the light can be seen. d: way to the light, sheet widths
float onlyLit(vec2 d, float t, float h){
  float e = t - T_BACK, m = exp(-dot(d, d) / 0.0205) * ss(3.4, 5.4, e) * (1.0 - ss(T_LEN - 3.0, T_LEN - 0.8, t));
  if (LOGO_STAY > 0.0) m = max(m, (1.0 - ss(0.18, 0.25, length(d * vec2(1.7, 1.0)))) * ss(T_LEN - 3.2 - LOGO_STAY, T_LEN - 2.0 - LOGO_STAY, t) * (1.0 - ss(T_LEN - 3.2, T_LEN - 1.0, t)));     // the whole lantern while the light is in it
  return ss(0.0, 0.34, m - 0.08 - 0.34 * h);
}
vec4 logo(vec2 px, float t){                           // rgb, a: how much it hides what is behind
  bool last = LOGO_OUTRO > 0.0 && t > T_BACK, light = uIntro != 1 || last; float u = light ? 0.0 : logoWay(t), a = logoTurn(t), C = cos(a), S = sin(a);
  float F = exp(mix(log(2.4), log(0.62), ss(0.0, 0.75, u))), D = F / logoSize(t);   // lens, distance
  float w = min(uRes.x * 0.80, uRes.y * 1.5 * LOGO_ASPECT * uCell.x / uCell.y);
  // we fly towards the place where the lantern lights up: it stays the centre of the whole movement
  vec2 lamp = lampCell(camera(t)); vec2 mid = last || uIntro == 1 || LOGO_JOIN <= 0.0 ? uRes * 0.5 : logoMid(t) * uCell, p = (px - mix(mid, lamp * uCell, ss(0.0, 0.8, u))) / w, aim = mix(vec2(0.5), LOGO_AIM, ss(0.05, 0.7, u));
  float spread = 0.05 * pow(u, 2.5);
  float l = length((px / uCell - spotPos(t)) * vec2(1.0, 2.0)) / uGrid.x, lit0 = logoLit(t), spot = exp(-l * l / 0.0055) * lit0;
  // near the lantern the big characters break up into the small ones of the picture, which are the lantern already
  vec2 cell = px / uCell, ci = floor(cell); float r = length((cell - lamp) * vec2(0.5, 1.0)) / uGrid.y, h = hash(ci + 7.7);
  float melt = t - T_FLY - 0.2 - 1.6 * LOGO_JOIN * float(uIntro != 1) - 2.6 * r, small = ss(0.0, 1.1, melt), keep = 1.0 - ss(h * 1.5, h * 1.5 + 0.7, melt - 0.6);
  if (last){ small = 0.0; keep = 1.0; }
  if (small > 0.0) keep *= mix(1.0, letter(1.0 + floor(hash(ci + floor(t * 5.0 + h * 9.0) * 1.7) * 93.0), cell - ci, uCell.y), small);
  vec3 near = vec3(0.0); float lit = 0.0;
  if (t > T_FLY - 0.3 && !last){
    near = soft(vec2(px.x, uRes.y - px.y) / uRes, 4.0); lit = max(near.r, max(near.g, near.b)); near /= max(lit, 0.001);
    lit = ss(0.02, 0.30, lit) * ss(T_FLY - 0.3, T_FLY + 1.0, t);
  }
  vec2 seed = (spotPos(t) * uCell - mid) / w, whole = p, sun = seed * D / F; vec3 col = vec3(0.0); float hide = 0.0;
  for (int j = LAYERS - 1; j >= 0; j--){               // near to far
    float e = spread * (float(j) / float(LAYERS - 1) * 2.0 - 1.0);
    // the characters leave the moving light layer by layer and fly to their places
    float start = light ? -9.0 : 1.2 + 0.2 * float(j), way = clamp((t - start) / 3.6, 0.0, 1.0), out1 = max(1.0 - pow(1.0 - way, 2.4), 0.004); if (t < start) continue;
    vec2 p = (whole - seed * (1.0 - out1)) / out1; float den = F * C - p.x * S; if (den < 0.0005) continue;
    float x = (p.x * (D - e * C) - F * e * S) / den, depth = D + x * S - e * C;
    if (depth < 0.002) continue;
    vec2 g = (aim + vec2(x, p.y * depth / F * LOGO_ASPECT)) * GRID;
    g += 0.22 * vec2(sin(g.y * 0.21 + t * 0.9 + float(j)), sin(g.x * 0.07 - t * 1.1 + float(j) * 0.7)) * ss(2.0, 5.0, t);   // the sheet breathes
    float cx = floor(g.x); if (cx < 0.0 || cx >= GRID.x) continue;
    // characters of one column and layer let go at the same moment
    float s = T_TURN + 0.5 + 7.6 * pow(hash(vec2(cx, float(j) + 3.0)), 0.42), q = (cx / GRID.x - aim.x) / 0.13;
    s = mix(s, T_LAND, 0.85 * exp(-q * q)); float fall = light ? 0.0 : max(t - s, 0.0);     // the letter we fly into holds longest
    g.y -= GRID.y * LOGO_ASPECT * 0.16 * exp(-0.33 * (s - T_TURN)) * fall * fall;
    vec2 c = vec2(cx, floor(g.y)); if (c.y < 0.0 || c.y >= GRID.y) continue;
    if (int(hash(c + 4.3) * float(LAYERS)) != j) continue;
    vec4 k = texelFetch(uGlyphs, ivec2(c), 0); if (k.r <= 0.0) continue;
    float age = t - start - 1.9 - 1.1 * hash(c + 1.7);              // < 0: still on its way
    float id = floor(k.r * 255.0 + 0.5), cellPx = F * w / (LOGO_ASPECT * GRID.y * depth) * out1;
    // it lives: every character trembles, now and then goes out and comes back as another one first
    float hc = hash(c + 9.1), turn1 = fract(t / (3.0 + 4.0 * hc) + hash(c + 2.6)), live = max(1.0 - ss(0.0, 0.04, turn1), ss(0.13, 0.19, turn1));
    float see = last ? onlyLit(((c + 0.5) / GRID - 0.5) * vec2(1.0, 1.0 / LOGO_ASPECT) - sun, t, hash(c + 5.5)) : light ? shown(((c + 0.5) / GRID - 0.5) * vec2(1.0, 1.0 / LOGO_ASPECT), sun, t, hash(c + 5.5)) : 1.0; if (see <= 0.0) continue;
    vec2 shake = 0.09 * vec2(sin(t * (1.1 + 1.7 * hc) + hc * 40.0), sin(t * (0.9 + 1.9 * hc) + hc * 70.0));
    if ((turn1 > 0.12 && turn1 < 0.23) || age < 0.6 || fall > 0.15 || see < 0.7) id = 1.0 + floor(hash(c + floor(t * (age < 0.6 ? 9.0 : 5.0))) * 93.0);
    float ink = letter(id, clamp(fract(g) + shake, 0.0, 1.0), cellPx) * live * see * ss(1.5, 5.0, cellPx) * (1.0 - ss(1.3, 2.4, fall)) * ss(0.004, 0.03, depth) * (last ? 1.0 : 1.0 - ss(T_LAND - 0.4, T_LAND + 0.7, t)) * keep;
    vec3 ch = LOGO_INK * mix(0.75, 1.0, k.g) * (0.82 + 0.30 * sin(t * (0.6 + hc) + hc * 60.0)) + LOGO_LIGHT * spot * 0.9 + vec3(0.45, 0.50, 0.58) * exp(-max(age, 0.0) * 2.2) * ss(-0.6, 0.0, age) + vec3(0.30, 0.28, 0.24) * ss(0.0, 0.3, fall);
    if (light) ch *= 0.68 + 0.50 * exp(-l * l / 0.030) * lit0 + 0.12 * (1.0 - lit0);
    ch = mix(LOGO_LIGHT * vec3(1.0, 0.976, 0.923), ch, ss(-1.3, 0.5, age));             // golden while they are still light
    ch = mix(ch, near * 1.1, lit * 0.85);                             // they take the colour of the lantern
    col += (1.0 - hide) * ink * min(ch, 1.0); hide += (1.0 - hide) * ink;
  }
  // soft glow around the letters
  float den = F * C - p.x * S; if (den < 0.0005) return vec4(col, hide);
  float x = p.x * D / den; vec2 v = aim + vec2(x, p.y * (D + x * S) / F * LOGO_ASPECT);
  if (LOGO_HAZE > 0.0 && v.x > 0.0 && v.x < 1.0 && v.y > 0.0 && v.y < 1.0)
    col += LOGO_HAZE * textureLod(uLogo, v, 5.0).r * (last ? onlyLit((v - 0.5) * vec2(1.0, 1.0 / LOGO_ASPECT) - sun, t, 0.5) : light ? shown((v - 0.5) * vec2(1.0, 1.0 / LOGO_ASPECT), sun, t, 0.5) : 1.0) * ss(3.4, 6.0, t) * (1.0 - ss(0.35, 0.75, u)) * (vec3(0.05, 0.06, 0.08) + LOGO_LIGHT * vec3(1.0, 0.915, 0.808) * spot * 0.22);
  return vec4(col, hide);
}

void main(){
  vec2 px = vec2(gl_FragCoord.x, uRes.y - gl_FragCoord.y);
  setup(); float t = cycleT();

  vec2 cell = px / uCell;

  vec3 col = vec3(0.0);
  vec2 ci = floor(cell);
  bool inside = ci.x >= 0.0 && ci.y >= 0.0 && ci.x < uGrid.x && ci.y < uGrid.y;
  float cellPx = uCell.y;
  if (inside){
    vec4 c = texelFetch(uCells, ivec2(ci.x, uGrid.y - 1.0 - ci.y), 0);
    float id = floor(c.a * 255.0 + 0.5);
    float g = letter(id, cell - ci, cellPx);
    col = c.rgb * g * 1.12 + c.rgb * c.rgb * 0.10;
    vec2 uv = vec2(cell.x / uGrid.x, 1.0 - cell.y / uGrid.y);
    col += soft(uv, 3.0) * 0.10 + soft(uv, 4.0) * 0.12 + soft(uv, 5.0) * 0.14;
  }
  if (t < T_LAND + 0.7 || (LOGO_OUTRO > 0.0 && t > T_BACK + 3.6)){ vec4 o = logo(px, t); col = col * (1.0 - o.a) + o.rgb; }
  frag = vec4(col, 1.0);
}
