// ---- shared timeline (seconds inside one cycle) ----
uniform float uTime;     // seconds since start
uniform vec2  uGrid;     // screen size in character cells
uniform vec2  uRes;      // screen size in pixels
uniform vec2  uCell;     // cell size in pixels

const int   N = 14;           // places
const float T_TURN = 5.4;     // ... and starts to turn
const float FLY = 10.3;       // the spot of light leaves the logo
const float LAND = 13.0;      // ... and is the lantern now
const float SOON = 2.7;       // with the first opening (uIntro 0) both come that much sooner
#define T_FLY (uIntro == 0 ? FLY - SOON : FLY)
#define T_LAND (uIntro == 0 ? LAND - SOON : LAND)
uniform int   uRain;          // transition: 1 characters rain down, 2 the same with black gaps, 0 cross dissolve
uniform float uBlack;         // share of black characters in the second kind of rain
uniform int   uIntro;         // logo: 0 a light runs over it and becomes the lantern, 1 we fly into it, 2 it appears in random order, then the light goes on in its own lantern (LOGO_JOIN)
uniform int   uOrder[14];     // which place is shown first, second, ...
// These depend on the order of the places, see setup()
float MID[14];                // moment when the camera stands exactly where the photo was taken
float T_BACK;                 // the lantern is a spot of light again
float T_LEN;
const float LOGO_OUTRO = 5.0;  // seconds added at the end: the light runs along the logo once more (build.py, brands)

