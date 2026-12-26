// ax dump | ax press NAME | ax click NAME : drives System Settings through accessibility, for tests
#import <Cocoa/Cocoa.h>
static id get(AXUIElementRef e, CFStringRef k) { CFTypeRef v = NULL; return AXUIElementCopyAttributeValue(e, k, &v) ? nil : CFBridgingRelease(v); }
static int budget = 3000; static NSString *want; static BOOL dump; static AXUIElementRef hit;
static NSString *name(AXUIElementRef e) { NSMutableArray *a = [NSMutableArray array]; for (NSString *k in @[ @"AXTitle", @"AXDescription", @"AXValue", @"AXIdentifier" ]) { id v = get(e, (__bridge CFStringRef)k); if ([v isKindOfClass:NSString.class] && [v length]) [a addObject:v]; } return [a componentsJoinedByString:@" | "]; }
static void walk(AXUIElementRef e, int d) {
  if (budget-- < 0 || d > 40) return; NSString *n = name(e), *role = get(e, kAXRoleAttribute); CGRect f = CGRectZero; id p = get(e, CFSTR("AXFrame")); if (p) AXValueGetValue((__bridge AXValueRef)p, kAXValueTypeCGRect, &f);
  if (dump && (n.length || [@[ @"AXButton", @"AXSheet", @"AXWindow" ] containsObject:role])) printf("%*s%s [%s] %.0f,%.0f %.0fx%.0f\n", d, "", role.UTF8String, n.UTF8String, f.origin.x, f.origin.y, f.size.width, f.size.height);
  if (want && !hit && f.size.width > 0) for (NSString *s in [n componentsSeparatedByString:@" | "]) if ([s hasPrefix:want] && ![role isEqual:@"AXWindow"]) { hit = (AXUIElementRef)CFRetain(e); break; }
  for (id c in (NSArray *)get(e, kAXChildrenAttribute)) walk((__bridge AXUIElementRef)c, d + 1);
}
int main(int n, char **a) { @autoreleasepool {
  NSString *m = @(a[1]);
  if ([m isEqual:@"wake"]) { for (int i = 0; i < 12; i++) { CGEventRef e = CGEventCreateMouseEvent(NULL, kCGEventMouseMoved, CGPointMake(300 + i * 20, 300 + i * 9), 0); CGEventSetIntegerValueField(e, kCGMouseEventDeltaX, 20); CGEventPost(kCGHIDEventTap, e); usleep(40000); } return 0; }
  if ([m isEqual:@"scroll"]) { CGPoint c = { atof(a[2]), atof(a[3]) }; CGEventRef e = CGEventCreateMouseEvent(NULL, kCGEventMouseMoved, c, 0); CGEventPost(kCGHIDEventTap, e); usleep(200000); for (int i = 0; i < 30; i++) { e = CGEventCreateScrollWheelEvent(NULL, kCGScrollEventUnitPixel, 1, -100); CGEventPost(kCGHIDEventTap, e); usleep(20000); } return 0; } dump = [m isEqual:@"dump"]; if (n > 2) want = @(a[2]); if (!AXIsProcessTrusted()) puts("NOT TRUSTED");
  for (NSString *id in @[ @"com.apple.systempreferences", @"com.apple.ScreenSaver.Engine.legacyScreenSaver" ]) for (NSRunningApplication *r in [NSRunningApplication runningApplicationsWithBundleIdentifier:id]) { AXUIElementRef e = AXUIElementCreateApplication(r.processIdentifier); for (NSObject *w in (NSArray *)get(e, kAXWindowsAttribute)) walk((__bridge AXUIElementRef)w, 0); }
  if (dump) return 0;
  if (!hit) { printf("no element %s\n", a[2]); return 1; }
  if ([m isEqual:@"press"]) { AXError r = AXUIElementPerformAction(hit, kAXPressAction); printf("press %s: %d\n", a[2], r); return r != 0; }
  AXUIElementPerformAction(hit, CFSTR("AXScrollToVisible")); usleep(500000); CGRect f; AXValueGetValue((__bridge AXValueRef)get(hit, CFSTR("AXFrame")), kAXValueTypeCGRect, &f); CGPoint c = { CGRectGetMidX(f), CGRectGetMidY(f) }; printf("click %s at %.0f,%.0f\n", a[2], c.x, c.y);
  for (int i = 0; i < 3; i++) { CGEventRef e = CGEventCreateMouseEvent(NULL, i == 0 ? kCGEventMouseMoved : i == 1 ? kCGEventLeftMouseDown : kCGEventLeftMouseUp, c, kCGMouseButtonLeft); CGEventPost(kCGHIDEventTap, e); usleep(120000); } return 0;
} }
