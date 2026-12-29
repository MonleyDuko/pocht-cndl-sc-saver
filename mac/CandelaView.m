// CANDELA ASCII - macOS screen saver. Renders with Metal into IOSurfaces that Core Animation shows,
// so it does not depend on how the system hosts the view.
#import <ScreenSaver/ScreenSaver.h>
#import <QuartzCore/QuartzCore.h>
#import <IOSurface/IOSurface.h>
#import <AudioToolbox/AudioToolbox.h>
#import <Metal/Metal.h>
#include <stdatomic.h>
#include <arpa/inet.h>
#include <sys/socket.h>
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
typedef struct { float grid[2], res[2], cell[2], time, black; int rain, intro, pad[2], order[PLACES][4]; } Params;   // the block in mac/shaders.sh

// ---- settings ----
typedef struct { int order[PLACES], intro, rain, black, sound, volume, keys; } Settings;   // black, volume: percent
static ScreenSaverDefaults *store(void) { return [ScreenSaverDefaults defaultsForModuleWithName:@"local.candela.ascii"]; }
static Settings loadSettings(void) {
  ScreenSaverDefaults *d = store(); [d synchronize];
  [d registerDefaults:@{ @"Order": @"ABCDEFGHIJKLMN", @"Logo": @0, @"Transition": @0, @"Black": @50, @"Sound": @YES, @"Volume": @25, @"Keys": @YES }];
  Settings s; NSString *o = [d stringForKey:@"Order"]; int seen = 0;
  if (o.length == PLACES) for (int i = 0; i < PLACES; i++) { s.order[i] = [o characterAtIndex:(NSUInteger)i] - 'A'; if (s.order[i] >= 0 && s.order[i] < PLACES) seen |= 1 << s.order[i]; }
  if (seen != (1 << PLACES) - 1) for (int i = 0; i < PLACES; i++) s.order[i] = i;
  s.intro = [d integerForKey:@"Logo"] == 1; s.rain = (int)MIN(MAX([d integerForKey:@"Transition"], 0), 2); s.black = (int)MIN(MAX([d integerForKey:@"Black"], 0), 90);
  s.sound = [d boolForKey:@"Sound"]; s.volume = (int)MIN(MAX([d integerForKey:@"Volume"], 0), 100); s.keys = [d boolForKey:@"Keys"]; return s;
}
static void saveSettings(Settings s) {
  ScreenSaverDefaults *d = store(); NSMutableString *o = [NSMutableString string]; for (int i = 0; i < PLACES; i++) [o appendFormat:@"%c", 'A' + s.order[i]];
  [d setObject:o forKey:@"Order"]; [d setInteger:s.intro forKey:@"Logo"]; [d setInteger:s.rain forKey:@"Transition"]; [d setInteger:s.black forKey:@"Black"];
  [d setBool:s.sound != 0 forKey:@"Sound"]; [d setInteger:s.volume forKey:@"Volume"]; [d setBool:s.keys != 0 forKey:@"Keys"]; [d synchronize];
}
static double cycle(const Settings *s, float *mids) {             // the same formula as setup() in common.glsl
  double m = 23.5; for (int i = 0; i < PLACES; i++) { if (i) m += MAX(17.0, 16 + 0.07 * fabs((double)AZ[s->order[i]] - AZ[s->order[i - 1]])); if (mids) mids[i] = (float)m; }
  return m + 14 + OUTRO;
}

// ---- one clock for all screens ----
static double clock0; static int running;

// ---- is the screen saver really on? Since macOS 14 the system keeps hidden full-size copies of the view running while it is off ----
static BOOL saverOn;
static BOOL engineRuns(void) { for (NSRunningApplication *a in NSWorkspace.sharedWorkspace.runningApplications) if ([a.bundleIdentifier isEqual:@"com.apple.ScreenSaver.Engine"]) return YES; return NO; }
static BOOL justLooking(void) { return !saverOn && [NSProcessInfo.processInfo.processName containsString:@"legacyScreenSaver"]; }   // the small preview, or a hidden copy
static BOOL settingsInFront(void) { return [NSWorkspace.sharedWorkspace.frontmostApplication.bundleIdentifier isEqual:@"com.apple.systempreferences"]; }
static __weak id newest;                                           // of the hidden copies only the last one can be seen in System Settings
#define FIRST_SCENE 20                                             // seconds: the lantern of the first scene, as in thumbnail.png

