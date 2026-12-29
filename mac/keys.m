// CANDELA ASCII - light of the keyboard. The system does not let a screen saver touch it, so the saver only sends the brightness (0 to 1) as text
// to this small program: UDP, port 47317, this computer only. launchd starts it with the first message (mac/keys.plist); it gives the old light back when the messages stop, and ends.
#import <Foundation/Foundation.h>
#include <arpa/inet.h>
#include <dlfcn.h>
#include <launch.h>
#include <poll.h>
#include <signal.h>
#include <sys/socket.h>
#include <unistd.h>
#define PORT 47317
@protocol Light                                                    // KeyboardBrightnessClient, private: may change with any macOS
- (NSArray<NSNumber *> *)copyKeyboardBacklightIDs;
- (BOOL)isKeyboardBuiltIn:(unsigned long long)k;
- (float)brightnessForKeyboard:(unsigned long long)k;
- (BOOL)setBrightness:(float)b fadeSpeed:(int)ms commit:(BOOL)c forKeyboard:(unsigned long long)k;
- (BOOL)isAutoBrightnessEnabledForKeyboard:(unsigned long long)k;
- (BOOL)enableAutoBrightness:(BOOL)on forKeyboard:(unsigned long long)k;
- (BOOL)isBacklightSuppressedOnKeyboard:(unsigned long long)k;
- (BOOL)suspendIdleDimming:(BOOL)on forKeyboard:(unsigned long long)k;
@end
static NSObject<Light> *light; static unsigned long long key; static float was; static BOOL automatic, taken; static double back; static volatile sig_atomic_t stop;
static void quit(int s) { (void)s; stop = 1; }
static BOOL find(void) {
  dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness", RTLD_NOW); Class c = NSClassFromString(@"KeyboardBrightnessClient"); if (!c) return NO;
  for (NSString *s in @[ @"copyKeyboardBacklightIDs", @"isKeyboardBuiltIn:", @"brightnessForKeyboard:", @"setBrightness:fadeSpeed:commit:forKeyboard:", @"isAutoBrightnessEnabledForKeyboard:", @"enableAutoBrightness:forKeyboard:", @"suspendIdleDimming:forKeyboard:", @"isBacklightSuppressedOnKeyboard:" ])
    if (![c instancesRespondToSelector:NSSelectorFromString(s)]) return NO;
  light = (NSObject<Light> *)[c new]; for (NSNumber *n in [light copyKeyboardBacklightIDs]) if ([light isKeyboardBuiltIn:n.unsignedLongLongValue]) { key = n.unsignedLongLongValue; return YES; }
  return NO;
}
static BOOL take(void) {
  if (back && NSProcessInfo.processInfo.systemUptime - back < 3) { if (automatic) [light enableAutoBrightness:NO forKeyboard:key]; [light suspendIdleDimming:YES forKeyboard:key]; return taken = YES; }      // the old light is still on its way back: do not take a half of it for the old one
  was = [light brightnessForKeyboard:key]; automatic = [light isAutoBrightnessEnabledForKeyboard:key]; if (was <= 0 || [light isBacklightSuppressedOnKeyboard:key]) return NO;      // switched off, by hand or by the system (bright room, dark screen): stays off
  if (automatic) [light enableAutoBrightness:NO forKeyboard:key];
  [light suspendIdleDimming:YES forKeyboard:key]; return taken = YES;
}
static void giveBack(void) {
  if (!taken) return;
  taken = NO; back = NSProcessInfo.processInfo.systemUptime; [light setBrightness:was fadeSpeed:500 commit:YES forKeyboard:key]; [light suspendIdleDimming:NO forKeyboard:key]; if (automatic) [light enableAutoBrightness:YES forKeyboard:key];
}
static int channel(void) {                                         // from launchd, or by hand for a test
  int *f = NULL; size_t n = 0; if (!launch_activate_socket("Keys", &f, &n) && n) { int s = f[0]; free(f); return s; }
  struct sockaddr_in a = { .sin_family = AF_INET, .sin_port = htons(PORT), .sin_addr.s_addr = htonl(INADDR_LOOPBACK) }; int s = socket(AF_INET, SOCK_DGRAM, 0); return bind(s, (struct sockaddr *)&a, sizeof a) ? -1 : s;
}
int main(void) {
  @autoreleasepool {
    int s = channel(); if (s < 0) return 1;
    signal(SIGTERM, quit); signal(SIGINT, quit); BOOL ok = find(); int idle = 0;
    while (!stop && idle < 24) @autoreleasepool {                  // 12 s without a message: the end
      struct pollfd p = { s, POLLIN, 0 }; if (poll(&p, 1, 500) < 1) { if (++idle == 3) giveBack(); continue; }
      char m[64]; float v = -2; ssize_t n; while ((n = recv(s, m, sizeof m - 1, MSG_DONTWAIT)) >= 0) { m[n] = 0; char *e; float x = strtof(m, &e); if (e != m && x >= -1 && x <= 1) v = x; }      // only the newest counts
      if (v == -1) giveBack();                   // the saver has ended
      idle = 0; if (v < 0 || !ok) continue;
      if (!taken && !take()) continue;                             // asked again with the next message
      [light setBrightness:v fadeSpeed:0 commit:NO forKeyboard:key];
    }
    giveBack(); usleep(600000);
  }
  return 0;
}
