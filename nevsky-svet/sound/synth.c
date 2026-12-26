// CANDELA ASCII - the music. No recordings: everything is computed here and follows the picture.
//   chord      every place has its own; the new one opens while the next lantern appears
//   beat       every way from place to place is divided into whole beats of about 0.85 s
//   light      the recorded light of the lantern opens the pads and plays the plucked notes
//   characters typing while the logo is written, a rush of air in the flight, falling notes in the rain
// One source for both hosts: compiled into the .scr, and to JavaScript for the browser (sound/build.sh).
// No libc: only the four functions at the end are called from outside.
#include "light.h"                 // LIGHT[512]: brightness of the recording, 5 per second
#ifdef __wasm__
#define API __attribute__((visibility("default")))
#else
#define API static
#endif
#define PLACES_ 14
#define BLOCK 64                   // events and slow changes are looked at this often
#define VOICES 40
#ifndef EARLY
#define EARLY 0                    // seconds by which the first lantern comes sooner (build.py, brands)
#endif
#ifndef SOON
#define SOON 0                     // ... and in the first opening of the logo even that much more
#endif
static const float T_TURN_ = 5.4f; static float T_FLY_ = 11.4f - EARLY, T_LAND_ = 14.1f - EARLY;             // as in common.glsl

// root, then five notes of the pad; 0 is the logo
static const unsigned char CHORD[PLACES_ + 1][6] = {
  {33, 52, 57, 59, 64, 69}, {41, 53, 57, 60, 64, 67}, {36, 52, 55, 60, 62, 67}, {33, 52, 57, 60, 64, 71}, {43, 50, 55, 59, 64, 69},
  {38, 53, 57, 60, 64, 69}, {34, 53, 58, 62, 64, 69}, {36, 52, 55, 60, 62, 67}, {41, 53, 57, 60, 64, 69}, {40, 50, 55, 59, 62, 67},
  {33, 52, 57, 60, 64, 71}, {38, 53, 57, 60, 65, 69}, {43, 50, 55, 60, 62, 69}, {36, 52, 55, 59, 62, 67}, {41, 53, 57, 60, 64, 67}};
static const float REC_[PLACES_][2] = {{30, 43.4f}, {83, 92}, {101.4f, 102.2f}, {0.5f, 5}, {16, 29}, {6.6f, 15.4f}, {88.6f, 100.4f}, // as in scene.glsl
  {61, 76}, {80, 91.6f}, {101.4f, 102.2f}, {27, 43}, {45, 60}, {101.4f, 102.2f}, {29, 42}};

