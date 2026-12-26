// A screen saver frame that works around the faults of macOS 14 to 27. Replace drawAt:, the three sound functions and Settings.
#import <ScreenSaver/ScreenSaver.h>
#import <QuartzCore/QuartzCore.h>
#define MODULE @"local.my.saver"
#define FIRST_SCENE 20.0                                    // a good looking second: previews start here

typedef struct { int look, sound, volume; } Settings;
static ScreenSaverDefaults *store(void) { return [ScreenSaverDefaults defaultsForModuleWithName:MODULE]; }
static Settings loadSettings(void) {
  ScreenSaverDefaults *d = store(); [d synchronize]; [d registerDefaults:@{ @"Look": @0, @"Sound": @YES, @"Volume": @25 }];
  return (Settings){ (int)[d integerForKey:@"Look"], [d boolForKey:@"Sound"], (int)[d integerForKey:@"Volume"] };
}
static void saveSettings(Settings s) { ScreenSaverDefaults *d = store(); [d setInteger:s.look forKey:@"Look"]; [d setBool:s.sound forKey:@"Sound"]; [d setInteger:s.volume forKey:@"Volume"]; [d synchronize]; }

// ---- sound: put your player here ----
static BOOL playing; static id player;                      // player: the view whose sound it is
static void soundVolume(int percent) { (void)percent; }
static void soundStart(const Settings *s, double second) { (void)second; playing = YES; soundVolume(s->volume); NSLog(@"MySaver: sound on"); }
static void soundStop(void) { if (playing) NSLog(@"MySaver: sound off"); playing = NO; player = nil; }