// ---- music: computed about 0.2 s ahead of the picture ----
#define PIECE 2048
#define PIECES 5
static AudioQueueRef queue; static float gain; static _Atomic float goal; static double musicLen; static int owner; static _Atomic int waiting;
static BOOL demoSound; static double demoZero;                     // the music of the live picture in the options, by its own clock
static float loudness(int volume) { return (float)volume * (float)volume / 3600; }
static void fill(void *u, AudioQueueRef q, AudioQueueBufferRef b) {
  (void)u; static float l[PIECE], r[PIECE]; float *o = b->mAudioData, to = goal; int ahead = atomic_fetch_sub(&waiting, 1) - 1;
  double t = CACurrentMediaTime() - (demoSound ? demoZero : clock0) + MAX(ahead, 0) * (PIECE / 44100.0); musicRender(fmod(MAX(t, 0), musicLen), l, r, PIECE);
  for (int i = 0; i < PIECE; i++) { gain += (to - gain) * (to > 0 ? 0.0003f : 0.0012f); o[i * 2] = l[i] * gain; o[i * 2 + 1] = r[i] * gain; }
  b->mAudioDataByteSize = PIECE * 8; if (!AudioQueueEnqueueBuffer(q, b, 0, NULL)) atomic_fetch_add(&waiting, 1);
}
static void musicStart(const Settings *s) {
  if (queue || !s->sound || !s->volume) return;
  float mids[PLACES]; musicLen = cycle(s, mids); musicInit(44100, s->rain + 4 * s->intro + 8 * OUTRO); for (int i = 0; i < PLACES; i++) musicPlace(i, s->order[i], mids[i]);
  AudioStreamBasicDescription f = { 44100, kAudioFormatLinearPCM, kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked, 8, 1, 8, 2, 32, 0 };
  if (AudioQueueNewOutput(&f, fill, NULL, NULL, NULL, 0, &queue)) { queue = NULL; return; }                              // a thread of its own
  gain = 0; goal = loudness(s->volume); waiting = PIECES;
  for (int i = 0; i < PIECES; i++) { AudioQueueBufferRef b; if (AudioQueueAllocateBuffer(queue, PIECE * 8, &b)) continue; memset(b->mAudioData, 0, PIECE * 8); b->mAudioDataByteSize = PIECE * 8; AudioQueueEnqueueBuffer(queue, b, 0, NULL); }
  if (AudioQueueStart(queue, NULL)) { AudioQueueDispose(queue, true); queue = NULL; }
}
static void musicStop(void) { if (!queue) return; AudioQueueRef q = queue; queue = NULL; AudioQueueStop(q, true); AudioQueueDispose(q, true); }

// ---- light of the keyboard: a MacBook has one white light for all keys, it breathes with the brightest places of the picture. Sent to the helper, see mac/keys.m ----
static BOOL keysLit;
static void keysSend(float v) {
  static int s = -1; if (s < 0) s = socket(AF_INET, SOCK_DGRAM, 0);
  struct sockaddr_in a = { .sin_family = AF_INET, .sin_port = htons(47317), .sin_addr.s_addr = htonl(INADDR_LOOPBACK) }; char m[16]; int n = snprintf(m, sizeof m, "%.3f", (double)v);
  if (s >= 0) sendto(s, m, (size_t)n, MSG_DONTWAIT, (struct sockaddr *)&a, sizeof a);      // nobody listens: nothing happens
}
static void keysEnd(void) { if (keysLit) keysSend(-1); keysLit = NO; }                     // the helper gives the old light back
static int darker(const void *a, const void *b) { float x = *(const float *)a, y = *(const float *)b; return (x < y) - (x > y); }
static void keysLook(IOSurfaceRef s, int w, int h) {              // about 30 times per second
  static double last; static float low, high; double now = CACurrentMediaTime(), gone = now - last; if (gone < 0.030) return;
  last = now; enum { X = 22, Y = 9, STEP = 7 }; float cell[X * Y] = { 0 }; int n[X * Y] = { 0 };
  if (IOSurfaceLock(s, kIOSurfaceLockReadOnly, NULL)) return;
  const unsigned char *p = IOSurfaceGetBaseAddress(s); size_t line = IOSurfaceGetBytesPerRow(s);
  for (int y = 0; y < h; y += STEP) for (int x = 0; x < w; x += STEP) { const unsigned char *q = p + (size_t)y * line + x * 4; int c = y * Y / h * X + x * X / w; cell[c] += (q[2] * 0.30f + q[1] * 0.59f + q[0] * 0.11f) / 255; n[c]++; }
  IOSurfaceUnlock(s, kIOSurfaceLockReadOnly, NULL);
  for (int i = 0; i < X * Y; i++) if (n[i]) cell[i] /= n[i];
  qsort(cell, X * Y, sizeof *cell, darker); float v = 0; for (int i = 0; i < 10; i++) v += cell[i] / 10;       // the lantern and what it lights: 0.1 to 0.6
  // The picture itself hardly changes within a scene, on the keys nobody would see it. So its light is stretched to the range of the last seconds and joined by a slow breath of about 4 s with a little flicker
  float k = keysLit ? (float)MIN(gone / 2.5, 1.0) : 1; if (!keysLit) low = high = v;
  low = MIN(v, low + (v - low) * k); high = MAX(v, high + (v - high) * k); keysLit = YES;
  double breath = 0.5 + 0.5 * sin(1.75 * now + 0.9 * sin(0.37 * now)) + 0.14 * sin(10.7 * now) * sin(1.45 * now), y = 0.68 * breath + 0.32 * (v - low) / MAX(high - low, 0.04f);
  y = MIN(MAX((y - 0.06) / 0.80, 0), 1); y = y * y * (3 - 2 * y); keysSend((float)((0.02 + 0.98 * pow(y, 1.5)) * MIN(v / 0.12f, 1)));      // from almost dark to full light, dark with a dark picture
}

