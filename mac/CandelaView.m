// CANDELA ASCII - macOS screen saver. Renders with OpenGL into IOSurfaces that Core Animation shows,
// so it does not depend on how the system hosts the view.
#define GL_SILENCE_DEPRECATION
#import <ScreenSaver/ScreenSaver.h>
#import <QuartzCore/QuartzCore.h>
#import <IOSurface/IOSurface.h>
#import <AudioToolbox/AudioToolbox.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/CGLIOSurface.h>
#import <OpenGL/gl3.h>
#include <stdatomic.h>
#define STB_IMAGE_IMPLEMENTATION
#define STBI_ONLY_PNG
#define STBI_ONLY_JPEG
#define STBI_NO_STDIO
#define STB_IMAGE_STATIC
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wunused-function"
#include "stb_image.h"   // public domain, github.com/nothings/stb
#pragma clang diagnostic pop

void musicInit(float hz, int mode);
void musicPlace(int i, int place, float mid);
void musicRender(double t, float *l, float *r, int n);

#define PLACES 14
#define OUTRO 5                    // LOGO_OUTRO in common.glsl
static const float AZ[PLACES] = { 229.8f, 287.3f, 224.6f, 187.9f, 177.6f, 126.5f, 86.8f, 68.9f, 52.6f, 36.8f, 60.4f, 77.8f, 183.4f, 210.2f };   // POSE[].x in common.glsl
static NSString *const NAMES[PLACES] = { @"Исаакий", @"Карниз", @"Арки", @"Фронтоны", @"Розовый дом", @"Фасад", @"Вся улица", @"Купол", @"Снизу", @"Белый свет", @"Собор", @"Почтамтъ", @"Пилястра", @"Окна" };
static NSString *const FILES[] = { @"atlas.png", @"shape.png", @"logo.png", @"plates.jpg", @"depths.png", @"light.png", @"glyphs.png" };
enum { T_ATLAS, T_SHAPE, T_LOGO, T_PLATES, T_DEPTHS, T_LIGHT, T_GLYPHS, T_COUNT };

// ---- settings ----
typedef struct { int order[PLACES], intro, rain, black, sound, volume; } Settings;   // black, volume: percent
static ScreenSaverDefaults *store(void) { return [ScreenSaverDefaults defaultsForModuleWithName:@"local.candela.ascii"]; }
static Settings loadSettings(void) {
  ScreenSaverDefaults *d = store(); [d synchronize];
  [d registerDefaults:@{ @"Order": @"ABCDEFGHIJKLMN", @"Logo": @0, @"Transition": @0, @"Black": @50, @"Sound": @YES, @"Volume": @25 }];
  Settings s; NSString *o = [d stringForKey:@"Order"]; int seen = 0;
  if (o.length == PLACES) for (int i = 0; i < PLACES; i++) { s.order[i] = [o characterAtIndex:(NSUInteger)i] - 'A'; if (s.order[i] >= 0 && s.order[i] < PLACES) seen |= 1 << s.order[i]; }
  if (seen != (1 << PLACES) - 1) for (int i = 0; i < PLACES; i++) s.order[i] = i;
  s.intro = [d integerForKey:@"Logo"] == 1; s.rain = (int)MIN(MAX([d integerForKey:@"Transition"], 0), 2); s.black = (int)MIN(MAX([d integerForKey:@"Black"], 0), 90);
  s.sound = [d boolForKey:@"Sound"]; s.volume = (int)MIN(MAX([d integerForKey:@"Volume"], 0), 100); return s;
}
static void saveSettings(Settings s) {
  ScreenSaverDefaults *d = store(); NSMutableString *o = [NSMutableString string]; for (int i = 0; i < PLACES; i++) [o appendFormat:@"%c", 'A' + s.order[i]];
  [d setObject:o forKey:@"Order"]; [d setInteger:s.intro forKey:@"Logo"]; [d setInteger:s.rain forKey:@"Transition"]; [d setInteger:s.black forKey:@"Black"];
  [d setBool:s.sound != 0 forKey:@"Sound"]; [d setInteger:s.volume forKey:@"Volume"]; [d synchronize];
}
static double cycle(const Settings *s, float *mids) {             // the same formula as setup() in common.glsl
  double m = 23.5; for (int i = 0; i < PLACES; i++) { if (i) m += MAX(17.0, 16 + 0.07 * fabs((double)AZ[s->order[i]] - AZ[s->order[i - 1]])); if (mids) mids[i] = (float)m; }
  return m + 14 + OUTRO;
}

