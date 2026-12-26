// CANDELA ASCII - Windows screen saver host. OpenGL 3.3, no dependencies.
// /s full screen, /p HWND preview, /c settings with a large live picture, no arguments: full screen.
// Debug: /shot SECONDS FILE.bmp renders one 1280x720 frame.
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <shellapi.h>
#include <commctrl.h>
#include <mmsystem.h>
#include <GL/gl.h>
#include <GL/glext.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <setjmp.h>
#include "build/data.h"
#include "../sound/synth.c"
#define STB_IMAGE_IMPLEMENTATION
#define STBI_ONLY_PNG
#define STBI_ONLY_JPEG
#define STBI_NO_STDIO
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-function"
#pragma GCC diagnostic ignored "-Wunused-parameter"
#include "../mac/stb_image.h"   // public domain, github.com/nothings/stb
#pragma GCC diagnostic pop

#define KEY L"Software\\CandelaASCII"
#define BRAND_TITLE L"CANDELA ASCII"
#define BRAND_NAME "CandelaASCII"

#define GLF(X) \
  X(PFNGLCREATESHADERPROC, glCreateShader) X(PFNGLSHADERSOURCEPROC, glShaderSource) X(PFNGLCOMPILESHADERPROC, glCompileShader) \
  X(PFNGLGETSHADERIVPROC, glGetShaderiv) X(PFNGLGETSHADERINFOLOGPROC, glGetShaderInfoLog) X(PFNGLCREATEPROGRAMPROC, glCreateProgram) \
  X(PFNGLATTACHSHADERPROC, glAttachShader) X(PFNGLLINKPROGRAMPROC, glLinkProgram) X(PFNGLGETPROGRAMIVPROC, glGetProgramiv) \
  X(PFNGLGETPROGRAMINFOLOGPROC, glGetProgramInfoLog) X(PFNGLUSEPROGRAMPROC, glUseProgram) X(PFNGLGETUNIFORMLOCATIONPROC, glGetUniformLocation) \
  X(PFNGLUNIFORM1FPROC, glUniform1f) X(PFNGLUNIFORM2FPROC, glUniform2f) X(PFNGLUNIFORM1IPROC, glUniform1i) X(PFNGLUNIFORM1IVPROC, glUniform1iv) \
  X(PFNGLACTIVETEXTUREPROC, glActiveTexture) X(PFNGLGENERATEMIPMAPPROC, glGenerateMipmap) X(PFNGLGENFRAMEBUFFERSPROC, glGenFramebuffers) X(PFNGLDELETEFRAMEBUFFERSPROC, glDeleteFramebuffers) \
  X(PFNGLBINDFRAMEBUFFERPROC, glBindFramebuffer) X(PFNGLFRAMEBUFFERTEXTURE2DPROC, glFramebufferTexture2D) \
  X(PFNGLGENVERTEXARRAYSPROC, glGenVertexArrays) X(PFNGLBINDVERTEXARRAYPROC, glBindVertexArray)
#define X(t, n) static t p_##n;
GLF(X)
#undef X

enum { T_ATLAS, T_SHAPE, T_LOGO, T_PLATES, T_DEPTHS, T_LIGHT, T_GLYPHS, T_COUNT };

typedef struct { HWND wnd; HDC dc; HGLRC rc; int w, h, cw, ch, cols, rows; GLuint tex[T_COUNT], prog[3], a, b, fa, fb; } View;
static const GUID DISPLAY = { 0x6fe69556, 0x704a, 0x47a0, { 0x8f, 0x24, 0xc2, 0x8d, 0x93, 0x6f, 0xda, 0x47 } };   // GUID_CONSOLE_DISPLAY_STATE
static View views[16]; static int nviews; static int preview, closing; static POINT start; static int haveStart; static ULONGLONG born;

