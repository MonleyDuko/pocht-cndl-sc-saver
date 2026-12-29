#import <Foundation/Foundation.h>
#include <arpa/inet.h>
#include <dlfcn.h>
#include <math.h>
#include <sys/socket.h>
@protocol L
- (NSArray *)copyKeyboardBacklightIDs;
- (float)brightnessForKeyboard:(unsigned long long)k;
- (BOOL)setBrightness:(float)b forKeyboard:(unsigned long long)k;
@end
int main(int c, char **v) { @autoreleasepool {
  printf("home %s\n", NSHomeDirectory().UTF8String);
  if (c > 1) {
    dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness", RTLD_NOW); id<L> b = (id<L>)[NSClassFromString(@"KeyboardBrightnessClient") new]; NSArray *a = [b copyKeyboardBacklightIDs]; printf("direct: client %d ids %s\n", b != nil, a.description.UTF8String);
    for (NSNumber *n in a) { unsigned long long k = n.unsignedLongLongValue; float was = [b brightnessForKeyboard:k]; BOOL s = [b setBrightness:0.2 forKeyboard:k]; usleep(300000); printf("direct: was %.3f set 0.2: %d read %.3f\n", was, s, [b brightnessForKeyboard:k]); if (was >= 0) [b setBrightness:was forKeyboard:k]; }
    return 0; }
  struct sockaddr_in a = { .sin_family = AF_INET, .sin_port = htons(47317), .sin_addr.s_addr = htonl(INADDR_LOOPBACK) }; int s = socket(AF_INET, SOCK_DGRAM, 0), bad = 0;
  for (int i = 0; i < 240; i++) { char m[32]; int n = snprintf(m, 32, "%.3f", 0.5 - 0.5 * cos(i / 30.0 * 3.1416)); if (sendto(s, m, n, 0, (struct sockaddr *)&a, sizeof a) != n) bad++; usleep(33000); }
  printf("udp: 240 sent, %d refused\n", bad); } return 0; }