// ---- one clock for all screens ----
static double clock0; static int running;

// ---- music: computed about 0.2 s ahead of the picture ----
#define PIECE 2048
#define PIECES 5
static AudioQueueRef queue; static float gain; static _Atomic float goal; static double musicLen; static int owner; static _Atomic int waiting;
static void fill(void *u, AudioQueueRef q, AudioQueueBufferRef b) {
  (void)u; static float l[PIECE], r[PIECE]; float *o = b->mAudioData, to = goal; int ahead = atomic_fetch_sub(&waiting, 1) - 1;
  double t = CACurrentMediaTime() - clock0 + MAX(ahead, 0) * (PIECE / 44100.0); musicRender(fmod(MAX(t, 0), musicLen), l, r, PIECE);
  for (int i = 0; i < PIECE; i++) { gain += (to - gain) * (to > 0 ? 0.0003f : 0.0012f); o[i * 2] = l[i] * gain; o[i * 2 + 1] = r[i] * gain; }
  b->mAudioDataByteSize = PIECE * 8; if (!AudioQueueEnqueueBuffer(q, b, 0, NULL)) atomic_fetch_add(&waiting, 1);
}
static void musicStart(const Settings *s) {
  if (queue || !s->sound || !s->volume) return;
  float mids[PLACES]; musicLen = cycle(s, mids); musicInit(44100, s->rain + 4 * s->intro + 8 * OUTRO); for (int i = 0; i < PLACES; i++) musicPlace(i, s->order[i], mids[i]);
  AudioStreamBasicDescription f = { 44100, kAudioFormatLinearPCM, kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked, 8, 1, 8, 2, 32, 0 };
  if (AudioQueueNewOutput(&f, fill, NULL, NULL, NULL, 0, &queue)) { queue = NULL; return; }                              // a thread of its own
  gain = 0; goal = (float)s->volume * (float)s->volume / 3600; waiting = PIECES;
  for (int i = 0; i < PIECES; i++) { AudioQueueBufferRef b; if (AudioQueueAllocateBuffer(queue, PIECE * 8, &b)) continue; memset(b->mAudioData, 0, PIECE * 8); b->mAudioDataByteSize = PIECE * 8; AudioQueueEnqueueBuffer(queue, b, 0, NULL); }
  if (AudioQueueStart(queue, NULL)) { AudioQueueDispose(queue, true); queue = NULL; }
}
static void musicStop(void) { if (!queue) return; AudioQueueRef q = queue; queue = NULL; AudioQueueStop(q, true); AudioQueueDispose(q, true); }

// ---- picture ----
@interface CandelaAsciiView : ScreenSaverView <NSTableViewDataSource, NSTableViewDelegate>
@end
@implementation CandelaAsciiView {
  CGLContextObj ctx; GLuint tex[T_COUNT], prog[3], ta, tb, fa, fb, out[3], fo[3]; IOSurfaceRef surface[3];
  int w, h, cw, ch, cols, rows, turn; BOOL broken, active; Settings set; CALayer *picture;
  NSWindow *sheet; Settings edit; NSTableView *table; NSArray<NSButton *> *logoB, *moveB; NSSlider *blackS, *volS; NSTextField *blackT, *volT; NSButton *soundB, *up, *down;
}
- (instancetype)initWithFrame:(NSRect)frame isPreview:(BOOL)preview {
  if (!(self = [super initWithFrame:frame isPreview:preview])) return nil;
  self.animationTimeInterval = 1.0 / 60; self.wantsLayer = YES; self.layer.backgroundColor = NSColor.blackColor.CGColor;
  picture = [CALayer layer]; picture.actions = @{ @"contents": NSNull.null, @"bounds": NSNull.null, @"position": NSNull.null }; picture.backgroundColor = NSColor.blackColor.CGColor;
  picture.transform = CATransform3DMakeScale(1, -1, 1); [self.layer addSublayer:picture]; set = loadSettings();                       // OpenGL draws from the bottom up
  NSDistributedNotificationCenter *n = NSDistributedNotificationCenter.defaultCenter;
  [n addObserver:self selector:@selector(willStop:) name:@"com.apple.screensaver.willstop" object:nil suspensionBehavior:NSNotificationSuspensionBehaviorDeliverImmediately];
  return self;
}
- (void)dealloc { [NSDistributedNotificationCenter.defaultCenter removeObserver:self]; [self freeAll]; }
- (BOOL)isOpaque { return YES; }
- (void)drawRect:(NSRect)r { [NSColor.blackColor set]; NSRectFill(r); }