// ---- picture ----
@interface CandelaAsciiView : ScreenSaverView <NSTableViewDataSource, NSTableViewDelegate>
@end
@implementation CandelaAsciiView {
  id<MTLDevice> gpu; id<MTLCommandQueue> commands; id<MTLRenderPipelineState> prog[3]; id<MTLSamplerState> sharp, smooth, letters;
  id<MTLTexture> tex[T_COUNT], ta, tb, out[3]; IOSurfaceRef surface[3];
  int w, h, cw, ch, cols, rows, turn, busy, life, frames; BOOL broken, active; Settings set; CALayer *picture;
  CandelaAsciiView *look; BOOL demo; double zero;                  // the live picture in the options is a view of its own with its own clock
  NSWindow *sheet; NSPanel *panel; NSArray<NSNumber *> *under; NSTimer *watch; int asked; Settings edit; NSTableView *table; NSArray<NSButton *> *logoB, *moveB; NSSlider *blackS, *volS; NSTextField *blackT, *volT; NSButton *soundB, *keysB, *up, *down;
}
- (instancetype)initWithFrame:(NSRect)frame isPreview:(BOOL)preview {
  if (!(self = [super initWithFrame:frame isPreview:preview])) return nil;
  self.animationTimeInterval = 1.0 / 60; self.wantsLayer = YES; self.layer.backgroundColor = NSColor.blackColor.CGColor;
  picture = [CALayer layer]; picture.actions = @{ @"contents": NSNull.null, @"bounds": NSNull.null, @"position": NSNull.null }; picture.backgroundColor = NSColor.blackColor.CGColor;
  picture.transform = CATransform3DMakeScale(1, -1, 1); [self.layer addSublayer:picture]; set = loadSettings();                       // the first row of a picture is its bottom, as in the browser
  NSDistributedNotificationCenter *n = NSDistributedNotificationCenter.defaultCenter;
  [n addObserver:self selector:@selector(willStop:) name:@"com.apple.screensaver.willstop" object:nil suspensionBehavior:NSNotificationSuspensionBehaviorDeliverImmediately];
  for (NSString *k in @[ @"didstart", @"willstop", @"didstop", @"willstart" ]) [n addObserver:self selector:@selector(heard:) name:[@"com.apple.screensaver." stringByAppendingString:k] object:nil suspensionBehavior:NSNotificationSuspensionBehaviorDeliverImmediately];
  return self;
}
- (void)heard:(NSNotification *)n {
  BOOL on = [n.name hasSuffix:@"start"]; if (on) picture.contents = nil; if (on && demoSound) { musicStop(); demoSound = NO; owner = 0; } if (on == saverOn) return;                  // every view hears it
  saverOn = on; if (on) { clock0 = CACurrentMediaTime() + 0.3; return; }                 // the show begins with the logo
  keysEnd(); goal = 0; dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{ if (!saverOn) { musicStop(); owner = 0; } });
}
- (void)dealloc { [NSDistributedNotificationCenter.defaultCenter removeObserver:self]; [watch invalidate]; [look stopAnimation]; [panel close]; [self freeAll]; }
- (BOOL)isOpaque { return YES; }
- (void)drawRect:(NSRect)r { [NSColor.blackColor set]; NSRectFill(r); }

