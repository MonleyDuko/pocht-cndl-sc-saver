#import <ScreenSaver/ScreenSaver.h>
#include <os/log.h>
void musicInit(float hz, int mode);
@interface CandelaAsciiView : ScreenSaverView
@end
@implementation CandelaAsciiView { NSWindow *sheet; }
- (void)drawRect:(NSRect)r { [NSColor.blueColor set]; NSRectFill(r); }
- (BOOL)hasConfigureSheet { return YES; }
- (NSWindow *)configureSheet {
  if (!sheet) { sheet = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 300, 100) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:YES]; sheet.releasedWhenClosed = NO;
    NSButton *b = [NSButton buttonWithTitle:@"Отмена" target:self action:@selector(bye:)]; b.frame = NSMakeRect(20, 20, 100, 30); [sheet.contentView addSubview:b]; b = [NSButton buttonWithTitle:@"OK" target:self action:@selector(bye:)]; b.frame = NSMakeRect(150, 20, 100, 30); [sheet.contentView addSubview:b]; }
  os_log(OS_LOG_DEFAULT, "CandelaASCII: minimal, options asked"); return sheet;
}
- (void)bye:(id)s { (void)s; [sheet.sheetParent endSheet:sheet]; }
@end