// ---- small mathematics ----
#define TAB 4096
static float sine[TAB + 1], padDark[TAB + 1], padLight[TAB + 1];
static float look(const float *t, float p) { p *= TAB; int i = (int)p; float f = p - (float)i; i &= TAB - 1; return t[i] + (t[i + 1] - t[i]) * f; } // p: turns, >= 0
static float clampf(float x, float a, float b) { return x < a ? a : x > b ? b : x; }
static float smooth(float a, float b, float x) { x = clampf((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x); }
static float pow2(float x) { int n = (int)x; if (x < (float)n) n--; float f = (x - (float)n) * 0.693147f, r = 1 + f * (1 + f * (0.5f + f * (0.166667f + f * (0.041667f + f * 0.008333f)))); while (n > 0) { r *= 2; n--; } while (n < 0) { r *= 0.5f; n++; } return r; }
static float hertz(float note) { return 440 * pow2((note - 69) / 12); }
static unsigned seed = 1;
static float rnd(void) { seed = seed * 1664525u + 1013904223u; return (float)(seed >> 8) / 16777216.0f; }
static int whole(float t) { int i = (int)t; return t < (float)i ? i - 1 : i; }

// ---- voices: plucks, bells, falling notes, clicks, pulse ----
typedef struct { float amp, fall, rise, p, dp, m, dm, index, ifall, bend, l, r, wet, noise, lp; } Voice;
static Voice voice[VOICES]; static int nextVoice;
static float rate = 44100, mids[PLACES_], backAt, lenAt; static int places[PLACES_], mode = 1, flight = 1, outro = 0;
static double now_; static int started, lastStep, lastFine, lastSeg, rung; static float lightSlow, typing;
static struct { float f[6], p[12], gain, goal; int chord; } slot[2];
static float subP, subF, subGain, air[4], rush[2], hiss;
#define LINES 8
#define LINE 8192
static float line[LINES][LINE], damp[LINES], echo[2][65536]; static int at_, echoAt; static const int LEN[LINES] = {1931, 2473, 3011, 3533, 4099, 4639, 5227, 5861};
static float low[2], master;

static float decay(float seconds) { return pow2(-9.97f / (seconds * rate)); }      // -60 dB after so many seconds
static Voice *play(float hz, float amp, float seconds, float pan, float wet) {
  Voice *v = &voice[nextVoice = (nextVoice + 1) % VOICES];
  for (int i = 0; i < VOICES; i++) if (voice[i].amp < 0.0001f) { v = &voice[i]; break; }
  v->amp = amp; v->fall = decay(seconds); v->rise = 0; v->p = 0; v->dp = hz / rate; v->m = 0; v->dm = 0; v->index = 0; v->ifall = 1; v->bend = 1;
  v->l = look(sine, 0.125f - 0.125f * pan); v->r = look(sine, 0.125f + 0.125f * pan); v->wet = wet; v->noise = 0; v->lp = 0;
  return v;
}
static void pluck(float note, float amp, float pan) { Voice *v = play(hertz(note), amp, 2.4f, pan, 0.55f); v->dm = v->dp * 2; v->index = 0.10f; v->ifall = decay(0.7f); }
static void bell(float note, float amp, float pan) {
  static const float part[4] = {1, 2.002f, 3.01f, 5.43f}, loud[4] = {1, 0.42f, 0.20f, 0.07f};
  for (int i = 0; i < 4; i++) play(hertz(note) * part[i], amp * loud[i], 7.5f / (1 + 0.8f * (float)i), pan * (i & 1 ? -1 : 1), 0.75f);
}
static void click(float amp, float pan) { Voice *v = play(1800 + 2600 * rnd(), amp * 0.35f, 0.05f, pan, 0.35f); v->noise = amp; }

static float lightAt(float t) {                                                    // rec() of scene.glsl
  float v[2], x = 0; int i = 0; for (int j = 1; j < PLACES_; j++) if (t > mids[j]) i = j;
  int n = i + 1 < PLACES_ ? i + 1 : i; if (n > i) x = clampf((t - mids[i]) / (mids[n] - mids[i]), 0, 1);
  for (int k = 0; k < 2; k++) {
    int s = k ? n : i; float a = s ? mids[s - 1] + 0.35f * (mids[s] - mids[s - 1]) : T_LAND_ - 1, b = s == PLACES_ - 1 ? backAt : mids[s] + 0.68f * (mids[s + 1] - mids[s]);
    float y = (REC_[places[s]][0] + (REC_[places[s]][1] - REC_[places[s]][0]) * clampf((t - a) / (b - a), 0, 1)) * 5;
    int q = (int)y; if (q > 510) q = 510; v[k] = ((float)LIGHT[q] + (float)(LIGHT[q + 1] - LIGHT[q]) * (y - (float)q)) / 255;
  }
  return (v[0] + (v[1] - v[0]) * smooth(0.32f, 0.68f, x)) * smooth(T_FLY_, T_LAND_, t) * (1 - smooth(backAt, backAt + 3, t));
}

static void control(float t, float dt) {
  // where we are: seg -1 is the logo, x the way to the next place
  int seg = -1; for (int j = 0; j < PLACES_; j++) if (t >= mids[j]) seg = j;
  float from = seg < 0 ? 0 : mids[seg], to = seg == PLACES_ - 1 ? lenAt : mids[seg + 1], x = (t - from) / (to - from);
  int last = seg == PLACES_ - 1, beats = (int)((to - from) / 0.85f + 0.5f); float pos = x * (float)beats;
  float lamp = last ? 1.0f : 0.27f, appear = seg < 0 ? T_FLY_ + 0.6f : last ? backAt + 1.0f : from + lamp * (to - from);     // the next lantern lights up
  int chord = seg < 0 ? (t >= appear) : last ? (t >= appear ? 0 : PLACES_) : seg + 1 + (t >= appear);
  float end = outro ? smooth(backAt + 4, backAt + 7, t) * (1 - smooth(lenAt - 4, lenAt - 0.8f, t)) : 0;      // the light runs along the logo once more
  float light = lightAt(t) + 0.30f * end; lightSlow += (light - lightSlow) * clampf(dt * 5, 0, 1);

  int s = slot[0].chord == chord ? 0 : slot[1].chord == chord ? 1 : slot[0].gain < slot[1].gain ? 0 : 1;
  if (slot[s].chord != chord && slot[s].gain < 0.02f) { slot[s].chord = chord; for (int i = 0; i < 6; i++) slot[s].f[i] = hertz(CHORD[chord][i]); }
  slot[s].goal = slot[s].chord == chord ? 1 : 0; slot[!s].goal = 0;
  for (int k = 0; k < 2; k++) slot[k].gain += (slot[k].goal - slot[k].gain) * dt * (slot[k].goal > 0 ? 0.55f : slot[s].chord == chord ? 0.42f : 2.5f);
  subF += (hertz(CHORD[chord][0]) - subF) * clampf(dt * 3, 0, 1);

  int step = whole(pos * 2) + (seg + 1) * 1000, fine = whole(pos * 4) + (seg + 1) * 1000, fresh = !started;
  if (fresh) { lastStep = step; lastFine = fine; lastSeg = chord; started = 1; }
  if (chord != lastSeg) { lastSeg = chord; rung = 1; }                               // rings on the next eighth
  if (step != lastStep) {
    lastStep = step; int e = step % 1000; const unsigned char *c = CHORD[chord];
    if (rung) { rung = 0; bell((float)c[3] + 12, 0.11f, -0.2f); play(hertz((float)c[0] + 12), 0.10f, 5, 0, 0.6f); }
    float calm = smooth(T_LAND_ - 1, T_LAND_ + 3, t) * (1 - smooth(backAt, backAt + 4, t));
    if (!(e & 1) && calm > 0.05f) { Voice *v = play(46, (e & 2 ? 0.10f : 0.17f) * calm, 0.55f, 0, 0.12f); v->dp = 105 / rate; v->bend = 1; v->index = -1; }   // soft pulse
    static const signed char walk[16] = {0, 2, 4, 1, 3, 5, 2, 4, 0, 3, 5, 2, 4, 1, 3, 6};
    int w = walk[e & 15]; float chance = 0.42f + 0.40f * lightSlow - (e & 1 ? 0.12f : 0);
    if (calm > 0.05f && rnd() < chance) { int k = w % 5; pluck((float)c[1 + k] + (w > 4 ? 24 : 12), (0.040f + 0.110f * light) * calm * (0.7f + 0.3f * rnd()), 0.75f * (rnd() * 2 - 1)); }
  }
  // characters: written logo, crumbling logo, rain between the places
  float rain = 0;
  if (flight && t > T_TURN_ && t < T_LAND_ + 6) rain = smooth(T_TURN_, T_FLY_, t) * (1 - smooth(T_LAND_, T_LAND_ + 6, t));
  if (seg >= 0 && !last && mode) { float p = clampf((x - 0.17f) / 0.72f, 0, 1); rain = smooth(0.02f, 0.25f, p) * (1 - smooth(0.45f, 0.95f, p)); }
  if (fine != lastFine) {
    lastFine = fine; const unsigned char *c = CHORD[chord];
    if (rnd() < rain * 0.9f) { int k = 4 - (fine & 15) * 5 / 16; float up = (fine & 15) < 8 ? 36 : 24; pluck((float)c[1 + k] + up, 0.022f * (0.5f + rnd()) * rain, 0.9f * (rnd() * 2 - 1)); } // goes down like the characters
  }
  float dense = t < 1.1f ? 0 : t < 6.4f ? 26 * smooth(1.1f, 2.6f, t) * (1 - smooth(4.0f, 6.4f, t)) : 0; dense += 9 * rain + 7 * end;
  typing += dense * dt * 2 * rnd(); while (typing > 1) { typing -= 1; click(0.020f + 0.030f * rnd(), 1.6f * rnd() - 0.8f); }
  float u = clampf((t - T_TURN_) / (T_LAND_ - 0.2f - T_TURN_), 0, 1); hiss = t < T_LAND_ + 3 ? (flight ? 0.10f : 0.03f) * u * u * (1 - smooth(T_LAND_ - 1.2f, T_LAND_ + 1.6f, t)) : 0;
  hiss += 0.010f * rain; subGain += ((0.55f + 0.45f * smooth(T_FLY_, T_LAND_, t)) - subGain) * dt;
}

API void sy_init(float hz) {
  rate = hz; double s = 0, c = 1, a = 6.283185307179586 / TAB, ds = a - a * a * a / 6, dc = 1 - a * a / 2 + a * a * a * a / 24;
  for (int i = 0; i <= TAB; i++) { sine[i] = (float)s; double n = s * dc + c * ds; c = c * dc - s * ds; s = n; }
  for (int i = 0; i <= TAB; i++) {
    padDark[i] = 0.8f * sine[i & (TAB - 1)] + 0.16f * sine[(2 * i) & (TAB - 1)] + 0.05f * sine[(3 * i) & (TAB - 1)]; padLight[i] = 0;
    for (int h = 1; h < 12; h++) padLight[i] += sine[(h * i) & (TAB - 1)] * (h & 1 ? 0.62f : 0.42f) / (float)h;
  }
  slot[0].chord = slot[1].chord = -1; subF = 55; started = 0; seed = 20251;
  for (int i = 0; i < 12; i++) slot[0].p[i] = slot[1].p[i] = rnd();
}
// order: which place is shown first, second, ...; mid: when the camera stands there; m: 0 dissolve, else rain
API void sy_place(int i, int place, float mid) { places[i] = place; mids[i] = mid; if (i == PLACES_ - 1) { backAt = mid + 5; lenAt = backAt + 9 + (float)outro; } }
API void sy_mode(int m) { mode = m & 3; flight = (m >> 2) & 1; outro = (m >> 3) & 7; float soon = m & 64 ? SOON : 0; T_FLY_ = 11.4f - EARLY - soon; T_LAND_ = 14.1f - EARLY - soon; }   // + 64: the first opening, + 4: we fly into the logo, + 8 for every second the end is longer; call it before sy_place
// t: time in the cycle when these n samples (a multiple of 64) will be heard
API void sy_render(double t, float *L, float *R, int n) {
  double d = t - now_; int jump = d > 0.12 || d < -0.12;
  if (jump) { if (d > 0 || d > 1 - (double)lenAt) started = 0; now_ = t; } else now_ += d * 0.02;        // the end of the cycle is no jump
  float dt = BLOCK / rate, k1 = 0.00006f * 44100 / rate;
  for (int o = 0; o + BLOCK <= n; o += BLOCK) {
    if (now_ >= (double)lenAt) now_ -= (double)lenAt;
    float tt = (float)now_; control(tt, dt); now_ += (double)dt;
    float open = 0.14f + 0.80f * lightSlow, swell = 0.62f + 0.55f * lightSlow, breath = 0.88f + 0.12f * look(sine, tt * 0.071f + 1), hz = 260 + 2600 * smooth(T_TURN_, T_LAND_, tt); hz = tt > T_LAND_ + 4 ? 700 : hz;
    float g = clampf(6.28f * hz / rate, 0, 0.7f);
    for (int i = o; i < o + BLOCK; i++) {
      master += (1 - master) * k1; float l = 0, r = 0, wl = 0, wr = 0;
      for (int s = 0; s < 2; s++) if (slot[s].gain > 0.0005f && slot[s].chord >= 0) for (int v = 0; v < 5; v++) {
        float *p = &slot[s].p[v * 2], f = slot[s].f[v + 1] / rate; p[0] += f * 1.0016f; p[1] += f * 0.9984f; if (p[0] >= 1) p[0] -= 1; if (p[1] >= 1) p[1] -= 1;
        float a = look(padDark, p[0]), b = look(padDark, p[1]); a += (look(padLight, p[0]) - a) * open; b += (look(padLight, p[1]) - b) * open;
        float q = slot[s].gain * breath * swell * (v == 4 ? 0.020f : 0.030f); l += q * (a * 0.8f + b * 0.3f); r += q * (b * 0.8f + a * 0.3f);
      }
      wl = l * 0.55f; wr = r * 0.55f;
      subP += subF / rate; if (subP >= 1) subP -= 1; float sub = (look(sine, subP) + 0.35f * look(sine, subP * 2)) * 0.060f * subGain; l += sub; r += sub;
      float e1 = echo[0][(echoAt - (int)(rate * 0.6375f)) & 65535], e2 = echo[1][(echoAt - (int)(rate * 0.6375f)) & 65535], sl = 0, sr = 0;
      for (int k = 0; k < VOICES; k++) { Voice *v = &voice[k]; if (v->amp < 0.0001f) continue;
        v->rise += (1 - v->rise) * 0.02f; float y;
        if (v->noise > 0) { float w = rnd() * 2 - 1; v->lp += (w - v->lp) * 0.5f; y = (w - v->lp) * 0.7f + look(sine, v->p) * 0.5f; }
        else if (v->index < 0) { y = look(sine, v->p); v->dp += (44 / rate - v->dp) * 0.0011f; }                                   // pulse: slides down
        else { v->m += v->dm; if (v->m >= 1) v->m -= 1; y = look(sine, v->p + 1 + v->index * look(sine, v->m)); v->index *= v->ifall; }
        v->p += v->dp; if (v->p >= 1) v->p -= 1; y *= v->amp * v->rise; v->amp *= v->fall;
        l += y * v->l * (1 - v->wet * 0.5f); r += y * v->r * (1 - v->wet * 0.5f); sl += y * v->l * v->wet; sr += y * v->r * v->wet;
      }
      echo[0][echoAt] = sl + e2 * 0.42f; echo[1][echoAt] = sr * 0.6f + e1 * 0.42f; echoAt = (echoAt + 1) & 65535; l += e1 * 0.45f; r += e2 * 0.45f;
      for (int c = 0; c < 2; c++) { float w = rnd() * 2 - 1; air[c * 2] += (w - air[c * 2]) * g; air[c * 2 + 1] += (air[c * 2] - air[c * 2 + 1]) * g * 0.5f; rush[c] = (air[c * 2] - air[c * 2 + 1]) * (hiss + 0.0035f); }
      l += rush[0]; r += rush[1]; wl += sl * 0.9f + e1 * 0.3f + rush[0] * 0.8f; wr += sr * 0.9f + e2 * 0.3f + rush[1] * 0.8f;
      float q[LINES], sum = 0; for (int k = 0; k < LINES; k++) { float y = line[k][(at_ - LEN[k]) & (LINE - 1)]; damp[k] += (y - damp[k]) * 0.42f; q[k] = damp[k]; sum += q[k]; }
      sum *= 2.0f / LINES; for (int k = 0; k < LINES; k++) line[k][at_] = (q[k] - sum) * 0.915f + (k & 1 ? wr : wl) * 0.5f;
      at_ = (at_ + 1) & (LINE - 1); l += (q[0] + q[2] - q[4] + q[6]) * 0.50f; r += (q[1] + q[3] - q[5] + q[7]) * 0.50f;
      low[0] += (l - low[0]) * 0.0025f; low[1] += (r - low[1]) * 0.0025f;                                                            // no rumble below 20 Hz
      l = (l - low[0] * 0.5f) * master * 1.5f; r = (r - low[1] * 0.5f) * master * 1.5f;
      l = clampf(l, -1.5f, 1.5f); r = clampf(r, -1.5f, 1.5f); L[i] = l - l * l * l * 0.148148f; R[i] = r - r * r * r * 0.148148f;
    }
  }
}
#ifdef __wasm__
static float out[2][2048];
API float *sy_out(int c) { return out[c]; }
API void sy_play(double t, int n) { sy_render(t, out[0], out[1], n); }
#endif