- (void)fail:(NSString *)what { broken = YES; NSLog(@"CandelaASCII: %@", what); }
- (id<MTLRenderPipelineState>)program:(NSString *)name format:(MTLPixelFormat)format {
  NSString *path = [[NSBundle bundleForClass:CandelaAsciiView.class] pathForResource:name ofType:@"metal"]; NSError *e = nil;
  NSString *text = path ? [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:&e] : nil; if (!text) { [self fail:[NSString stringWithFormat:@"no shader %@", name]]; return nil; }
  text = [text stringByAppendingString:@"\nvertex float4 corner(uint i [[vertex_id]]) { return float4(float2((i << 1) & 2, i & 2) * 2.0 - 1.0, 0.0, 1.0); }\n"];
  MTLRenderPipelineDescriptor *d = [MTLRenderPipelineDescriptor new]; id<MTLLibrary> l = [gpu newLibraryWithSource:text options:nil error:&e];
  d.vertexFunction = [l newFunctionWithName:@"corner"]; d.fragmentFunction = [l newFunctionWithName:[name stringByAppendingString:@"Main"]]; d.colorAttachments[0].pixelFormat = format;
  id<MTLRenderPipelineState> p = d.fragmentFunction ? [gpu newRenderPipelineStateWithDescriptor:d error:&e] : nil;
  if (!p) [self fail:[NSString stringWithFormat:@"shader %@: %@", name, e]]; return p;
}
- (id<MTLSamplerState>)sampler:(MTLSamplerMinMagFilter)f mip:(MTLSamplerMipFilter)m max:(float)lod {
  MTLSamplerDescriptor *d = [MTLSamplerDescriptor new]; d.minFilter = d.magFilter = f; d.mipFilter = m; d.lodMaxClamp = lod; return [gpu newSamplerStateWithDescriptor:d];     // edges are clamped by default
}
- (id<MTLTexture>)picture:(int)W height:(int)H format:(MTLPixelFormat)f mip:(BOOL)mip target:(BOOL)to {
  MTLTextureDescriptor *d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:f width:(NSUInteger)W height:(NSUInteger)H mipmapped:mip];
  d.usage = MTLTextureUsageShaderRead | (to ? MTLTextureUsageRenderTarget : 0); if (to) d.storageMode = MTLStorageModePrivate; return [gpu newTextureWithDescriptor:d];
}
- (void)open {
  gpu = MTLCreateSystemDefaultDevice(); if (!gpu) { [self fail:@"no Metal"]; return; }
  if (getenv("CANDELA_LOG")) NSLog(@"CandelaASCII: %@", gpu.name);
  commands = [gpu newCommandQueue]; sharp = [self sampler:MTLSamplerMinMagFilterNearest mip:MTLSamplerMipFilterNotMipmapped max:0];
  smooth = [self sampler:MTLSamplerMinMagFilterLinear mip:MTLSamplerMipFilterLinear max:FLT_MAX]; letters = [self sampler:MTLSamplerMinMagFilterLinear mip:MTLSamplerMipFilterLinear max:3];
  prog[0] = [self program:@"scene" format:MTLPixelFormatRGBA8Unorm]; prog[1] = [self program:@"cells" format:MTLPixelFormatRGBA8Unorm]; prog[2] = [self program:@"screen" format:MTLPixelFormatBGRA8Unorm];
  if (broken) return;
  NSBundle *b = [NSBundle bundleForClass:CandelaAsciiView.class]; id<MTLCommandBuffer> c = [commands commandBuffer]; id<MTLBlitCommandEncoder> m = [c blitCommandEncoder];
  for (int i = 0; i < T_COUNT && !broken; i++) {
    NSString *path = [b pathForResource:FILES[i] ofType:nil]; NSData *d = path ? [NSData dataWithContentsOfFile:path] : nil; int iw, ih, k = 0;
    if (d) stbi_info_from_memory(d.bytes, (int)d.length, &iw, &ih, &k);
    unsigned char *px = k ? stbi_load_from_memory(d.bytes, (int)d.length, &iw, &ih, &k, k == 1 ? 1 : 4) : NULL;                  // there is no 24-bit format in Metal
    if (!px) { [self fail:[@"cannot read " stringByAppendingString:FILES[i]]]; break; }
    BOOL grey = k == 1; if (i == T_SHAPE) { iw /= 4; grey = NO; }                                                              // 95 x 2 RGBA packed into a grey picture
    tex[i] = [self picture:iw height:ih format:grey ? MTLPixelFormatR8Unorm : MTLPixelFormatRGBA8Unorm mip:i != T_SHAPE target:NO];
    if (tex[i]) [tex[i] replaceRegion:MTLRegionMake2D(0, 0, (NSUInteger)iw, (NSUInteger)ih) mipmapLevel:0 withBytes:px bytesPerRow:(NSUInteger)iw * (grey ? 1 : 4)]; else [self fail:@"no memory for pictures"];
    stbi_image_free(px); if (tex[i].mipmapLevelCount > 1) [m generateMipmapsForTexture:tex[i]];
  }
  [m endEncoding]; [c commit];
}
- (void)freeTargets { ta = tb = nil; for (int i = 0; i < 3; i++) { out[i] = nil; if (surface[i]) { CFRelease(surface[i]); surface[i] = NULL; } } w = h = 0; }
- (void)freeAll {
  life++; busy = 0; [self freeTargets]; for (int i = 0; i < T_COUNT; i++) tex[i] = nil;
  for (int i = 0; i < 3; i++) prog[i] = nil; sharp = smooth = letters = nil; commands = nil; gpu = nil;
}
- (BOOL)prepare:(NSSize)pixels {
  if (broken) return NO;
  if (!gpu) [self open];
  if (broken) return NO;
  int W = MAX((int)pixels.width, 2), H = MAX((int)pixels.height, 2); if (W == w && H == h) return YES;
  [self freeTargets]; life++; busy = 0; w = W; h = H;
  ch = (int)(h / 68.0 / 2 + 0.5) * 2; if (ch < 8) ch = h < 400 ? 4 : 8;
  cw = ch / 2; cols = (w + cw - 1) / cw; rows = (h + ch - 1) / ch;
  ta = [self picture:cols * 2 height:rows * 4 format:MTLPixelFormatRGBA8Unorm mip:YES target:YES]; tb = [self picture:cols height:rows format:MTLPixelFormatRGBA8Unorm mip:NO target:YES];
  CGColorSpaceRef rgb = CGColorSpaceCreateWithName(kCGColorSpaceSRGB); CFTypeRef tag = CGColorSpaceCopyPropertyList(rgb); CGColorSpaceRelease(rgb);
  size_t line = IOSurfaceAlignProperty(kIOSurfaceBytesPerRow, (size_t)w * 4); MTLTextureDescriptor *d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:(NSUInteger)w height:(NSUInteger)h mipmapped:NO];
  d.usage = MTLTextureUsageRenderTarget;
  for (int i = 0; i < 3; i++) {
    surface[i] = IOSurfaceCreate((__bridge CFDictionaryRef)@{ (id)kIOSurfaceWidth: @(w), (id)kIOSurfaceHeight: @(h), (id)kIOSurfaceBytesPerElement: @4, (id)kIOSurfaceBytesPerRow: @(line), (id)kIOSurfacePixelFormat: @((unsigned)'BGRA') });
    if (surface[i] && tag) IOSurfaceSetValue(surface[i], CFSTR("IOSurfaceColorSpace"), tag);
    out[i] = surface[i] ? [gpu newTextureWithDescriptor:d iosurface:surface[i] plane:0] : nil;
  }
  if (tag) CFRelease(tag);
  if (!ta || !tb || !out[0] || !out[1] || !out[2]) [self fail:@"no memory for the picture"];
  return !broken;
}
- (void)pass:(int)k into:(id<MTLTexture>)to params:(const Params *)p textures:(NSArray<id<MTLTexture>> *)x samplers:(NSArray<id<MTLSamplerState>> *)how commands:(id<MTLCommandBuffer>)c {
  MTLRenderPassDescriptor *d = [MTLRenderPassDescriptor renderPassDescriptor]; d.colorAttachments[0].texture = to; d.colorAttachments[0].loadAction = MTLLoadActionDontCare; d.colorAttachments[0].storeAction = MTLStoreActionStore;
  id<MTLRenderCommandEncoder> e = [c renderCommandEncoderWithDescriptor:d]; [e setRenderPipelineState:prog[k]]; [e setFragmentBytes:p length:sizeof *p atIndex:15];
  for (NSUInteger i = 0; i < x.count; i++) { [e setFragmentTexture:x[i] atIndex:i]; [e setFragmentSamplerState:how[i] atIndex:i]; }
  [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3]; [e endEncoding];
}
// Draws the next surface; the caller commits.
- (id<MTLCommandBuffer>)render:(double)t {
  Params p = { { cols, rows }, { w, h }, { cw, ch }, (float)fmod(t, cycle(&set, NULL)), set.black / 100.0f, set.rain, set.intro, { 0 }, { { 0 } } }; for (int i = 0; i < PLACES; i++) p.order[i][0] = set.order[i];
  id<MTLCommandBuffer> c = [commands commandBuffer]; turn = (turn + 1) % 3;
  [self pass:0 into:ta params:&p textures:@[ tex[T_PLATES], tex[T_DEPTHS], tex[T_LIGHT] ] samplers:@[ smooth, smooth, smooth ] commands:c];
  id<MTLBlitCommandEncoder> m = [c blitCommandEncoder]; [m generateMipmapsForTexture:ta]; [m endEncoding];
  [self pass:1 into:tb params:&p textures:@[ ta, tex[T_SHAPE] ] samplers:@[ smooth, sharp ] commands:c];
  [self pass:2 into:out[turn] params:&p textures:@[ ta, tb, tex[T_LOGO], tex[T_ATLAS], tex[T_GLYPHS] ] samplers:@[ smooth, sharp, smooth, letters, smooth ] commands:c];
  return c;
}
// for mac/test.m: one frame, rows from the bottom up, BGRA
- (NSData *)frameAt:(NSNumber *)t size:(NSValue *)size {
  if (![self prepare:size.sizeValue]) return nil;
  id<MTLCommandBuffer> c = [self render:t.doubleValue]; if (out[turn].storageMode == MTLStorageModeManaged) { id<MTLBlitCommandEncoder> m = [c blitCommandEncoder]; [m synchronizeResource:out[turn]]; [m endEncoding]; }
  [c commit]; [c waitUntilCompleted]; if (c.error) { NSLog(@"CandelaASCII: %@", c.error); return nil; }
  NSMutableData *d = [NSMutableData dataWithLength:(NSUInteger)(w * h * 4)]; IOSurfaceRef s = surface[turn]; IOSurfaceLock(s, kIOSurfaceLockReadOnly, NULL);
  for (int y = 0; y < h; y++) memcpy((char *)d.mutableBytes + y * w * 4, (char *)IOSurfaceGetBaseAddress(s) + (size_t)y * IOSurfaceGetBytesPerRow(s), (size_t)w * 4);
  IOSurfaceUnlock(s, kIOSurfaceLockReadOnly, NULL); return d;
}

