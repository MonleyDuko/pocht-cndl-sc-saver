// Loads the finished .saver like the system does. test frames OUTDIR | test window SECONDS | test sheet OUT.png
#import <ScreenSaver/ScreenSaver.h>
@interface NSObject (Candela)
- (NSData *)frameAt:(NSNumber *)t size:(NSValue *)size;
@end
static BOOL png(NSBitmapImageRep *r, NSString *f) { return [[r representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:f atomically:YES]; }
int main(int n, char **a) { @autoreleasepool {
  setvbuf(stdout, NULL, _IONBF, 0); NSString *mode = @(a[1]), *arg = n > 2 ? @(a[2]) : @""; [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
  NSBundle *b = [NSBundle bundleWithPath:@"build/NevskySvetASCII.saver"]; NSError *e; if (![b loadAndReturnError:&e]) { NSLog(@"load: %@", e); return 1; }
  NSRect full = NSScreen.mainScreen ? NSScreen.mainScreen.frame : NSMakeRect(0, 0, 1280, 720); ScreenSaverView *v = [[b.principalClass alloc] initWithFrame:full isPreview:NO]; if (!v) return 2;
  if ([mode isEqual:@"frames"]) {
    for (NSNumber *t in @[ @5, @11.5, @33.5, @60, @120, @9, @281 ]) {
      NSDate *s = NSDate.date; NSData *d = [v frameAt:t size:[NSValue valueWithSize:NSMakeSize(1280, 720)]]; if (!d) return 3;
      NSBitmapImageRep *r = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:1280 pixelsHigh:720 bitsPerSample:8 samplesPerPixel:3 hasAlpha:NO isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:1280 * 3 bitsPerPixel:24];
      const unsigned char *p = d.bytes; unsigned char *q = r.bitmapData; double sum = 0;
      for (int y = 0; y < 720; y++) for (int x = 0; x < 1280; x++) for (int c = 0; c < 3; c++) sum += q[(y * 1280 + x) * 3 + c] = p[((719 - y) * 1280 + x) * 4 + 2 - c];
      printf("t=%g mean=%.2f %.0f ms\n", t.doubleValue, sum / (1280 * 720 * 3), -s.timeIntervalSinceNow * 1000); if (sum / (1280 * 720 * 3) < 0.3) return 4;
      if (!png(r, [arg stringByAppendingPathComponent:[NSString stringWithFormat:@"frame-%g.png", t.doubleValue]])) return 5;
    }
    return 0;
  }
  if ([mode isEqual:@"sheet"]) {
    [v configureSheet]; NSWindow *w = [v valueForKey:@"panel"]; [w layoutIfNeeded]; [w display]; NSView *c = w.contentView; NSBitmapImageRep *r = [c bitmapImageRepForCachingDisplayInRect:c.bounds]; [c cacheDisplayInRect:c.bounds toBitmapImageRep:r]; return png(r, arg) ? 0 : 6;
  }
  NSWindow *w = [[NSWindow alloc] initWithContentRect:full styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO]; w.level = NSScreenSaverWindowLevel; w.contentView = v; [w makeKeyAndOrderFront:nil]; [v startAnimation];
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(arg.doubleValue * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [v stopAnimation]; [v startAnimation]; dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [v stopAnimation]; printf("window ok\n"); exit(0); }); });
  [NSApp run]; return 0;
} }