- (void)fail:(NSString *)what { broken = YES; NSLog(@"CandelaASCII: %@", what); }
- (GLuint)program:(NSString *)name {
  NSBundle *b = [NSBundle bundleForClass:CandelaAsciiView.class]; NSString *(^text)(NSString *) = ^(NSString *n) { return [NSString stringWithContentsOfFile:[b pathForResource:n ofType:@"glsl"] encoding:NSUTF8StringEncoding error:nil] ?: @""; };
  const char *vs = "#version 330\nvoid main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(p*2.0-1.0,0.0,1.0);}";
  const char *fs[] = { "#version 330\n", text(@"common").UTF8String, text(name).UTF8String }; GLuint p = glCreateProgram(); GLint ok; char log[4000] = "";
  GLuint v = glCreateShader(GL_VERTEX_SHADER), f = glCreateShader(GL_FRAGMENT_SHADER); glShaderSource(v, 1, &vs, NULL); glCompileShader(v); glShaderSource(f, 3, fs, NULL); glCompileShader(f);
  glGetShaderiv(f, GL_COMPILE_STATUS, &ok); if (!ok) { glGetShaderInfoLog(f, sizeof log, NULL, log); [self fail:[NSString stringWithFormat:@"shader %@: %s", name, log]]; }
  glAttachShader(p, v); glAttachShader(p, f); glLinkProgram(p); glDeleteShader(v); glDeleteShader(f);
  glGetProgramiv(p, GL_LINK_STATUS, &ok); if (!ok) { glGetProgramInfoLog(p, sizeof log, NULL, log); [self fail:[NSString stringWithFormat:@"link %@: %s", name, log]]; }
  if (getenv("CANDELA_LOG")) NSLog(@"CandelaASCII: program %@ is ready", name);
  return p;
}
static void params(GLenum type, GLint min, GLint mag) {
  glTexParameteri(type, GL_TEXTURE_MIN_FILTER, min); glTexParameteri(type, GL_TEXTURE_MAG_FILTER, mag); glTexParameteri(type, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE); glTexParameteri(type, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
}
static void target(GLuint *t, GLuint *f, int w, int h, BOOL mip) {
  glGenTextures(1, t); glBindTexture(GL_TEXTURE_2D, *t); glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, w, h, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
  params(GL_TEXTURE_2D, mip ? GL_LINEAR_MIPMAP_LINEAR : GL_NEAREST, mip ? GL_LINEAR : GL_NEAREST); if (mip) glGenerateMipmap(GL_TEXTURE_2D);
  glGenFramebuffers(1, f); glBindFramebuffer(GL_FRAMEBUFFER, *f); glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, *t, 0);
}
- (void)open {
  CGLPixelFormatObj pf = NULL; GLint n = 0; CGLError e = 0;
  CGLPixelFormatAttribute a[] = { kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)kCGLOGLPVersion_GL4_Core, kCGLPFAColorSize, (CGLPixelFormatAttribute)24, kCGLPFAAllowOfflineRenderers, kCGLPFAAccelerated, 0 };
  CGLChoosePixelFormat(a, &pf, &n); if (!pf) { a[5] = 0; CGLChoosePixelFormat(a, &pf, &n); }
  if (!pf || (e = CGLCreateContext(pf, NULL, &ctx))) { if (pf) CGLDestroyPixelFormat(pf); [self fail:[NSString stringWithFormat:@"no OpenGL 4.1 (%d)", e]]; return; }
  CGLDestroyPixelFormat(pf); CGLSetCurrentContext(ctx);
  if (getenv("CANDELA_LOG")) NSLog(@"CandelaASCII: %s, %s", (const char *)glGetString(GL_RENDERER), (const char *)glGetString(GL_VERSION));
  GLuint vao; glGenVertexArrays(1, &vao); glBindVertexArray(vao);
  prog[0] = [self program:@"scene"]; prog[1] = [self program:@"cells"]; prog[2] = [self program:@"screen"]; glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  NSBundle *b = [NSBundle bundleForClass:CandelaAsciiView.class];
  for (int i = 0; i < T_COUNT && !broken; i++) {
    NSData *d = [NSData dataWithContentsOfFile:[b pathForResource:FILES[i] ofType:nil]]; int iw, ih, k; unsigned char *px = d ? stbi_load_from_memory(d.bytes, (int)d.length, &iw, &ih, &k, 0) : NULL;
    if (!px) { [self fail:[@"cannot read " stringByAppendingString:FILES[i]]]; return; }
    if (i == T_SHAPE) { iw /= 4; k = 4; }                        // 95 x 2 RGBA packed into a grey picture
    glGenTextures(1, &tex[i]); glBindTexture(GL_TEXTURE_2D, tex[i]);
    glTexImage2D(GL_TEXTURE_2D, 0, k == 1 ? GL_R8 : k == 3 ? GL_RGB8 : GL_RGBA8, iw, ih, 0, k == 1 ? GL_RED : k == 3 ? GL_RGB : GL_RGBA, GL_UNSIGNED_BYTE, px); stbi_image_free(px);
    if (i == T_SHAPE) params(GL_TEXTURE_2D, GL_NEAREST, GL_NEAREST);
    else { if (i == T_ATLAS) glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAX_LEVEL, 3); glGenerateMipmap(GL_TEXTURE_2D); params(GL_TEXTURE_2D, GL_LINEAR_MIPMAP_LINEAR, GL_LINEAR); }
  }
}
- (void)freeTargets {
  if (!w) return;
  glDeleteTextures(1, &ta); glDeleteTextures(1, &tb); glDeleteFramebuffers(1, &fa); glDeleteFramebuffers(1, &fb); glDeleteTextures(3, out); glDeleteFramebuffers(3, fo);
  for (int i = 0; i < 3; i++) if (surface[i]) { CFRelease(surface[i]); surface[i] = NULL; }
  w = h = 0;
}
- (void)freeAll { if (!ctx) return; CGLSetCurrentContext(ctx); [self freeTargets]; CGLSetCurrentContext(NULL); CGLDestroyContext(ctx); ctx = NULL; }
- (BOOL)prepare:(NSSize)pixels {
  if (broken) return NO;
  if (!ctx) [self open];
  if (broken) return NO;
  CGLSetCurrentContext(ctx); int W = MAX((int)pixels.width, 2), H = MAX((int)pixels.height, 2); if (W == w && H == h) return YES;
  [self freeTargets]; w = W; h = H;
  ch = (int)(h / 68.0 / 2 + 0.5) * 2; if (ch < 8) ch = h < 400 ? 4 : 8;
  cw = ch / 2; cols = (w + cw - 1) / cw; rows = (h + ch - 1) / ch; target(&ta, &fa, cols * 2, rows * 4, YES); target(&tb, &fb, cols, rows, NO);
  CGColorSpaceRef rgb = CGColorSpaceCreateWithName(kCGColorSpaceSRGB); CFTypeRef tag = CGColorSpaceCopyPropertyList(rgb); CGColorSpaceRelease(rgb);
  for (int i = 0; i < 3; i++) {
    surface[i] = IOSurfaceCreate((__bridge CFDictionaryRef)@{ (id)kIOSurfaceWidth: @(w), (id)kIOSurfaceHeight: @(h), (id)kIOSurfaceBytesPerElement: @4, (id)kIOSurfacePixelFormat: @((unsigned)'BGRA') });
    if (!surface[i]) { [self fail:@"no surface"]; break; }
    if (tag) IOSurfaceSetValue(surface[i], CFSTR("IOSurfaceColorSpace"), tag);
    glGenTextures(1, &out[i]); glBindTexture(GL_TEXTURE_RECTANGLE, out[i]);
    CGLError e = CGLTexImageIOSurface2D(ctx, GL_TEXTURE_RECTANGLE, GL_RGBA, w, h, GL_BGRA, GL_UNSIGNED_INT_8_8_8_8_REV, surface[i], 0); if (e) { [self fail:[NSString stringWithFormat:@"surface: %d", e]]; break; }
    params(GL_TEXTURE_RECTANGLE, GL_LINEAR, GL_LINEAR);
    glGenFramebuffers(1, &fo[i]); glBindFramebuffer(GL_FRAMEBUFFER, fo[i]); glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_RECTANGLE, out[i], 0);
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) { [self fail:@"framebuffer"]; break; }
  }
  if (tag) CFRelease(tag);
  return !broken;
}
- (void)pass:(int)k into:(GLuint)f width:(int)W height:(int)H time:(float)t names:(const char *const *)names textures:(const GLuint *)x count:(int)n {
  GLuint p = prog[k]; glBindFramebuffer(GL_FRAMEBUFFER, f); glViewport(0, 0, W, H); glUseProgram(p);
  glUniform1f(glGetUniformLocation(p, "uTime"), t); glUniform1iv(glGetUniformLocation(p, "uOrder"), PLACES, set.order); glUniform1i(glGetUniformLocation(p, "uRain"), set.rain);
  glUniform1i(glGetUniformLocation(p, "uIntro"), set.intro); glUniform1f(glGetUniformLocation(p, "uBlack"), set.black / 100.0f);
  glUniform2f(glGetUniformLocation(p, "uGrid"), cols, rows); glUniform2f(glGetUniformLocation(p, "uRes"), w, h); glUniform2f(glGetUniformLocation(p, "uCell"), cw, ch);
  for (int i = 0; i < n; i++) { glActiveTexture(GL_TEXTURE0 + (GLenum)i); glBindTexture(GL_TEXTURE_2D, x[i]); glUniform1i(glGetUniformLocation(p, names[i]), i); }
  glDrawArrays(GL_TRIANGLES, 0, 3); if (getenv("CANDELA_LOG")) { glFinish(); NSLog(@"CandelaASCII: pass %d", k); }
}
- (void)render:(double)t {
  static const char *const n0[] = { "uPlates", "uDepths", "uLight" }, *const n1[] = { "uScene", "uShape" }, *const n2[] = { "uScene", "uCells", "uAtlas", "uLogo", "uGlyphs" };
  GLuint x0[] = { tex[T_PLATES], tex[T_DEPTHS], tex[T_LIGHT] }, x1[] = { ta, tex[T_SHAPE] }, x2[] = { ta, tb, tex[T_ATLAS], tex[T_LOGO], tex[T_GLYPHS] };
  float f = (float)fmod(t, cycle(&set, NULL)); turn = (turn + 1) % 3;
  [self pass:0 into:fa width:cols * 2 height:rows * 4 time:f names:n0 textures:x0 count:3];
  glActiveTexture(GL_TEXTURE0); glBindTexture(GL_TEXTURE_2D, ta); glGenerateMipmap(GL_TEXTURE_2D);
  [self pass:1 into:fb width:cols height:rows time:f names:n1 textures:x1 count:2];
  [self pass:2 into:fo[turn] width:w height:h time:f names:n2 textures:x2 count:5];
  glFlush();
}
// for mac/test.m: one frame, rows from the bottom up, BGRA
- (NSData *)frameAt:(NSNumber *)t size:(NSValue *)size {
  if (![self prepare:size.sizeValue]) return nil;
  [self render:t.doubleValue]; NSMutableData *d = [NSMutableData dataWithLength:(NSUInteger)(w * h * 4)]; glReadPixels(0, 0, w, h, GL_BGRA, GL_UNSIGNED_INT_8_8_8_8_REV, d.mutableBytes);
  GLenum e = glGetError(); if (e) NSLog(@"CandelaASCII: gl error %x", e);
  return d;
}