float cycleT(){ return mod(uTime, T_LEN); }
float ss(float a, float b, float x){ return smoothstep(a, b, x); }
float hash(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p){
  vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

// ---- cameras recovered from the photos (tools/fit.py) ----
// azimuth, elevation, roll in degrees; camera distance in lantern units
const vec4 POSE[14] = vec4[14](  // 6606, 8147, 8266, 8226, 6751, 8221, 7706, 6720, 6821, 6947, 8102, 6791, 8190, 8158
  vec4(229.8, -20.7, -0.0, 23.7), vec4(287.3, -20.1, 1.3, 16.7), vec4(224.6, -14.9, 1.1, 28.2), vec4(187.9, -25.8, -0.7, 16.8),
  vec4(177.6, -16.7, 0.2, 17.3), vec4(126.5, -19.9, 0.8, 26.6), vec4(86.8, -10.0, -1.3, 14.9), vec4(68.9, -12.8, -0.9, 16.4),
  vec4(52.6, -35.5, 2.3, 16.9), vec4(36.8, -51.3, 1.5, 15.1), vec4(60.4, -36.1, -0.6, 17.5), vec4(77.8, -13.2, 0.6, 16.7),
  vec4(183.4, -16.5, -1.6, 17.7), vec4(210.2, -10.7, -0.9, 15.7));
// lantern in the photo: x, y, pixels per unit (photo is 2400 x 1600)
const vec3 LAMP[14] = vec3[14](  // same order
  vec3(890.9, 658.2, 172.8), vec3(1060.5, 907.9, 160.2), vec3(1191.5, 767.7, 162.8), vec3(1170.5, 760.6, 202.6),
  vec3(1189.6, 702.3, 181.8), vec3(1037.3, 734.8, 152.4), vec3(1540.7, 605.1, 90.3), vec3(1339.5, 863.3, 152.0),
  vec3(938.9, 948.9, 203.9), vec3(1113.1, 924.9, 175.0), vec3(1394.5, 709.4, 268.8), vec3(1170.8, 817.3, 170.9),
  vec3(1197.0, 773.5, 206.2), vec3(1086.9, 871.7, 170.9));
// framing: centre x, y and half height in photo pixels
const vec3 VIEW[14] = vec3[14](  // same order
  vec3(1120, 650, 470), vec3(1270, 840, 600), vec3(1250, 740, 540), vec3(1200, 740, 560),
  vec3(1240, 720, 470), vec3(1180, 730, 520), vec3(1225, 830, 620), vec3(1090, 720, 570),
  vec3(1120, 890, 560), vec3(1190, 880, 500), vec3(1180, 690, 625), vec3(1230, 810, 520),
  vec3(1250, 720, 570), vec3(1200, 810, 560));

float TURN[14];               // direction and speed of the orbit at every stop, degrees per second
void setup(){                 // a longer way around the lantern takes more time (the same formula is in template.html)
  MID[0] = 23.5; float before = 0.0;
  for (int i = 0; i < N; i++){
    float v = before;
    if (i < N - 1){
      float d = POSE[uOrder[i + 1]].x - POSE[uOrder[i]].x, len = max(17.0, 16.0 + 0.07 * abs(d));
      MID[i + 1] = MID[i] + len; v = d / len;
    }
    // never faster than the way to the neighbours, so that the camera does not run ahead and return
    float dir = i == 0 ? sign(v) : sign(before), m = i == 0 ? abs(v) : min(abs(v), abs(before));
    TURN[i] = dir * clamp(m, 0.45, 1.25); before = v;
  }
  T_BACK = MID[N - 1] + 5.0; T_LEN = T_BACK + 9.0 + LOGO_OUTRO;
}

struct Cam { float az, el, roll, dist; vec2 off; float s; int i; float k, b, x; };  // i: number of the stop, k: camera blend, b: picture blend, x: way to the next stop

float viewH(int i){ float a = uRes.x / uRes.y; return VIEW[i].z * min(1.0, 1.7778 / a); }
float tall(){ return min(1.0, uRes.x / uRes.y / 1.2); }              // upright screens: the lantern moves to the middle
float push(float d){ return 1.0 - 0.0065 * clamp(d, -20.0, 20.0); }     // slow push in
Cam camera(float t, float side){          // side: 0 the photo we leave, 1 the next one, -1 something in between

  int i = 0; for (int j = 1; j < N; j++) if (t > MID[j]) i = j;
  int n = min(i + 1, N - 1), a = uOrder[i], b = uOrder[n];
  float x = n > i ? clamp((t - MID[i]) / (MID[n] - MID[i]), 0.0, 1.0) : 0.0;
  float k = ss(0.22, 0.78, x); k = mix(k, k * k * (3.0 - 2.0 * k), 0.25);
  float da = t - MID[i], db = t - MID[n];
  vec4 A = POSE[a] + vec4(TURN[i] * da, -1.05 * sin(da * 0.21), 0, 0), B = POSE[b] + vec4(TURN[n] * db, -1.05 * sin(db * 0.21), 0, 0);
  vec4 p = mix(A, B, side < 0.0 ? k : side);
  float ha = viewH(a) * push(da), hb = viewH(b) * push(db);
  vec2 oa = vec2(VIEW[a].x - LAMP[a].x, LAMP[a].y - VIEW[a].y) / ha, ob = vec2(VIEW[b].x - LAMP[b].x, LAMP[b].y - VIEW[b].y) / hb;
  oa.x *= tall(); ob.x *= tall();
  float u = max(T_LAND + 4.6 - t, 0.0); p.x -= (uIntro != 1 ? 0.35 : 1.9) * u * u;      // the lantern takes over the turn of the logo
  Cam c; c.az = radians(p.x); c.el = radians(p.y); c.roll = radians(p.z); c.dist = p.w;
  c.off = mix(oa, ob, k); c.s = exp(mix(log(LAMP[a].z / ha), log(LAMP[b].z / hb), k));
  c.i = i; c.k = k; c.x = x; c.b = side < 0.0 ? ss(0.32, 0.68, x) : side;
  return c;
}
Cam camera(float t){ return camera(t, -1.0); }
vec2 lampCell(Cam c){ return uGrid * 0.5 + vec2(-c.off.x, c.off.y * 0.5) * uGrid.y * vec2(1.0, 1.0); }
// ---- logo and the spot of light, in cells ----
const float LOGO_ASPECT = 190.0 / 136.0;
// these belong to the logo, build.py puts in others for another one
const vec3 LOGO_INK = vec3(1.06, 1.18, 1.38);     // colour of its characters
const vec3 LOGO_LIGHT = vec3(1.0, 0.82, 0.52);    // the spot of light before the first lantern and after the last one
const vec3 LOGO_LAST = vec3(1.0, 0.98, 0.92);     // the last lantern while it shrinks to that spot
const float LOGO_HAZE = 0.0;                      // soft glow behind the characters, 0: pure black
const vec2 LOGO_AIM = vec2(0.31, 0.712);          // the place we fly into, 0..1
const vec2 LOGO_RUN = vec2(0.08, 0.22);           // height at which the light crosses the left and the right part, sheet heights below the middle
const vec4 LOGO_END = vec4(0.45, 0.24, -0.19, 0.212);   // the last run of the light, from .xy to .zw: x in sheet widths, y in sheet heights from the middle
const float LOGO_JOIN = 1.0;                      // 1: at LOGO_AIM the logo has a lantern of its own, the light returns to it and it becomes the first lantern
const float LOGO_FULL = 1.58;                     // ... size of the logo when both lanterns are equally large
const float LOGO_LOW = 0.045;                     // ... it starts that much below the middle, screen heights
const float LOGO_STAY = 2.0;                      // at the end the light stays that long at the last point of its way, seconds
float logoWay(float t){ return clamp((t - T_TURN) / (T_LAND - 0.2 - T_TURN), 0.0, 1.0); }   // 0 facing us .. 1 inside the letters
float logoRide(float t){ return clamp((t - 0.8) / (T_LAND - 1.0), 0.0, 1.0); }                                            // one movement from the first character to the lantern
float logoTurn(float t){ return uIntro != 1 || t > T_LAND + 2.0 ? 0.0 : radians(62.0) * pow(logoRide(t), 2.3); }   // counter-clockwise seen from above
float firstRain(float t){ return clamp((t - T_FLY) / 8.0, 0.0, 1.0); }     // the first place appears: lantern, then the rest
float logoFrom(){ return uIntro == 0 ? 0.70 : 0.62; }                       // size at the start
float logoEase(float t){ float v = pow(clamp((t - 0.6) / ((uIntro == 0 ? T_FLY + 3.8 : T_LAND - 0.6) - 0.6), 0.0, 1.0), 1.2); return v * v * (3.0 - 2.0 * v); }     // one soft movement, without a stop on the way
float logoSize(float t){ if (LOGO_OUTRO > 0.0 && t > T_BACK) return 0.90 + 0.007 * (t - T_BACK); float v = logoRide(t); 
  if (LOGO_JOIN > 0.0 && uIntro != 1) return logoFrom() * exp(log(LOGO_FULL / logoFrom()) * logoEase(t));
  if (uIntro != 1) return 0.82 * exp(0.42 * v); return 0.58 * exp(3.3 * (0.25 * v + 0.75 * v * v * v)); }              // comes nearer all the time, faster and faster
// the light over the logo: born on the side of the lantern, runs to the other end, comes back and is the lantern
float lampSide(){ return LOGO_JOIN > 0.0 ? 1.0 : lampCell(camera(T_LAND)).x > uGrid.x * 0.5 ? 1.0 : -1.0; }
// middle of the logo. With a lantern of its own it goes the straight way to the place where that is the first lantern: every character moves on a straight line
vec2 logoMid(float t){
  if (LOGO_JOIN <= 0.0 || uIntro == 1 || t > T_LAND + 2.0) return uGrid * 0.5;
  float w = min(uGrid.x * 0.80, uGrid.y * 1.5 * LOGO_ASPECT) * LOGO_FULL, p = (logoSize(t) - logoFrom()) / (LOGO_FULL - logoFrom());
  return mix(uGrid * vec2(0.5, 0.5 + LOGO_LOW), lampCell(camera(t)) - w * (LOGO_AIM - 0.5) * vec2(1.0, 0.5 / LOGO_ASPECT), p);
}
float logoLit(float t){ return uIntro == 2 && t < T_BACK ? ss(T_FLY - 1.9, T_FLY - 0.7, t) : 1.0; }     // the light in the lantern of the logo goes on
// the first lantern opens inside the one of the logo and goes with it to its place
Cam riding(Cam c, float t){
  if (LOGO_JOIN <= 0.0 || uIntro != 0 || t > T_FLY + 3.8) return c;
  float k = logoSize(t); vec2 at = logoMid(t) + min(uGrid.x * 0.80, uGrid.y * 1.5 * LOGO_ASPECT) * k * (LOGO_AIM - 0.5) * vec2(1.0, 0.5 / LOGO_ASPECT) - uGrid * 0.5;
  c.off = vec2(-at.x, 2.0 * at.y) / uGrid.y; c.s *= k / LOGO_FULL; return c;
}
vec2 lightPos(float t){
  float w = min(uGrid.x * 0.80, uGrid.y * 1.5 * LOGO_ASPECT) * logoSize(t), x = lampSide() * mix(0.36, -0.50, ss(0.2, 6.6, t)), y = mix(LOGO_RUN.x, LOGO_RUN.y, ss(-0.28, 0.02, x));
  vec2 b = lampCell(camera(t)), mid = logoMid(t);
  if (LOGO_JOIN > 0.0){                                 // over the name into the lantern of the logo; there it drifts until the first lantern opens
    if (t > T_LAND + (uIntro == 0 ? 1.1 : 0.0)) return b;
    float in1 = uIntro == 2 ? 1.0 : ss(0.4, 4.8, t); vec2 from = vec2(0.36, mix(0.25, 0.20, in1)), to = LOGO_AIM - 0.5, drift = vec2(0.024 * sin(t * 1.15 + 0.6), 0.036 * sin(t * 0.83 + 2.0)) * in1 * (1.0 - ss(T_FLY, T_FLY + 1.6, t));
    if (uIntro == 2) drift = vec2(0.0);
    return mid + w * (mix(from, to, in1) + drift) * vec2(1.0, 0.5 / LOGO_ASPECT);
  }
  vec2 a = mid + w * vec2(x, (y + 0.05 * sin(t * 1.05 - 0.6)) / LOGO_ASPECT * 0.5);
  return mix(a, b, ss(6.0, T_LAND - 1.6, t));
}
// the end: the light arrives at the first letter (or the flame) of the logo, runs along the name and goes out behind the last letter
vec2 lastPos(float t){
  float e = t - T_BACK, run = 6.4 * abs(LOGO_END.z - LOGO_END.x) / 0.86, stop = T_LEN - 2.0 - LOGO_STAY, q = ss(stop - run, stop, t);                 // as fast as at the beginning, see lightPos()
  float x = mix(LOGO_END.x, LOGO_END.z, q);
  float w = min(uGrid.x * 0.80, uGrid.y * 1.5 * LOGO_ASPECT) * logoSize(t), y = mix(LOGO_END.y, LOGO_END.w, LOGO_END.z > LOGO_END.x ? ss(LOGO_END.x, LOGO_END.x + 0.14, x) : q);
  return mix(lampCell(camera(t)), uGrid * 0.5 + w * vec2(x, (y + 0.02 * sin(t * 1.3)) / LOGO_ASPECT * 0.5), ss(1.8, 5.4, e));
}
vec2 spotPos(float t){
  if (LOGO_OUTRO > 0.0 && t > T_BACK) return lastPos(t);
  if (uIntro != 1 && t < T_BACK) return lightPos(t);
  float w = uGrid.x * 0.37 * min(logoSize(t), 1.0) * cos(logoTurn(t));
  vec2 a = uGrid * 0.5 + vec2(-cos((t - 5.0) * 0.80) * w, uGrid.y * (0.06 + 0.07 * sin(t * 0.9)));
  vec2 m = uGrid * 0.5;                                        // the light is born beside the middle and drifts across it, as at the end
  a = t > T_BACK ? m : mix(m + uGrid * vec2(0.085, -0.06) * (1.0 - ss(0.0, 3.4, t)) + vec2(0.0, uGrid.y * 0.02 * sin(t * 1.3)), a, ss(1.6, 5.2, t));
  Cam c = camera(t); vec2 b = lampCell(c);
  float k = t > T_BACK ? 1.0 - ss(T_BACK + 2.5, T_LEN - 1.5, t) : ss(T_FLY, T_LAND - 0.4, t);
  return mix(a, b, k) - vec2(0.0, sin(k * 3.14159) * uGrid.y * 0.05);
}
// ---------------- rain of characters: starts at the lantern and spreads over the picture in random order ----------------
// x: 1 where the next picture is already open, y: how far the old character has slid down (screen heights),
// z: glowing characters, w: the white head of a stream
// p: progress 0..1, k: any number, different for every transition
// src: cell of the lantern, rad: its size in screen heights; the lantern is replaced first, the rest follows slowly
float gWait = 0.0, gP = 0.0;                                    // when this cell opens, progress
float gBack = 0.0;                                              // 1 where the place behind the lantern is open, too
vec4 rain(vec2 ci, float p, float k, float t, vec2 src, float rad){
  gP = p; gBack = p; if (p <= 0.0 || p >= 1.0) return vec4(p, 0.0, 0.0, 0.0);
  gBack = 0.0; float y = (ci.y + 0.5) / uGrid.y, px = 1.0 / uGrid.y, shift = hash(vec2(ci.x, k + 3.0)), open = 0.0, slide = 0.0, glow = 0.0, head = 0.0;
  vec2 m = vec2(0.5 * px, px); float far = length(max(src, uGrid - src) * m), r = length((ci - src) * m);
  float edge = (hash(ci + k) - 0.5) * 0.035, gate = 0.0, wait = 0.0;   // gate: not before this moment, whatever falls from above
  {
    wait = 0.27 + 0.25 * max(r - rad, 0.0) / far + 0.12 * hash(ci + k + 0.5) + 0.10 * noise(ci * vec2(0.06, 0.12) + k);
    gWait = wait; gate = ss(rad * 0.6, rad * 1.6, r) * wait;
  }
  for (int j = 0; j < 6; j++){                                  // a column is made of streams, each starts at its own time
    float top = (float(j) - shift) * 0.2; if (top > y) break;
    vec2 at = vec2(ci.x, max(top + 0.05, 0.0) * uGrid.y);
    float h = hash(vec2(ci.x + float(j) * 257.0, k + 1.0)), n = noise(at * vec2(0.05, 0.1) + k), z = length((at - src) * m), s;
    s = mix(0.02 + 0.15 * h, 0.25 + 0.27 * max(z - rad, 0.0) / far + 0.16 * h + 0.16 * (n - 0.35), ss(rad * 0.6, rad * 1.6, z));
    float a = p - max(s, 0.01); if (a <= 0.0) continue;
    float d = top + 0.9 * pow(a / 0.30, 1.35) - y - edge; bool own = p >= gate;
    if (d > 0.0){ if (own){ open = 1.0; if (p >= wait) gBack = 1.0; } float w = own ? 1.0 : 0.45; glow = max(glow, w * exp(-d * 7.0)); head = max(head, w * step(d, 1.6 * px)); }
    else if (own) slide = max(slide, min(y - top + d, 0.25) * exp(d * 7.0));
  }
  float here = ss(0.0, 0.10, p - (0.10 + 0.55 * r / far));
  for (int j = 0; j < 2; j++){                                  // single drops
    vec2 h = vec2(ci.x + float(j) * 511.0, k + 9.0); if (hash(h) > 0.42) continue;
    float d = fract(hash(h + 5.0) + t * mix(0.16, 0.34, hash(h + 8.0))) * 1.5 - y;
    if (d > 0.0){ glow = max(glow, 0.75 * exp(-d * 9.0) * here); head = max(head, step(d, px) * here); }
  }
  float end = 1.0 - ss(0.88, 1.0, p);
  return vec4(open, slide, glow * end, head * end);
}
// second kind of rain: while a place appears, a share of its characters is black; the gaps fall, too
float black(vec2 ci, float t, float k){
  if (uRain != 2 || gP <= 0.0 || gP >= 1.0) return 0.0;
  float len = 3.0 + floor(7.0 * hash(vec2(ci.x, k + 21.0))), v = uGrid.y * mix(0.05, 0.16, hash(vec2(ci.x, k + 22.0)));
  float h = hash(vec2(ci.x + 0.37, floor((ci.y - t * v) / len + 512.0)));
  return step(h, uBlack * ss(gWait - 0.10, gWait + 0.02, gP) * (1.0 - ss(0.72, 1.0, gP)));
}
vec4 rainAt(vec2 ci, float p, float k, float t, Cam from){ return rain(ci, p, k, t, lampCell(from), from.s * 0.80); }