// ---- is the saver really on? The system keeps hidden full-size copies running while it is off; nothing in the view tells them apart ----
static BOOL saverOn; static double clock0; static int running; static __weak id newest;
static BOOL hosted(void) { return [NSProcessInfo.processInfo.processName containsString:@"legacyScreenSaver"]; }
static BOOL engineRuns(void) { return [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.apple.ScreenSaver.Engine"].count > 0; }
static BOOL justLooking(void) { return !saverOn && hosted(); }
static BOOL settingsInFront(void) { return [NSWorkspace.sharedWorkspace.frontmostApplication.bundleIdentifier isEqual:@"com.apple.systempreferences"]; }
static NSSet<NSNumber *> *settingsWindows(void) {
  NSMutableSet *r = [NSMutableSet set]; pid_t pid = [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.apple.systempreferences"].firstObject.processIdentifier; if (!pid) return r;
  for (NSDictionary *w in CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID)))
    if ([w[(id)kCGWindowOwnerPID] intValue] == pid && ![w[(id)kCGWindowLayer] intValue]) [r addObject:w[(id)kCGWindowNumber]];
  return r;
}

@interface MySaverView : ScreenSaverView
@end
@implementation MySaverView {
  Settings set, edit; BOOL active, demo; int frames, asked; double zero; CATextLayer *text;
  MySaverView *look; NSWindow *sheet; NSPanel *panel; NSSet<NSNumber *> *under; NSTimer *watch;
  NSPopUpButton *lookB; NSButton *soundB; NSSlider *volS;
}
- (instancetype)initWithFrame:(NSRect)frame isPreview:(BOOL)preview {
  if (!(self = [super initWithFrame:frame isPreview:preview])) return nil;
  self.animationTimeInterval = 1.0 / 60; self.wantsLayer = YES; self.layer.backgroundColor = NSColor.blackColor.CGColor; set = loadSettings();
  text = [CATextLayer layer]; text.actions = @{ @"contents": NSNull.null, @"string": NSNull.null, @"bounds": NSNull.null, @"position": NSNull.null }; text.alignmentMode = kCAAlignmentCenter; [self.layer addSublayer:text];
  for (NSString *k in @[ @"willstart", @"didstart", @"willstop", @"didstop" ])
    [NSDistributedNotificationCenter.defaultCenter addObserver:self selector:@selector(heard:) name:[@"com.apple.screensaver." stringByAppendingString:k] object:nil suspensionBehavior:NSNotificationSuspensionBehaviorDeliverImmediately];
  return self;
}
- (void)dealloc { [NSDistributedNotificationCenter.defaultCenter removeObserver:self]; [watch invalidate]; [look stopAnimation]; [panel close]; }

// ---- your picture at second t ----
- (void)drawAt:(double)t {
  text.frame = NSInsetRect(self.bounds, 0, self.bounds.size.height / 3); text.fontSize = self.bounds.size.height / 10;
  text.foregroundColor = (set.look ? NSColor.orangeColor : NSColor.cyanColor).CGColor; text.string = [NSString stringWithFormat:@"%.1f", t];
}
- (void)clearPicture { text.string = @""; frames = 0; }

// ---- life ----
- (BOOL)coversScreen { for (NSScreen *s in NSScreen.screens) if (self.bounds.size.width >= s.frame.size.width * 0.98 && self.bounds.size.height >= s.frame.size.height * 0.9) return YES; return NO; }
- (void)heard:(NSNotification *)n {                         // every view hears it
  BOOL on = [n.name hasSuffix:@"start"];
  if (on) { [self clearPicture]; if (player && ((MySaverView *)player)->demo) soundStop(); if (!saverOn) clock0 = CACurrentMediaTime(); saverOn = YES; return; }   // the show starts from its beginning
  saverOn = NO; if (!player || !((MySaverView *)player)->demo) soundStop();
  if (!active || ![self coversScreen]) return;
  __weak MySaverView *me = self;                            // since macOS 14 nobody stops us: leave by ourselves
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{ if (saverOn) return; [me stopAnimation]; if (!running && hosted()) exit(0); });
}
- (void)viewDidMoveToWindow {                               // after "Options" the preview is a new copy that is never started: give it one picture
  [super viewDidMoveToWindow]; if (demo || !self.window || !justLooking()) return;
  newest = self; __weak MySaverView *me = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{ MySaverView *v = me; if (!v || !v.window || v->active || !justLooking()) return; if (!running) clock0 = CACurrentMediaTime() - FIRST_SCENE; [v oneFrame]; });
}
- (void)startAnimation {
  [super startAnimation]; if (active) return;
  active = YES; set = loadSettings(); if (!saverOn) saverOn = engineRuns();
  if (saverOn) [self clearPicture]; else if (!demo) newest = self;
  if (!running++) clock0 = CACurrentMediaTime() - (justLooking() ? FIRST_SCENE : 0);
}
- (void)stopAnimation {
  [super stopAnimation]; if (!active) return;
  active = NO; running--; if (player == self) soundStop(); [self clearPicture];
}
- (void)animateOneFrame { if (active) [self oneFrame]; }
- (void)oneFrame {
  double now = CACurrentMediaTime();
  if (saverOn && !demo && !player && set.sound && set.volume && [self coversScreen]) { player = self; soundStart(&set, now - clock0); }
  if (!demo && justLooking() && self.window.level < 0 && frames && (newest != self || !settingsInFront())) return;     // a hidden copy: one picture is enough
  [self drawAt:MAX(now - (demo ? zero : clock0), 0)]; frames++;
}

