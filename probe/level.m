#import <Foundation/Foundation.h>
#include <dlfcn.h>
@protocol L
- (NSArray *)copyKeyboardBacklightIDs;
- (float)brightnessForKeyboard:(unsigned long long)k;
- (BOOL)isAutoBrightnessEnabledForKeyboard:(unsigned long long)k;
@end
int main(void) { @autoreleasepool { dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness", RTLD_NOW); id<L> b = (id<L>)[NSClassFromString(@"KeyboardBrightnessClient") new];
  for (NSNumber *n in [b copyKeyboardBacklightIDs]) printf("level %.3f auto %d\n", [b brightnessForKeyboard:n.unsignedLongLongValue], [b isAutoBrightnessEnabledForKeyboard:n.unsignedLongLongValue]); } return 0; }