// ---- settings: HKCU\\Software\\CandelaASCII ----
#define PLACES 14
static int order[PLACES] = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13 }, intro = 0, rain = 0, black = 50, sound = 1, volume = 25;       // black, volume: percent
static void loadSettings(void) {                                 // letters A..N; an order saved by an older version is ignored
  wchar_t s[32] = L""; DWORD n = sizeof s, r, rn = sizeof r; int o[PLACES], seen = 0;
  if (!RegGetValueW(HKEY_CURRENT_USER, KEY, L"Transition", RRF_RT_REG_DWORD, NULL, &r, &rn)) rain = r <= 2 ? (int)r : 0;
  rn = sizeof r; if (!RegGetValueW(HKEY_CURRENT_USER, KEY, L"Logo", RRF_RT_REG_DWORD, NULL, &r, &rn)) intro = r == 1;
  rn = sizeof r; if (!RegGetValueW(HKEY_CURRENT_USER, KEY, L"Black", RRF_RT_REG_DWORD, NULL, &r, &rn) && r <= 90) black = (int)r;
  rn = sizeof r; if (!RegGetValueW(HKEY_CURRENT_USER, KEY, L"Sound", RRF_RT_REG_DWORD, NULL, &r, &rn)) sound = r != 0;
  rn = sizeof r; if (!RegGetValueW(HKEY_CURRENT_USER, KEY, L"Volume", RRF_RT_REG_DWORD, NULL, &r, &rn) && r <= 100 && r != 60) volume = (int)r;      // before version 21, 60 was the default
  rn = sizeof r; if (!RegGetValueW(HKEY_CURRENT_USER, KEY, L"Loudness", RRF_RT_REG_DWORD, NULL, &r, &rn) && r <= 100) volume = (int)r;
  if (RegGetValueW(HKEY_CURRENT_USER, KEY, L"Order", RRF_RT_REG_SZ, NULL, s, &n) || wcslen(s) != PLACES) return;
  for (int i = 0; i < PLACES; i++) { o[i] = s[i] - L'A'; if (o[i] < 0 || o[i] >= PLACES) return; seen |= 1 << o[i]; }
  if (seen == (1 << PLACES) - 1) memcpy(order, o, sizeof order);
}
static void saveSettings(void) {
  wchar_t s[PLACES + 1] = L""; DWORD g = intro, r = rain, b = black, m = sound, v = volume; for (int i = 0; i < PLACES; i++) s[i] = (wchar_t)(L'A' + order[i]);
  RegSetKeyValueW(HKEY_CURRENT_USER, KEY, L"Order", REG_SZ, s, sizeof s); RegSetKeyValueW(HKEY_CURRENT_USER, KEY, L"Transition", REG_DWORD, &r, sizeof r);
  RegSetKeyValueW(HKEY_CURRENT_USER, KEY, L"Black", REG_DWORD, &b, sizeof b);
  RegSetKeyValueW(HKEY_CURRENT_USER, KEY, L"Sound", REG_DWORD, &m, sizeof m); RegSetKeyValueW(HKEY_CURRENT_USER, KEY, L"Loudness", REG_DWORD, &v, sizeof v); RegDeleteKeyValueW(HKEY_CURRENT_USER, KEY, L"Volume");
  RegSetKeyValueW(HKEY_CURRENT_USER, KEY, L"Logo", REG_DWORD, &g, sizeof g); RegDeleteKeyValueW(HKEY_CURRENT_USER, KEY, L"Fade"); RegDeleteKeyValueW(HKEY_CURRENT_USER, KEY, L"Rain");
}
static jmp_buf noLook; static int inLook;                          // the options stay usable without the picture
static void fail(const char *what, const char *log) {
  if (inLook) longjmp(noLook, 1);
  if (!preview) { char m[2400]; snprintf(m, sizeof m, "%s\n\n%.2000s", what, log ? log : ""); ShowCursor(TRUE); MessageBoxA(NULL, m, BRAND_NAME, MB_ICONERROR | MB_TOPMOST); }
  ExitProcess(1);
}
static void *gl(const char *n) {
  void *p = (void *)wglGetProcAddress(n);
  if (p == NULL || p == (void *)1 || p == (void *)2 || p == (void *)3 || p == (void *)-1) fail("A graphics driver with OpenGL 3.3 is required.", n);
  return p;
}
static GLuint shader(GLenum type, const char **src, int n) {
  GLuint s = p_glCreateShader(type); GLint ok; char log[2000] = "";
  p_glShaderSource(s, n, src, NULL); p_glCompileShader(s); p_glGetShaderiv(s, GL_COMPILE_STATUS, &ok);
  if (!ok) { p_glGetShaderInfoLog(s, sizeof log, NULL, log); fail("Shader error", log); }
  return s;
}
static GLuint program(const char *body) {
  const char *vs[] = { "#version 330\nvoid main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(p*2.0-1.0,0.0,1.0);}" };
  const char *fs[] = { "#version 330\n", SH_COMMON, body };
  GLuint p = p_glCreateProgram(); GLint ok; char log[2000] = "";
  p_glAttachShader(p, shader(GL_VERTEX_SHADER, vs, 1)); p_glAttachShader(p, shader(GL_FRAGMENT_SHADER, fs, 3)); p_glLinkProgram(p);
  p_glGetProgramiv(p, GL_LINK_STATUS, &ok);
  if (!ok) { p_glGetProgramInfoLog(p, sizeof log, NULL, log); fail("Shader link error", log); }
  return p;
}
static void params(int min, int mag) {
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, min); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, mag);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
}
static void target(GLuint *t, GLuint *f, int w, int h, int mip) {
  glGenTextures(1, t); glBindTexture(GL_TEXTURE_2D, *t);
  glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, w, h, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
  params(mip ? GL_LINEAR_MIPMAP_LINEAR : GL_NEAREST, mip ? GL_LINEAR : GL_NEAREST); if (mip) p_glGenerateMipmap(GL_TEXTURE_2D);
  p_glGenFramebuffers(1, f); p_glBindFramebuffer(GL_FRAMEBUFFER, *f);
  p_glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, *t, 0);
}
static void measure(View *v) {
  v->ch = (int)(v->h / 68.0 / 2 + 0.5) * 2; if (v->ch < 8) v->ch = preview ? 4 : 8;
  v->cw = v->ch / 2; v->cols = (v->w + v->cw - 1) / v->cw; v->rows = (v->h + v->ch - 1) / v->ch;
  target(&v->a, &v->fa, v->cols * 2, v->rows * 4, 1); target(&v->b, &v->fb, v->cols, v->rows, 0);
}
static void init(View *v, int vsync) {
  PIXELFORMATDESCRIPTOR pf = { sizeof pf, 1, PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER, PFD_TYPE_RGBA, 32 };
  RECT r; GetClientRect(v->wnd, &r); v->w = r.right > 2 ? r.right : 2; v->h = r.bottom > 2 ? r.bottom : 2;
  v->dc = GetDC(v->wnd); SetPixelFormat(v->dc, ChoosePixelFormat(v->dc, &pf), &pf);
  HGLRC old = wglCreateContext(v->dc); if (!old || !wglMakeCurrent(v->dc, old)) fail("OpenGL is not available.", NULL);
  typedef HGLRC (WINAPI *CreateFn)(HDC, HGLRC, const int *);
  CreateFn create = (CreateFn)(void *)wglGetProcAddress("wglCreateContextAttribsARB");
  static const int at[] = { 0x2091, 3, 0x2092, 3, 0x9126, 1, 0 };   // 3.3 core
  v->rc = create ? create(v->dc, NULL, at) : NULL;
  if (v->rc) { wglMakeCurrent(v->dc, v->rc); wglDeleteContext(old); } else v->rc = old;
#define X(t, n) p_##n = (t)gl(#n);
  GLF(X)
#undef X
  typedef BOOL (WINAPI *SwapFn)(int); SwapFn swap = (SwapFn)(void *)wglGetProcAddress("wglSwapIntervalEXT"); if (swap) swap(vsync);
  GLuint vao; p_glGenVertexArrays(1, &vao); p_glBindVertexArray(vao);
  v->prog[0] = program(SH_SCENE); v->prog[1] = program(SH_CELLS); v->prog[2] = program(SH_SCREEN);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  for (int i = 0; i < T_COUNT; i++) {
    HRSRC h = FindResource(NULL, MAKEINTRESOURCE(101 + i), RT_RCDATA); int w, ht, n;
    unsigned char *px = h ? stbi_load_from_memory(LockResource(LoadResource(NULL, h)), (int)SizeofResource(NULL, h), &w, &ht, &n, 0) : NULL;
    if (!px) fail("Damaged file", NULL);
    if (i == T_SHAPE) { w /= 4; n = 4; }                         // 95 x 2 RGBA packed into a grey picture
    glGenTextures(1, &v->tex[i]); glBindTexture(GL_TEXTURE_2D, v->tex[i]);
    glTexImage2D(GL_TEXTURE_2D, 0, n == 1 ? GL_R8 : n == 3 ? GL_RGB8 : GL_RGBA8, w, ht, 0, n == 1 ? GL_RED : n == 3 ? GL_RGB : GL_RGBA, GL_UNSIGNED_BYTE, px);
    stbi_image_free(px);
    if (i == T_SHAPE) params(GL_NEAREST, GL_NEAREST);
    else { if (i == T_ATLAS) glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAX_LEVEL, 3); p_glGenerateMipmap(GL_TEXTURE_2D); params(GL_LINEAR_MIPMAP_LINEAR, GL_LINEAR); }
  }
  measure(v);
}
static void pass(View *v, int prog, GLuint fbo, int w, int h, float t, int n, const char **names, const GLuint *tex) {
  GLuint p = v->prog[prog];
  p_glBindFramebuffer(GL_FRAMEBUFFER, fbo); glViewport(0, 0, w, h); p_glUseProgram(p);
  p_glUniform1f(p_glGetUniformLocation(p, "uTime"), t);
  p_glUniform1iv(p_glGetUniformLocation(p, "uOrder"), PLACES, order); p_glUniform1i(p_glGetUniformLocation(p, "uRain"), rain); p_glUniform1i(p_glGetUniformLocation(p, "uIntro"), intro); p_glUniform1f(p_glGetUniformLocation(p, "uBlack"), black / 100.0f);
  p_glUniform2f(p_glGetUniformLocation(p, "uGrid"), (float)v->cols, (float)v->rows);
  p_glUniform2f(p_glGetUniformLocation(p, "uRes"), (float)v->w, (float)v->h);
  p_glUniform2f(p_glGetUniformLocation(p, "uCell"), (float)v->cw, (float)v->ch);
  for (int i = 0; i < n; i++) { p_glActiveTexture(GL_TEXTURE0 + i); glBindTexture(GL_TEXTURE_2D, tex[i]); p_glUniform1i(p_glGetUniformLocation(p, names[i]), i); }
  glDrawArrays(GL_TRIANGLES, 0, 3);
}
static void draw(View *v, float t) {
  static const char *n0[] = { "uPlates", "uDepths", "uLight" }, *n1[] = { "uScene", "uShape" }, *n2[] = { "uScene", "uCells", "uAtlas", "uLogo", "uGlyphs" };
  GLuint x0[] = { v->tex[T_PLATES], v->tex[T_DEPTHS], v->tex[T_LIGHT] }, x1[] = { v->a, v->tex[T_SHAPE] }, x2[] = { v->a, v->b, v->tex[T_ATLAS], v->tex[T_LOGO], v->tex[T_GLYPHS] };
  wglMakeCurrent(v->dc, v->rc);
  pass(v, 0, v->fa, v->cols * 2, v->rows * 4, t, 3, n0, x0);
  p_glActiveTexture(GL_TEXTURE0); glBindTexture(GL_TEXTURE_2D, v->a); p_glGenerateMipmap(GL_TEXTURE_2D);
  pass(v, 1, v->fb, v->cols, v->rows, t, 2, n1, x1);
  pass(v, 2, 0, v->w, v->h, t, 5, n2, x2);
}
// ---- music: a thread computes it 0.2 s ahead of the picture ----
static LARGE_INTEGER clock0, clockF; static volatile LONG quiet, dark, silent, jumps;      // quiet: the saver closes, dark: the display is off, silent and jumps: the options window
static double cycle(double *mids) {                                       // the same formula as setup() in common.glsl
  double m = 23.5; for (int i = 0; i < PLACES; i++) { if (i) { double d = fabs((double)AZ[order[i]] - AZ[order[i - 1]]) * 0.07 + 16; m += d > 17 ? d : 17; } if (mids) mids[i] = m; else sy_place(i, order[i], (float)m); }
  return m + 14 + OUTRO;
}
#define PIECE 2048
#define PIECES 5
static DWORD WINAPI music(void *arg) {
  (void)arg; static short pcm[PIECES][PIECE * 2]; static float l[PIECE], r[PIECE]; WAVEHDR h[PIECES]; HWAVEOUT out = NULL; double len; float gain = 0; LONG seen = jumps;
  WAVEFORMATEX f = { WAVE_FORMAT_PCM, 2, 44100, 44100 * 4, 4, 16, 0 }; HANDLE done = CreateEvent(NULL, FALSE, FALSE, NULL); int k = 0;
  sy_init(44100); sy_mode(rain + 4 * intro + 8 * OUTRO); len = cycle(NULL);
  while (!quiet || (out && gain > 0.001f)) {
    if (dark && gain < 0.001f) { if (out) { waveOutReset(out); waveOutClose(out); out = NULL; } Sleep(200); continue; }     // lets the computer sleep
    if (!out) {
      if (waveOutOpen(&out, WAVE_MAPPER, &f, (DWORD_PTR)done, 0, CALLBACK_EVENT)) { out = NULL; for (int i = 0; i < 20 && !quiet; i++) Sleep(100); continue; }   // no loudspeaker yet
      memset(h, 0, sizeof h); for (int i = 0; i < PIECES; i++) { h[i].lpData = (char *)pcm[i]; h[i].dwBufferLength = sizeof pcm[i]; waveOutPrepareHeader(out, &h[i], sizeof h[i]); h[i].dwFlags |= WHDR_DONE; }
    }
    if (!(h[k].dwFlags & WHDR_DONE)) { WaitForSingleObject(done, 100); continue; }
    float goal = (float)volume * (float)volume / 3600; int hush = quiet || seen != jumps;      // the options window jumps to another second: fade out, start there
    if (seen != jumps && gain < 0.001f) { seen = jumps; hush = quiet; sy_init(44100); sy_mode(rain + 4 * intro + 8 * OUTRO); len = cycle(NULL); }
    int waiting = 0; for (int i = 0; i < PIECES; i++) waiting += !(h[i].dwFlags & WHDR_DONE);
    LARGE_INTEGER t; QueryPerformanceCounter(&t); double now = (double)(t.QuadPart - clock0.QuadPart) / clockF.QuadPart + waiting * (PIECE / 44100.0);
    sy_render(fmod(now, len), l, r, PIECE);
    for (int i = 0; i < PIECE; i++) {
      gain += ((hush || dark || silent ? 0 : goal) - gain) * (hush || silent ? 0.0012f : 0.0003f); float a = l[i] * gain, b = r[i] * gain;
      pcm[k][i * 2] = (short)(32767 * (a > 1 ? 1 : a < -1 ? -1 : a)); pcm[k][i * 2 + 1] = (short)(32767 * (b > 1 ? 1 : b < -1 ? -1 : b));
    }
    h[k].dwFlags &= ~WHDR_DONE; if (waveOutWrite(out, &h[k], sizeof h[k])) { waveOutReset(out); waveOutClose(out); out = NULL; Sleep(500); }   // the device is gone: look for another one
    k = (k + 1) % PIECES;
  }
  if (out) { Sleep(230); waveOutReset(out); waveOutClose(out); }
  return 0;
}
// ---- options: the controls and a large live picture that shows each change at once ----
#define LOOK_MIN 360
static HWND lookWnd; static int panelW, minH, lookState, at[64][2], nkids; static HWND kids[64];      // lookState: 0 not started, 1 runs, 2 impossible on this computer
static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return (double)(t.QuadPart - clock0.QuadPart) / clockF.QuadPart; }
static void lookAt(double t) { LARGE_INTEGER c; QueryPerformanceCounter(&c); c.QuadPart -= (LONGLONG)(t * clockF.QuadPart); clock0 = c; InterlockedIncrement(&jumps); }      // the picture and the music go on from second t
static void lookAtChange(int again) {                            // the first change of scenes, unless it is on the screen already
  double m[PLACES]; cycle(m); double len = m[1] - m[0], t = m[0] + 0.14 * len, n = now(); if (again || n < t || n > t + 0.7 * len) lookAt(t);
}
static void lookAtPlace(int i) { double m[PLACES]; cycle(m); if (i >= 0 && i < PLACES) lookAt(m[i]); }
static void enableMoves(HWND d, int sel) {
  HWND focus = GetFocus(); if ((sel == 0 && focus == GetDlgItem(d, 204)) || (sel == PLACES - 1 && focus == GetDlgItem(d, 205))) SetFocus(GetDlgItem(d, 203));
  EnableWindow(GetDlgItem(d, 204), sel > 0); EnableWindow(GetDlgItem(d, 205), sel < PLACES - 1);
}
static void fillList(HWND d, int sel) {
  SendDlgItemMessageW(d, 203, LB_RESETCONTENT, 0, 0);
  for (int i = 0; i < PLACES; i++) { wchar_t t[64]; swprintf(t, 64, L"%d.  %ls", i + 1, NAMES[order[i]]); SendDlgItemMessageW(d, 203, LB_ADDSTRING, 0, (LPARAM)t); }
  SendDlgItemMessageW(d, 203, LB_SETCURSEL, sel, 0); enableMoves(d, sel);
}
static void showBlack(HWND d) { wchar_t t[16]; swprintf(t, 16, L"%d %%", black); SetDlgItemTextW(d, 214, t); }
static void showVolume(HWND d) { wchar_t t[16]; swprintf(t, 16, L"%d %%", volume); SetDlgItemTextW(d, 217, t); }
static void arrange(HWND d) {                                    // the picture fills what the controls leave free
  RECT r; GetClientRect(d, &r); int x = r.right - panelW; if (x < 0 || !lookWnd) return;
  HDWP p = BeginDeferWindowPos(nkids + 1); p = DeferWindowPos(p, lookWnd, NULL, 0, 0, x, r.bottom, SWP_NOZORDER | SWP_NOACTIVATE);
  for (int i = 0; i < nkids && p; i++) p = DeferWindowPos(p, kids[i], NULL, x + at[i][0], at[i][1], 0, 0, SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
  if (p) EndDeferWindowPos(p);
}
static void grow(HWND d) {                                       // from the size of the controls to most of the screen, at most 1100 x 740 for the picture at 100 %
  RECT c, w; GetClientRect(d, &c); GetWindowRect(d, &w); panelW = c.right; minH = c.bottom; int fx = w.right - w.left - c.right, fy = w.bottom - w.top - c.bottom, dpi = 96;
  HDC s = GetDC(d); dpi = GetDeviceCaps(s, LOGPIXELSX); ReleaseDC(d, s);
  MONITORINFO m = { .cbSize = sizeof m }; HWND over = GetParent(d); GetMonitorInfoW(MonitorFromWindow(over ? over : d, MONITOR_DEFAULTTONEAREST), &m);
  int aw = m.rcWork.right - m.rcWork.left, ah = m.rcWork.bottom - m.rcWork.top, side = aw - panelW - fx - 40, tall = ah - fy - 40;
  if (side > MulDiv(1100, dpi, 96)) side = MulDiv(1100, dpi, 96);
  if (side < LOOK_MIN) side = LOOK_MIN;
  if (tall > MulDiv(740, dpi, 96)) tall = MulDiv(740, dpi, 96);
  if (tall < minH) tall = minH;
  int W = side + panelW + fx, H = tall + fy, x = m.rcWork.left + (aw - W) / 2, y = m.rcWork.top + (ah - H) / 2;
  SetWindowPos(d, NULL, x, y > m.rcWork.top ? y : m.rcWork.top, W, H, SWP_NOZORDER | SWP_NOACTIVATE);
}
static void frame(HWND d) {                                      // one picture of the live view
  BOOL real = FALSE; SystemParametersInfoW(SPI_GETSCREENSAVERRUNNING, 0, &real, 0); int away = real || IsIconic(d);
  silent = away || !sound; if (away || lookState == 2) return;
  View *v = &views[0];
  if (!lookState) {                                              // a second or two: the shaders are compiled now
    UpdateWindow(d); inLook = 1; if (setjmp(noLook)) { inLook = 0; lookState = 2; InvalidateRect(lookWnd, NULL, TRUE); return; }
    v->wnd = lookWnd; init(v, 0); inLook = 0; lookState = 1; lookAt(20);
  }
  RECT r; GetClientRect(lookWnd, &r); if (r.right < 2 || r.bottom < 2) return;
  wglMakeCurrent(v->dc, v->rc);
  if (r.right != v->w || r.bottom != v->h) { v->w = r.right; v->h = r.bottom; glDeleteTextures(1, &v->a); glDeleteTextures(1, &v->b); p_glDeleteFramebuffers(1, &v->fa); p_glDeleteFramebuffers(1, &v->fb); measure(v); }
  draw(v, (float)now()); SwapBuffers(v->dc);
}
static LRESULT CALLBACK lookProc(HWND w, UINT m, WPARAM a, LPARAM b) {
  if (m == WM_ERASEBKGND && lookState == 1) return 1;
  if (m == WM_PAINT && lookState != 1) {
    PAINTSTRUCT p; HDC c = BeginPaint(w, &p); RECT r; GetClientRect(w, &r); FillRect(c, &r, GetStockObject(BLACK_BRUSH)); SetTextColor(c, RGB(170, 170, 170)); SetBkMode(c, TRANSPARENT);
    SelectObject(c, (HFONT)SendMessageW(GetParent(w), WM_GETFONT, 0, 0)); DrawTextW(c, lookState ? L"Просмотр недоступен: нужен драйвер с OpenGL 3.3" : L"Загрузка…", -1, &r, DT_CENTER | DT_VCENTER | DT_SINGLELINE); EndPaint(w, &p); return 0;
  }
  return DefWindowProcW(w, m, a, b);
}
static INT_PTR CALLBACK settingsProc(HWND d, UINT m, WPARAM w, LPARAM l) {
  if (m == WM_TIMER) { frame(d); return TRUE; }
  if (m == WM_SIZE) { arrange(d); return TRUE; }
  if (m == WM_GETMINMAXINFO && lookWnd) { RECT r = { 0, 0, panelW + LOOK_MIN, minH }; AdjustWindowRectEx(&r, (DWORD)GetWindowLongPtrW(d, GWL_STYLE), FALSE, (DWORD)GetWindowLongPtrW(d, GWL_EXSTYLE)); ((MINMAXINFO *)l)->ptMinTrackSize = (POINT){ r.right - r.left, r.bottom - r.top }; return TRUE; }
  if (m == WM_HSCROLL && (HWND)l == GetDlgItem(d, 213)) {        // moving the slider switches the black rain on
    int other = rain != 2; black = 5 * (int)SendMessageW((HWND)l, TBM_GETPOS, 0, 0); showBlack(d); rain = 2; CheckRadioButton(d, 210, 212, 212); lookAtChange(other); return TRUE;
  }
  if (m == WM_HSCROLL && (HWND)l == GetDlgItem(d, 216)) { volume = 5 * (int)SendMessageW((HWND)l, TBM_GETPOS, 0, 0); showVolume(d); sound = 1; CheckDlgButton(d, 215, BST_CHECKED); return TRUE; }
  if (m == WM_INITDIALOG) {
    SendDlgItemMessageW(d, 216, TBM_SETRANGE, FALSE, MAKELPARAM(0, 20)); SendDlgItemMessageW(d, 216, TBM_SETPAGESIZE, 0, 2); SendDlgItemMessageW(d, 216, TBM_SETPOS, TRUE, volume / 5); showVolume(d);
    CheckRadioButton(d, 220, 221, 220 + intro); CheckDlgButton(d, 215, sound ? BST_CHECKED : BST_UNCHECKED);
    SendDlgItemMessageW(d, 213, TBM_SETRANGE, FALSE, MAKELPARAM(0, 18)); SendDlgItemMessageW(d, 213, TBM_SETPAGESIZE, 0, 2); SendDlgItemMessageW(d, 213, TBM_SETPOS, TRUE, black / 5); showBlack(d);
    CheckRadioButton(d, 210, 212, 210 + rain); fillList(d, 0);
    for (HWND k = GetWindow(d, GW_CHILD); k && nkids < 64; k = GetWindow(k, GW_HWNDNEXT)) { RECT r; GetWindowRect(k, &r); MapWindowPoints(NULL, d, (POINT *)&r, 2); kids[nkids] = k; at[nkids][0] = r.left; at[nkids++][1] = r.top; }
    grow(d); lookWnd = CreateWindowExW(0, L"CandelaLook", L"", WS_CHILD | WS_VISIBLE, 0, 0, 10, 10, d, NULL, GetModuleHandle(NULL), NULL); arrange(d); SetTimer(d, 1, 16, NULL); return TRUE; }
  if (m != WM_COMMAND) return FALSE;
  int id = LOWORD(w), sel = (int)SendDlgItemMessageW(d, 203, LB_GETCURSEL, 0, 0);
  if ((id == 220 || id == 221) && HIWORD(w) == BN_CLICKED) { intro = id - 220; lookAt(0); }
  if (id >= 210 && id <= 212 && HIWORD(w) == BN_CLICKED) { rain = id - 210; lookAtChange(1); }
  if (id == 215) sound = IsDlgButtonChecked(d, 215) == BST_CHECKED;
  if (id == 203 && HIWORD(w) == LBN_SELCHANGE) { enableMoves(d, sel); lookAtPlace(sel); }
  if ((id == 204 && sel > 0) || (id == 205 && sel >= 0 && sel < PLACES - 1)) { int to = id == 204 ? sel - 1 : sel + 1, x = order[sel]; order[sel] = order[to]; order[to] = x; fillList(d, to); lookAtPlace(to); }
  if (id == 206) { for (int i = 0; i < PLACES; i++) order[i] = i; fillList(d, 0); lookAtPlace(0); }
  if (id == IDOK) { saveSettings(); EndDialog(d, 1); }
  if (id == IDCANCEL) EndDialog(d, 0);
  return TRUE;
}
static void settings(HINSTANCE inst, HWND over) {
  WNDCLASSW c = { .style = CS_OWNDC, .lpfnWndProc = lookProc, .hInstance = inst, .lpszClassName = L"CandelaLook", .hbrBackground = (HBRUSH)GetStockObject(BLACK_BRUSH), .hCursor = LoadCursor(NULL, IDC_ARROW) }; RegisterClassW(&c);
  InitCommonControls(); QueryPerformanceFrequency(&clockF); QueryPerformanceCounter(&clock0); silent = 1;           // the music waits for the picture
  HANDLE player = CreateThread(NULL, 0, music, NULL, 0, NULL); SetThreadPriority(player, THREAD_PRIORITY_HIGHEST);
  DialogBoxParamW(inst, MAKEINTRESOURCEW(200), over, settingsProc, 0); quiet = 1; WaitForSingleObject(player, 1200);
}

static LRESULT CALLBACK proc(HWND w, UINT m, WPARAM a, LPARAM b) {
  if (!preview) switch (m) {
    case WM_SETCURSOR: SetCursor(NULL); return TRUE;
    case WM_MOUSEMOVE: { POINT p; GetCursorPos(&p); if (!haveStart || GetTickCount64() - born < 700) { start = p; haveStart = 1; } else if (abs(p.x - start.x) > 8 || abs(p.y - start.y) > 8) closing = 1; return 0; }
    case WM_LBUTTONDOWN: case WM_RBUTTONDOWN: case WM_MBUTTONDOWN: case WM_KEYDOWN: case WM_SYSKEYDOWN: case WM_MOUSEWHEEL: closing = 1; return 0;
    case WM_ACTIVATEAPP: if (!a && GetTickCount64() - born > 1500) closing = 1; break;
    case WM_SYSCOMMAND: if ((a & 0xFFF0) == SC_SCREENSAVE || (a & 0xFFF0) == SC_MONITORPOWER) { if ((a & 0xFFF0) == SC_SCREENSAVE) return 0; } break;
  }
  if (m == WM_POWERBROADCAST && a == PBT_POWERSETTINGCHANGE && b) { POWERBROADCAST_SETTING *p = (void *)b; if (IsEqualGUID(&p->PowerSetting, &DISPLAY)) dark = p->Data[0] == 0; return TRUE; }
  if (m == WM_ERASEBKGND) return 1;
  if (m == WM_CLOSE || m == WM_DESTROY) { closing = 1; return 0; }
  return DefWindowProc(w, m, a, b);
}
static BOOL CALLBACK monitor(HMONITOR m, HDC dc, LPRECT r, LPARAM p) {
  (void)m; (void)dc; (void)p; if (nviews == 16) return FALSE;
  views[nviews++].wnd = CreateWindowEx(WS_EX_TOPMOST | WS_EX_TOOLWINDOW, L"CandelaAscii", BRAND_TITLE, WS_POPUP | WS_VISIBLE, r->left, r->top, r->right - r->left, r->bottom - r->top, NULL, NULL, GetModuleHandle(NULL), NULL);
  return TRUE;
}
static void shot(float t, const wchar_t *file) {
  View *v = &views[nviews++]; v->wnd = CreateWindowEx(0, L"CandelaAscii", L"", WS_POPUP | WS_VISIBLE, 0, 0, 1280, 720, NULL, NULL, GetModuleHandle(NULL), NULL);
  init(v, 0); draw(v, t); int n = v->w * v->h * 4; unsigned char *px = malloc(n); glReadPixels(0, 0, v->w, v->h, GL_BGRA, GL_UNSIGNED_BYTE, px);
  BITMAPFILEHEADER f = { 0x4D42, 54 + n, 0, 0, 54 }; BITMAPINFOHEADER i = { 40, v->w, v->h, 1, 32, 0, n, 0, 0, 0, 0 };
  FILE *o = _wfopen(file, L"wb"); fwrite(&f, 14, 1, o); fwrite(&i, 40, 1, o); fwrite(px, n, 1, o); fclose(o);
}
int WINAPI wWinMain(HINSTANCE inst, HINSTANCE prev, PWSTR cmd, int show) {
  (void)prev; (void)cmd; (void)show; int argc; wchar_t **arg = CommandLineToArgvW(GetCommandLineW(), &argc);
  wchar_t mode = L's'; HWND parent = NULL;
  if (argc > 1 && (arg[1][0] == L'/' || arg[1][0] == L'-')) {
    mode = (wchar_t)(arg[1][1] | 32);
    const wchar_t *h = arg[1][2] == L':' ? arg[1] + 3 : argc > 2 ? arg[2] : L"0"; parent = (HWND)(UINT_PTR)_wcstoui64(h, NULL, 10);
  }
  loadSettings();
  if (mode == L'c') { settings(inst, IsWindow(parent) ? parent : NULL); return 0; }
  WNDCLASS c = { .style = CS_OWNDC, .lpfnWndProc = proc, .hInstance = inst, .lpszClassName = L"CandelaAscii", .hbrBackground = (HBRUSH)GetStockObject(BLACK_BRUSH) }; RegisterClass(&c);
  if (argc == 4 && !wcscmp(arg[1], L"/shot")) { shot((float)_wtof(arg[2]), arg[3]); return 0; }
  born = GetTickCount64();
  if (mode == L'p') {
    if (!IsWindow(parent)) return 0;
    preview = 1; RECT r; GetClientRect(parent, &r);
    views[nviews++].wnd = CreateWindowEx(0, L"CandelaAscii", L"", WS_CHILD | WS_VISIBLE, 0, 0, r.right, r.bottom, parent, NULL, inst, NULL);
  } else { EnumDisplayMonitors(NULL, NULL, monitor, 0); if (nviews) SetForegroundWindow(views[0].wnd); ShowCursor(FALSE); }
  for (int i = 0; i < nviews; i++) init(&views[i], i == 0);      // only one window waits for vsync
  SetThreadExecutionState(ES_CONTINUOUS);
  LARGE_INTEGER f, t0, t; QueryPerformanceFrequency(&f); QueryPerformanceCounter(&t0); born = GetTickCount64();
  HANDLE player = NULL; clock0 = t0; clockF = f;
  if (!preview && nviews && sound && volume > 0) { RegisterPowerSettingNotification(views[0].wnd, &DISPLAY, DEVICE_NOTIFY_WINDOW_HANDLE); player = CreateThread(NULL, 0, music, NULL, 0, NULL); SetThreadPriority(player, THREAD_PRIORITY_HIGHEST); }
  while (!closing) {
    MSG m; while (PeekMessage(&m, NULL, 0, 0, PM_REMOVE)) { if (m.message == WM_QUIT) closing = 1; TranslateMessage(&m); DispatchMessage(&m); }
    if (preview && !IsWindow(parent)) break;
    QueryPerformanceCounter(&t); double now = (double)(t.QuadPart - t0.QuadPart) / f.QuadPart;
    for (int i = 0; i < nviews; i++) { draw(&views[i], (float)now); SwapBuffers(views[i].dc); }
    QueryPerformanceCounter(&t); double used = (double)(t.QuadPart - t0.QuadPart) / f.QuadPart - now;
    if (used < 0.012) Sleep((DWORD)((0.0155 - used) * 1000));    // in case the driver ignores vsync
  }
  for (int i = 0; i < nviews && !preview; i++) ShowWindow(views[i].wnd, SW_HIDE);                 // the desktop is back at once, the music fades
  if (!preview) ShowCursor(TRUE);
  if (player) { quiet = 1; WaitForSingleObject(player, 1200); }
  return 0;
}