// ---- options: an empty sheet for the system, a panel of our own for the person ----
- (BOOL)hasConfigureSheet { return YES; }
- (NSWindow *)configureSheet {
  edit = loadSettings(); if (!sheet) [self buildPanel];
  [lookB selectItemAtIndex:edit.look]; soundB.state = edit.sound; volS.integerValue = edit.volume;
  if (!panel.visible) under = settingsWindows();
  [self endSheet:12 asked:++asked]; return sheet;
}
- (void)buildPanel {
  sheet = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 1, 1) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:YES];
  sheet.releasedWhenClosed = NO; sheet.alphaValue = 0; sheet.hasShadow = NO; sheet.ignoresMouseEvents = YES;
  NSSize a = NSScreen.mainScreen.visibleFrame.size; CGFloat side = floor(MIN(1100, MAX(360, a.width - 460))), tall = floor(MIN(740, MAX(530, a.height - 70)));
  panel = [[NSPanel alloc] initWithContentRect:NSMakeRect(0, 0, side + 420, tall) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskNonactivatingPanel backing:NSBackingStoreBuffered defer:NO];
  panel.releasedWhenClosed = NO; panel.hidesOnDeactivate = NO; panel.title = @"My Saver"; panel.contentMinSize = NSMakeSize(780, 530);
  look = [[MySaverView alloc] initWithFrame:NSMakeRect(0, 0, side, tall) isPreview:YES]; look->demo = YES; look.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable; [panel.contentView addSubview:look];
  NSView *v = [[NSView alloc] initWithFrame:NSMakeRect(side, tall - 530, 420, 530)]; v.autoresizingMask = NSViewMinXMargin | NSViewMinYMargin; [panel.contentView addSubview:v];
  lookB = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(20, 470, 200, 26) pullsDown:NO]; [lookB addItemsWithTitles:@[ @"Голубой", @"Оранжевый" ]]; lookB.target = self; lookB.action = @selector(pickLook:); [v addSubview:lookB];
  soundB = [NSButton checkboxWithTitle:@"Музыка" target:self action:@selector(pickSound:)]; soundB.frame = NSMakeRect(20, 76, 110, 20); [v addSubview:soundB];
  volS = [NSSlider sliderWithValue:0 minValue:0 maxValue:100 target:self action:@selector(slide:)]; volS.frame = NSMakeRect(145, 74, 200, 24); [v addSubview:volS];
  NSButton *no = [NSButton buttonWithTitle:@"Отмена" target:self action:@selector(cancel:)]; no.frame = NSMakeRect(200, 18, 100, 30); [v addSubview:no];
  NSButton *ok = [NSButton buttonWithTitle:@"OK" target:self action:@selector(ok:)]; ok.frame = NSMakeRect(304, 18, 100, 30); [v addSubview:ok];
}
- (void)endSheet:(int)tries asked:(int)mine {               // the panel would open under System Settings while the sheet is still there
  __weak MySaverView *me = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 20), dispatch_get_main_queue(), ^{
    MySaverView *v = me; if (!v || mine != v->asked) return;
    NSWindow *p = v->sheet.sheetParent; if (p) { [p endSheet:v->sheet]; [v->sheet orderOut:nil]; } else if (tries) { [v endSheet:tries - 1 asked:mine]; return; }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 4), dispatch_get_main_queue(), ^{ MySaverView *u = me; if (u && mine == u->asked) [u openPanel]; });
  });
}
- (void)openPanel {
  if (!panel.visible) {
    NSScreen *s = NSScreen.mainScreen; for (NSScreen *x in NSScreen.screens) if (NSPointInRect(NSEvent.mouseLocation, x.frame)) s = x;
    NSRect a = s.visibleFrame, f = panel.frame; [panel setFrameOrigin:NSMakePoint(round(NSMidX(a) - f.size.width / 2), round(NSMidY(a) - f.size.height / 2))];
    __weak MySaverView *me = self; [watch invalidate];      // nobody tells us that System Settings was closed
    watch = [NSTimer scheduledTimerWithTimeInterval:0.5 repeats:YES block:^(NSTimer *t) { MySaverView *v = me; if (!v) [t invalidate]; else if (!v->panel.visible || ![v->under isSubsetOfSet:settingsWindows()]) [v closePanel]; }];
  }
  [panel orderFrontRegardless]; [panel makeKeyWindow]; [look startAnimation]; [self show:FIRST_SCENE];
}
- (void)closePanel { [watch invalidate]; watch = nil; [look stopAnimation]; [panel close]; }
- (void)show:(double)t { look->set = edit; look->zero = CACurrentMediaTime() - t; [self demoSound:YES]; }       // the live picture goes on from second t
- (void)demoSound:(BOOL)again {
  BOOL mine = playing && player == look;
  if (!panel.visible || saverOn || !edit.sound || !edit.volume) { if (mine) soundStop(); return; }
  if (mine && !again) { soundVolume(edit.volume); return; }
  soundStop(); player = look; soundStart(&edit, CACurrentMediaTime() - look->zero);
}
- (void)pickLook:(id)s { (void)s; edit.look = (int)lookB.indexOfSelectedItem; [self show:0]; }                  // jump to the moment that shows this setting
- (void)pickSound:(id)s { (void)s; edit.sound = soundB.state == NSControlStateValueOn; [self demoSound:NO]; }
- (void)slide:(id)s { (void)s; edit.volume = (int)volS.integerValue; [self demoSound:NO]; }
- (void)cancel:(id)s { (void)s; [self closePanel]; }
- (void)ok:(id)s { (void)s; saveSettings(edit); set = edit; [self closePanel]; }
@end