// ---- life ----
- (BOOL)coversScreen { for (NSScreen *s in NSScreen.screens) if (self.bounds.size.width >= s.frame.size.width * 0.98 && self.bounds.size.height >= s.frame.size.height * 0.90) return YES; return NO; }   // isPreview is not reliable since macOS 14
// After "Options" System Settings makes a new copy for its preview and never starts it: give it at least one picture.
- (void)viewDidMoveToWindow {
  [super viewDidMoveToWindow]; if (demo || !self.window || !justLooking()) return;
  newest = self; __weak CandelaAsciiView *me = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{ CandelaAsciiView *v = me; if (v && v.window && !v->active && justLooking()) { if (!running) clock0 = CACurrentMediaTime() - FIRST_SCENE; [v oneFrame]; } });
}
- (void)startAnimation {
  [super startAnimation]; if (active) return;
  active = YES; set = loadSettings(); if (!saverOn) saverOn = engineRuns(); if (saverOn) picture.contents = nil; else if (!demo) newest = self; if (!running++) clock0 = CACurrentMediaTime() + (justLooking() ? -FIRST_SCENE : 0.3);
}
- (void)stopAnimation {
  [super stopAnimation]; if (!active) return;
  if (getenv("CANDELA_LOG")) NSLog(@"CandelaASCII: %d frames shown", frames);
  if (demo || owner == (int)self.hash) keysEnd();
  active = NO; if (owner == (int)self.hash) { musicStop(); owner = 0; demoSound = NO; } if (!--running) musicStop();
  picture.contents = nil; frames = 0; [self freeAll];
}
// Since macOS 14 the system often leaves the view running behind the desktop: stop by ourselves, then end the empty host process.
- (void)willStop:(NSNotification *)n {
  (void)n; if (!active || ![self coversScreen]) return;
  goal = 0; __weak CandelaAsciiView *me = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{
    [me stopAnimation]; if (!running && [NSProcessInfo.processInfo.processName containsString:@"legacyScreenSaver"]) exit(0);
  });
}
- (void)animateOneFrame { if (active) [self oneFrame]; }
- (void)oneFrame {
  if (broken || self.bounds.size.width < 8) return;
  double k = self.window.backingScaleFactor ?: 1; k = MIN(k, MAX(1.0, 1600 / self.bounds.size.height));      // enough for the characters, easy for the fans
  if (![self prepare:NSMakeSize(round(self.bounds.size.width * k), round(self.bounds.size.height * k))]) return;
  if (saverOn && !owner && [self coversScreen]) { owner = (int)self.hash; musicStart(&set); }
  if (justLooking() && self.window.level < 0 && frames && (newest != self || !settingsInFront())) return;   // a hidden copy: one picture is enough; System Settings shows it as the preview
  if (busy) return;                                              // the last frame is still being drawn: skip one, do not queue
  picture.bounds = self.bounds; picture.position = CGPointMake(NSMidX(self.bounds), NSMidY(self.bounds));
  id<MTLCommandBuffer> c = [self render:MAX(CACurrentMediaTime() - (demo ? zero : clock0), 0)]; id shown = (__bridge id)surface[turn]; int mine = life; busy = 1; __weak CandelaAsciiView *me = self;
  [c addCompletedHandler:^(id<MTLCommandBuffer> done) { NSError *e = done.error; dispatch_async(dispatch_get_main_queue(), ^{ [me show:shown life:mine error:e]; }); }]; [c commit];
}
- (void)show:(id)frame life:(int)mine error:(NSError *)e {
  if (mine != life) return;                                      // stopped or resized meanwhile
  busy = 0; frames++; if (e) { NSLog(@"CandelaASCII: %@", e); return; }
  picture.contents = frame;
  if (active && (demo ? !saverOn : saverOn && owner == (int)self.hash)) { if (set.keys) keysLook((__bridge IOSurfaceRef)frame, w, h); else keysEnd(); }
}