// ---- life ----
- (BOOL)coversScreen { for (NSScreen *s in NSScreen.screens) if (self.bounds.size.width >= s.frame.size.width * 0.98 && self.bounds.size.height >= s.frame.size.height * 0.90) return YES; return NO; }   // isPreview is not reliable since macOS 14
- (void)startAnimation {
  [super startAnimation]; if (active) return;
  active = YES; set = loadSettings(); if (!running++) clock0 = CACurrentMediaTime() + 0.3;
}
- (void)stopAnimation {
  [super stopAnimation]; if (!active) return;
  active = NO; if (owner == (int)self.hash) { musicStop(); owner = 0; } if (!--running) musicStop();
  picture.contents = nil; [self freeAll];
}
// Since macOS 14 the system often leaves the view running behind the desktop: stop by ourselves, then end the empty host process.
- (void)willStop:(NSNotification *)n {
  (void)n; if (!active || ![self coversScreen]) return;
  goal = 0; __weak CandelaAsciiView *me = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{
    [me stopAnimation]; if (!running && [NSProcessInfo.processInfo.processName containsString:@"legacyScreenSaver"]) exit(0);
  });
}
- (void)animateOneFrame {
  if (!active || broken || self.bounds.size.width < 8) return;
  double k = self.window.backingScaleFactor ?: 1; k = MIN(k, MAX(1.0, 1600 / self.bounds.size.height));      // enough for the characters, easy for the fans
  if (![self prepare:NSMakeSize(round(self.bounds.size.width * k), round(self.bounds.size.height * k))]) return;
  if (!owner && [self coversScreen]) { owner = (int)self.hash; musicStart(&set); }
  [self render:MAX(CACurrentMediaTime() - clock0, 0)];
  picture.bounds = self.bounds; picture.position = CGPointMake(NSMidX(self.bounds), NSMidY(self.bounds)); picture.contents = (__bridge id)surface[turn];
}

