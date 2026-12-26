// ax dump | ax press NAME | ax click NAME | ax scroll X Y | ax wake : drives System Settings through accessibility, for tests on a cloud Mac
#import <Cocoa/Cocoa.h>
static id get(AXUIElementRef e, NSString *k) { CFTypeRef v = NULL; return AXUIElementCopyAttributeValue(e, (__bridge CFStringRef)k, &v) ? nil : CFBridgingRelease(v); }
static int budget = 3000; static NSString *want; static BOOL dump; static AXUIElementRef hit;
static CGRect frame(AXUIElementRef e) { CGRect f = CGRectZero; id p = get(e, @"AXFrame"); if (p) AXValueGetValue((__bridge AXValueRef)p, kAXValueTypeCGRect, &f); return f; }
static void walk(AXUIElementRef e, int d) {
  if (budget-- < 0 || d > 40) return;
  NSMutableArray *names = [NSMutableArray array]; for (NSString *k in @[ @"AXTitle", @"AXDescription", @"AXValue" ]) { id v = get(e, k); if ([v isKindOfClass:NSString.class] && [v length]) [names addObject:v]; }
  NSString *role = get(e, @"AXRole"); CGRect f = frame(e);
  if (dump && (names.count || [@[ @"AXButton", @"AXSheet", @"AXWindow" ] containsObject:role])) printf("%*s%s [%s] %.0f,%.0f %.0fx%.0f\n", d, "", role.UTF8String, [names componentsJoinedByString:@" | "].UTF8String, f.origin.x, f.origin.y, f.size.width, f.size.height);
  if (want && !hit && f.size.width > 0 && ![role isEqual:@"AXWindow"]) for (NSString *s in names) if ([s hasPrefix:want]) { hit = (AXUIElementRef)CFRetain(e); break; }
  for (id c in (NSArray *)get(e, @"AXChildren")) walk((__bridge AXUIElementRef)c, d + 1);
}
static void mouse(CGEventType type, CGPoint c) { CGEventRef e = CGEventCreateMouseEvent(NULL, type, c, kCGMouseButtonLeft); CGEventPost(kCGHIDEventTap, e); CFRelease(e); usleep(120000); }
int main(int n, char **a) { @autoreleasepool {
  NSString *m = n > 1 ? @(a[1]) : @"dump";
  if ([m isEqual:@"wake"]) { for (int i = 0; i < 12; i++) mouse(kCGEventMouseMoved, CGPointMake(300 + i * 20, 300 + i * 9)); return 0; }
  if ([m isEqual:@"scroll"]) { mouse(kCGEventMouseMoved, CGPointMake(atof(a[2]), atof(a[3]))); for (int i = 0; i < 30; i++) { CGEventPost(kCGHIDEventTap, CGEventCreateScrollWheelEvent(NULL, kCGScrollEventUnitPixel, 1, -100)); usleep(20000); } return 0; }
  dump = [m isEqual:@"dump"]; if (n > 2) want = @(a[2]);
  for (NSRunningApplication *r in [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.apple.systempreferences"]) for (id w in (NSArray *)get(AXUIElementCreateApplication(r.processIdentifier), @"AXWindows")) walk((__bridge AXUIElementRef)w, 0);
  if (dump) return 0;
  if (!hit) { printf("no element %s\n", a[2]); return 1; }
  if ([m isEqual:@"press"]) { AXError r = AXUIElementPerformAction(hit, kAXPressAction); printf("press %s: %d\n", a[2], r); return r != 0; }
  AXUIElementPerformAction(hit, CFSTR("AXScrollToVisible")); usleep(500000); CGRect f = frame(hit); CGPoint c = { CGRectGetMidX(f), CGRectGetMidY(f) };
  mouse(kCGEventMouseMoved, c); mouse(kCGEventLeftMouseDown, c); mouse(kCGEventLeftMouseUp, c); printf("click %s at %.0f,%.0f\n", a[2], c.x, c.y); return 0;
} }