// ---- settings window ----
- (BOOL)hasConfigureSheet { return YES; }
static NSTextField *label(NSString *s, CGFloat x, CGFloat y, CGFloat w, NSView *v) { NSTextField *t = [NSTextField labelWithString:s]; t.frame = NSMakeRect(x, y, w, 18); [v addSubview:t]; return t; }
- (NSButton *)button:(NSString *)s x:(CGFloat)x y:(CGFloat)y w:(CGFloat)bw to:(SEL)a in:(NSView *)v { NSButton *b = [NSButton buttonWithTitle:s target:self action:a]; b.frame = NSMakeRect(x, y, bw, 30); [v addSubview:b]; return b; }
- (NSArray<NSButton *> *)radios:(NSArray<NSString *> *)names y:(CGFloat)y to:(SEL)a in:(NSView *)v {
  NSMutableArray *r = [NSMutableArray array]; CGFloat x = 20; for (NSString *s in names) { NSButton *b = [NSButton radioButtonWithTitle:s target:self action:a]; [b sizeToFit]; b.frame = NSMakeRect(x, y, b.frame.size.width + 4, 20); x += b.frame.size.width + 14; [v addSubview:b]; [r addObject:b]; } return r;
}
// Since macOS 26 System Settings shows the sheet of a saver only until its screen saver window has been closed once; later sheets never reach the screen.
// So the system gets an empty sheet, which is ended at once, and the options are a panel of their own (the way ASCII Reef does it, github.com/a0s/ascii-reef).
- (NSWindow *)configureSheet {
  edit = loadSettings();
  if (!sheet) {
    sheet = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 1, 1) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:YES]; sheet.releasedWhenClosed = NO; sheet.alphaValue = 0; sheet.hasShadow = NO; sheet.ignoresMouseEvents = YES;
    NSSize a = NSScreen.mainScreen.visibleFrame.size; CGFloat side = floor(MIN(1100, MAX(360, a.width - 460))), tall = floor(MIN(740, MAX(530, a.height - 70)));   // the live picture, left of the controls
    panel = [[NSPanel alloc] initWithContentRect:NSMakeRect(0, 0, side + 420, tall) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskNonactivatingPanel backing:NSBackingStoreBuffered defer:NO];
    panel.releasedWhenClosed = NO; panel.hidesOnDeactivate = NO; panel.title = @"Candela ASCII"; panel.contentMinSize = NSMakeSize(780, 530);
    look = [[CandelaAsciiView alloc] initWithFrame:NSMakeRect(0, 0, side, tall) isPreview:YES]; look->demo = YES; look.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable; [panel.contentView addSubview:look];
    NSView *v = [[NSView alloc] initWithFrame:NSMakeRect(side, tall - 530, 420, 530)]; v.autoresizingMask = NSViewMinXMargin | NSViewMinYMargin; [panel.contentView addSubview:v];
    label(@"Появление логотипа", 20, 496, 380, v); logoB = [self radios:@[ @"Пятно света", @"Полёт" ] y:472 to:@selector(pickLogo:) in:v];
    label(@"Переход между сценами", 20, 442, 380, v); moveB = [self radios:@[ @"Кроссдиссолв", @"Дождь", @"Чёрный дождь" ] y:418 to:@selector(pickMove:) in:v];
    label(@"Чёрные символы", 20, 388, 120, v); blackS = [NSSlider sliderWithValue:0 minValue:0 maxValue:90 target:self action:@selector(slide:)]; blackS.frame = NSMakeRect(145, 385, 200, 24); [v addSubview:blackS]; blackT = label(@"", 355, 388, 50, v);
    label(@"Порядок сцен", 20, 354, 380, v);
    NSScrollView *sc = [[NSScrollView alloc] initWithFrame:NSMakeRect(20, 118, 260, 230)]; sc.hasVerticalScroller = YES; sc.borderType = NSBezelBorder; table = [[NSTableView alloc] initWithFrame:sc.bounds];
    NSTableColumn *c = [[NSTableColumn alloc] initWithIdentifier:@"n"]; c.width = 235; [table addTableColumn:c]; table.headerView = nil; table.dataSource = self; table.delegate = self; table.allowsEmptySelection = NO; sc.documentView = table; [v addSubview:sc];
    up = [self button:@"Выше" x:290 y:316 w:114 to:@selector(moveUp1:) in:v]; down = [self button:@"Ниже" x:290 y:284 w:114 to:@selector(moveDown1:) in:v]; [self button:@"Сбросить" x:290 y:116 w:114 to:@selector(resetOrder:) in:v];
    soundB = [NSButton checkboxWithTitle:@"Музыка" target:self action:@selector(pickSound:)]; soundB.frame = NSMakeRect(20, 76, 110, 20); [v addSubview:soundB];
    volS = [NSSlider sliderWithValue:0 minValue:0 maxValue:100 target:self action:@selector(slide:)]; volS.frame = NSMakeRect(145, 74, 200, 24); [v addSubview:volS]; volT = label(@"", 355, 77, 50, v);
    keysB = [NSButton checkboxWithTitle:@"Свет на клавиатуре MacBook" target:self action:@selector(pickKeys:)]; keysB.frame = NSMakeRect(20, 52, 260, 20); [v addSubview:keysB];
    NSButton *cancel = [self button:@"Отмена" x:200 y:18 w:100 to:@selector(cancel:) in:v]; cancel.keyEquivalent = @"\e"; NSButton *ok = [self button:@"OK" x:304 y:18 w:100 to:@selector(ok:) in:v]; ok.keyEquivalent = @"\r";
  }
  [table reloadData]; [table selectRowIndexes:[NSIndexSet indexSetWithIndex:0] byExtendingSelection:NO]; blackS.integerValue = edit.black; volS.integerValue = edit.volume; [self showEdit];
  if (!panel.visible) under = settingsWindows(); [self endSheet:12 asked:++asked]; return sheet;
}
static NSArray<NSNumber *> *settingsWindows(void) {                // numbers of the windows of System Settings, front to back
  NSMutableArray *r = [NSMutableArray array]; pid_t pid = [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.apple.systempreferences"].firstObject.processIdentifier; if (!pid) return r;
  for (NSDictionary *w in CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID)))
    if ([w[(id)kCGWindowOwnerPID] intValue] == pid && ![w[(id)kCGWindowLayer] intValue]) [r addObject:w[(id)kCGWindowNumber]];
  return r;
}
- (void)endSheet:(int)tries asked:(int)mine {                      // the panel would open under System Settings while the sheet is still there
  __weak CandelaAsciiView *me = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 20), dispatch_get_main_queue(), ^{
    CandelaAsciiView *v = me; if (!v || mine != v->asked) return;
    NSWindow *p = v->sheet.sheetParent; if (p) { [p endSheet:v->sheet]; [v->sheet orderOut:nil]; } else if (tries) { [v endSheet:tries - 1 asked:mine]; return; }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 4), dispatch_get_main_queue(), ^{ CandelaAsciiView *u = me; if (u && mine == u->asked) [u openPanel]; });
  });
}
- (void)openPanel {
  if (!panel.visible) {
    NSScreen *s = NSScreen.mainScreen; for (NSScreen *x in NSScreen.screens) if (NSPointInRect(NSEvent.mouseLocation, x.frame)) s = x;
    NSRect a = s.visibleFrame, f = panel.frame; [panel setFrameOrigin:NSMakePoint(round(NSMidX(a) - f.size.width / 2), round(NSMidY(a) - f.size.height / 2))];
    __weak CandelaAsciiView *me = self; [watch invalidate];        // nobody tells us that System Settings or its screen saver window was closed
    watch = [NSTimer scheduledTimerWithTimeInterval:0.5 repeats:YES block:^(NSTimer *t) {
      CandelaAsciiView *v = me; if (!v || !v->panel.visible) { [t invalidate]; if (v) [v->look stopAnimation]; return; }
      if (![[NSSet setWithArray:v->under] isSubsetOfSet:[NSSet setWithArray:settingsWindows()]]) [v close];
    }];
  }
  [panel orderFrontRegardless]; [panel makeKeyWindow]; [look startAnimation]; [self look:FIRST_SCENE];
}
- (void)look:(double)t { look->set = edit; look->zero = CACurrentMediaTime() - t; [self demoMusic:YES]; }                          // the live picture goes on from second t
- (void)demoMusic:(BOOL)again {                                    // again: from another place, or with other notes
  if (!panel.visible || saverOn || !edit.sound || !edit.volume) { if (demoSound) { musicStop(); demoSound = NO; owner = 0; } return; }
  if (queue && demoSound && !again) { goal = loudness(edit.volume); return; }
  musicStop(); demoSound = YES; demoZero = look->zero; owner = (int)look.hash; musicStart(&edit);
}
- (void)lookAtChange:(BOOL)again {                                 // the change from the first scene to the second
  float mids[PLACES]; cycle(&edit, mids); double len = mids[1] - mids[0], t = mids[0] + 0.14 * len, now = CACurrentMediaTime() - look->zero; look->set = edit; if (again || now < t || now > t + 0.7 * len) [self look:t];
}
- (void)showEdit {
  for (NSButton *b in logoB) b.state = (int)[logoB indexOfObject:b] == edit.intro; for (NSButton *b in moveB) b.state = (int)[moveB indexOfObject:b] == edit.rain; soundB.state = edit.sound; keysB.state = edit.keys;
  blackT.stringValue = [NSString stringWithFormat:@"%d %%", edit.black]; volT.stringValue = [NSString stringWithFormat:@"%d %%", edit.volume]; NSInteger r = table.selectedRow; up.enabled = r > 0; down.enabled = r >= 0 && r < PLACES - 1;
}
- (void)pickLogo:(NSButton *)b { edit.intro = (int)[logoB indexOfObject:b]; [self showEdit]; [self look:0]; }
- (void)pickMove:(NSButton *)b { edit.rain = (int)[moveB indexOfObject:b]; [self showEdit]; [self lookAtChange:YES]; }
- (void)pickSound:(NSButton *)b { edit.sound = b.state == NSControlStateValueOn; [self demoMusic:NO]; }
- (void)pickKeys:(NSButton *)b { edit.keys = b.state == NSControlStateValueOn; look->set.keys = edit.keys; }
- (void)slide:(NSSlider *)s { if (s == blackS) { BOOL other = edit.rain != 2; edit.black = (int)round(s.doubleValue / 5) * 5; edit.rain = 2; [self lookAtChange:other]; } else { edit.volume = (int)round(s.doubleValue / 5) * 5; edit.sound = 1; [self demoMusic:NO]; } [self showEdit]; }
- (void)move:(int)d { NSInteger r = table.selectedRow, to = r + d; if (r < 0 || to < 0 || to >= PLACES) return; int x = edit.order[r]; edit.order[r] = edit.order[to]; edit.order[to] = x; [table reloadData]; [table selectRowIndexes:[NSIndexSet indexSetWithIndex:(NSUInteger)to] byExtendingSelection:NO]; [table scrollRowToVisible:to]; [self showEdit]; }
- (void)moveUp1:(id)s { (void)s; [self move:-1]; }
- (void)moveDown1:(id)s { (void)s; [self move:1]; }
- (void)resetOrder:(id)s { (void)s; for (int i = 0; i < PLACES; i++) edit.order[i] = i; [table reloadData]; [self showEdit]; }
- (NSInteger)numberOfRowsInTableView:(NSTableView *)t { (void)t; return PLACES; }
- (NSView *)tableView:(NSTableView *)t viewForTableColumn:(NSTableColumn *)c row:(NSInteger)r { (void)t; (void)c; return [NSTextField labelWithString:[NSString stringWithFormat:@"%ld.  %@", (long)r + 1, NAMES[edit.order[r]]]]; }
- (void)tableViewSelectionDidChange:(NSNotification *)n {          // the live picture shows the chosen scene
  (void)n; [self showEdit]; NSInteger r = table.selectedRow; float mids[PLACES]; cycle(&edit, mids); if (r >= 0) [self look:mids[r]];
}
- (void)close { [watch invalidate]; watch = nil; [look stopAnimation]; [panel close]; }
- (void)cancel:(id)s { (void)s; [self close]; }
- (void)ok:(id)s { (void)s; saveSettings(edit); set = loadSettings(); if (active) clock0 = CACurrentMediaTime(); [self close]; }
@end