// ---- settings window ----
- (BOOL)hasConfigureSheet { return YES; }
static NSTextField *label(NSString *s, CGFloat x, CGFloat y, CGFloat w, NSView *v) { NSTextField *t = [NSTextField labelWithString:s]; t.frame = NSMakeRect(x, y, w, 18); [v addSubview:t]; return t; }
- (NSButton *)button:(NSString *)s x:(CGFloat)x y:(CGFloat)y w:(CGFloat)bw to:(SEL)a in:(NSView *)v { NSButton *b = [NSButton buttonWithTitle:s target:self action:a]; b.frame = NSMakeRect(x, y, bw, 30); [v addSubview:b]; return b; }
- (NSArray<NSButton *> *)radios:(NSArray<NSString *> *)names y:(CGFloat)y to:(SEL)a in:(NSView *)v {
  NSMutableArray *r = [NSMutableArray array]; CGFloat x = 20; for (NSString *s in names) { NSButton *b = [NSButton radioButtonWithTitle:s target:self action:a]; [b sizeToFit]; b.frame = NSMakeRect(x, y, b.frame.size.width + 4, 20); x += b.frame.size.width + 14; [v addSubview:b]; [r addObject:b]; } return r;
}
- (NSWindow *)configureSheet {
  edit = loadSettings();
  if (!sheet) {
    sheet = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 420, 530) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:YES]; sheet.releasedWhenClosed = NO; sheet.title = @"Candela ASCII"; NSView *v = sheet.contentView;
    label(@"Появление логотипа", 20, 496, 380, v); logoB = [self radios:@[ @"Пятно света", @"Полёт" ] y:472 to:@selector(pickLogo:) in:v];
    label(@"Переход между сценами", 20, 442, 380, v); moveB = [self radios:@[ @"Кроссдиссолв", @"Дождь", @"Чёрный дождь" ] y:418 to:@selector(pickMove:) in:v];
    label(@"Чёрные символы", 20, 388, 120, v); blackS = [NSSlider sliderWithValue:0 minValue:0 maxValue:90 target:self action:@selector(slide:)]; blackS.frame = NSMakeRect(145, 385, 200, 24); [v addSubview:blackS]; blackT = label(@"", 355, 388, 50, v);
    label(@"Порядок сцен", 20, 354, 380, v);
    NSScrollView *sc = [[NSScrollView alloc] initWithFrame:NSMakeRect(20, 118, 260, 230)]; sc.hasVerticalScroller = YES; sc.borderType = NSBezelBorder; table = [[NSTableView alloc] initWithFrame:sc.bounds];
    NSTableColumn *c = [[NSTableColumn alloc] initWithIdentifier:@"n"]; c.width = 235; [table addTableColumn:c]; table.headerView = nil; table.dataSource = self; table.delegate = self; table.allowsEmptySelection = NO; sc.documentView = table; [v addSubview:sc];
    up = [self button:@"Выше" x:290 y:316 w:114 to:@selector(moveUp1:) in:v]; down = [self button:@"Ниже" x:290 y:284 w:114 to:@selector(moveDown1:) in:v]; [self button:@"Сбросить" x:290 y:116 w:114 to:@selector(resetOrder:) in:v];
    soundB = [NSButton checkboxWithTitle:@"Музыка" target:self action:@selector(pickSound:)]; soundB.frame = NSMakeRect(20, 76, 110, 20); [v addSubview:soundB];
    volS = [NSSlider sliderWithValue:0 minValue:0 maxValue:100 target:self action:@selector(slide:)]; volS.frame = NSMakeRect(145, 74, 200, 24); [v addSubview:volS]; volT = label(@"", 355, 77, 50, v);
    NSButton *cancel = [self button:@"Отмена" x:200 y:18 w:100 to:@selector(cancel:) in:v]; cancel.keyEquivalent = @"\e"; NSButton *ok = [self button:@"OK" x:304 y:18 w:100 to:@selector(ok:) in:v]; ok.keyEquivalent = @"\r";
  }
  [table reloadData]; [table selectRowIndexes:[NSIndexSet indexSetWithIndex:0] byExtendingSelection:NO]; blackS.integerValue = edit.black; volS.integerValue = edit.volume; [self showEdit]; return sheet;
}
- (void)showEdit {
  for (NSButton *b in logoB) b.state = (int)[logoB indexOfObject:b] == edit.intro; for (NSButton *b in moveB) b.state = (int)[moveB indexOfObject:b] == edit.rain; soundB.state = edit.sound;
  blackT.stringValue = [NSString stringWithFormat:@"%d %%", edit.black]; volT.stringValue = [NSString stringWithFormat:@"%d %%", edit.volume]; NSInteger r = table.selectedRow; up.enabled = r > 0; down.enabled = r >= 0 && r < PLACES - 1;
}
- (void)pickLogo:(NSButton *)b { edit.intro = (int)[logoB indexOfObject:b]; [self showEdit]; }
- (void)pickMove:(NSButton *)b { edit.rain = (int)[moveB indexOfObject:b]; [self showEdit]; }
- (void)pickSound:(NSButton *)b { edit.sound = b.state == NSControlStateValueOn; }
- (void)slide:(NSSlider *)s { if (s == blackS) { edit.black = (int)round(s.doubleValue / 5) * 5; edit.rain = 2; } else { edit.volume = (int)round(s.doubleValue / 5) * 5; edit.sound = 1; } [self showEdit]; }
- (void)move:(int)d { NSInteger r = table.selectedRow, to = r + d; if (r < 0 || to < 0 || to >= PLACES) return; int x = edit.order[r]; edit.order[r] = edit.order[to]; edit.order[to] = x; [table reloadData]; [table selectRowIndexes:[NSIndexSet indexSetWithIndex:(NSUInteger)to] byExtendingSelection:NO]; [table scrollRowToVisible:to]; [self showEdit]; }
- (void)moveUp1:(id)s { (void)s; [self move:-1]; }
- (void)moveDown1:(id)s { (void)s; [self move:1]; }
- (void)resetOrder:(id)s { (void)s; for (int i = 0; i < PLACES; i++) edit.order[i] = i; [table reloadData]; [self showEdit]; }
- (NSInteger)numberOfRowsInTableView:(NSTableView *)t { (void)t; return PLACES; }
- (NSView *)tableView:(NSTableView *)t viewForTableColumn:(NSTableColumn *)c row:(NSInteger)r { (void)t; (void)c; return [NSTextField labelWithString:[NSString stringWithFormat:@"%ld.  %@", (long)r + 1, NAMES[edit.order[r]]]]; }
- (void)tableViewSelectionDidChange:(NSNotification *)n { (void)n; [self showEdit]; }
- (void)close { NSWindow *p = sheet.sheetParent; if (p) [p endSheet:sheet]; else [sheet close]; }
- (void)cancel:(id)s { (void)s; [self close]; }
- (void)ok:(id)s { (void)s; saveSettings(edit); set = loadSettings(); if (active) clock0 = CACurrentMediaTime(); [self close]; }
@end
