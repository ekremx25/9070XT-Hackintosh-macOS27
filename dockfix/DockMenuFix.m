// DockMenuFix: puts Dock context menus back above the clicked icon on a Golden Gate (a2x) Mac.
//
// DockHelper anchors each Dock menu to a TransparentWindow it places over the clicked tile. Under a2x the tile rect
// arrives broken: measured (x, 1440, -x, -(x + 47)) for a 47-point tile starting at x, so AppKit drops it and the
// menu opens in the bottom-left corner. This library, loaded into DockHelper only (DYLD_INSERT_LIBRARIES from its
// XPCService plist), rebuilds the tile rect and centres the menu window over the tile. Other processes: no effect.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <os/log.h>
#include <string.h>
#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>
#include <pthread.h>
#include <time.h>

static os_log_t L;
static int installed;

typedef void (*SetFrameIMP)(id, SEL, CGRect, BOOL);
typedef void (*SetOriginIMP)(id, SEL, CGPoint);
static SetFrameIMP origSetFrame;
static SetOriginIMP origSetOrigin;

// the last rebuilt tile, for centring the menu that follows it
static CGRect lastTile, lastScreen;
static double lastTileTime;

static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec / 1e9; }
static id msg(id o, const char *s) { return ((id (*)(id, SEL))objc_msgSend)(o, sel_registerName(s)); }
static CGRect rectOf(id o, const char *s) { return ((CGRect (*)(id, SEL))objc_msgSend_stret)(o, sel_registerName(s)); }
static int inRect(CGRect r, CGPoint p) {
    return p.x >= r.origin.x && p.x <= r.origin.x + r.size.width && p.y >= r.origin.y && p.y <= r.origin.y + r.size.height;
}
static int screenAt(CGPoint p, CGRect *sf, CGRect *vf) {
    NSArray *screens = msg((id)objc_getClass("NSScreen"), "screens");
    for (id s in screens) {
        CGRect f = rectOf(s, "frame");
        if (inRect(f, p)) { *sf = f; *vf = rectOf(s, "visibleFrame"); return 1; }
    }
    return 0;
}

// The anchor: rebuild a broken tile rect.
static CGRect fixAnchor(CGRect r) {
    CGPoint m = ((CGPoint (*)(id, SEL))objc_msgSend)((id)objc_getClass("NSEvent"), sel_registerName("mouseLocation"));
    CGRect sf, vf;
    if (!screenAt(m, &sf, &vf)) return r;
    // the tile's own x range survives in the broken rect: [x, -height]
    double minX = r.origin.x, w = -r.size.height - r.origin.x;
    int fromDock = (w >= 16 && w <= 256 && m.x >= minX - 8 && m.x <= minX + w + 8);
    if (!fromDock) { w = 48; minX = m.x - w / 2; }
    CGRect n;
    if (vf.origin.y > sf.origin.y + 1)                                   // Dock at the bottom
        n = (CGRect){{minX, sf.origin.y}, {w, vf.origin.y - sf.origin.y}};
    else if (vf.origin.x > sf.origin.x + 1)                              // Dock on the left
        n = (CGRect){{sf.origin.x, m.y - 24}, {vf.origin.x - sf.origin.x, 48}};
    else if (vf.size.width < sf.size.width - 1) {                        // Dock on the right
        double dx = vf.origin.x + vf.size.width;
        n = (CGRect){{dx, m.y - 24}, {sf.origin.x + sf.size.width - dx, 48}};
    } else                                                               // Dock hidden
        n = (CGRect){{minX, m.y - 24}, {w, 48}};
    lastTile = n; lastScreen = sf; lastTileTime = now();
    os_log(L, "anchor (%.1f,%.1f %.1fx%.1f) -> (%.1f,%.1f %.1fx%.1f) [%{public}s], mouse (%.1f,%.1f)",
           r.origin.x, r.origin.y, r.size.width, r.size.height, n.origin.x, n.origin.y, n.size.width, n.size.height,
           fromDock ? "tile from Dock" : "tile from mouse", m.x, m.y);
    return n;
}

// Fine horizontal nudge, in points: `defaults write nullmoth.dockmenufix XOffset -float N` (read on every menu).
static double xOffset(void) {
    double v = 80;                                              // tuned by eye on 4 Dec 2026 (XG27UCS, 2x scale)
    CFPropertyListRef r = CFPreferencesCopyAppValue(CFSTR("XOffset"), CFSTR("nullmoth.dockmenufix"));
    if (r) {
        if (CFGetTypeID(r) == CFNumberGetTypeID()) CFNumberGetValue((CFNumberRef)r, kCFNumberDoubleType, &v);
        CFRelease(r);
    }
    return v;
}

// The menu: centre it over the tile (bottom Dock) or beside it (side Dock), keep it on the screen.
static CGPoint fixMenuOrigin(CGPoint o, CGSize sz) {
    if (lastTileTime == 0 || now() - lastTileTime > 3) return o;
    CGRect t = lastTile, sf = lastScreen;
    CGPoint p = o;
    if (t.origin.y <= sf.origin.y + 1 && t.size.width < sf.size.width / 4) {   // bottom Dock: centred above
        p.x = t.origin.x + t.size.width / 2 + xOffset() - sz.width / 2;
        p.y = t.origin.y + t.size.height + 2;
    }
    if (p.x < sf.origin.x) p.x = sf.origin.x;
    if (p.x + sz.width > sf.origin.x + sf.size.width) p.x = sf.origin.x + sf.size.width - sz.width;
    if (p.y + sz.height > sf.origin.y + sf.size.height) p.y = sf.origin.y + sf.size.height - sz.height;
    os_log(L, "menu %.0fx%.0f origin (%.1f,%.1f) -> (%.1f,%.1f) xoff=%.1f", sz.width, sz.height, o.x, o.y, p.x, p.y, xOffset());
    return p;
}

static int isAnchor(id w) { return strstr(object_getClassName(w), "TransparentWindow") != NULL; }
static int isMenu(id w) { return strstr(object_getClassName(w), "PopupMenuWindow") != NULL; }

static void hookSetFrame(id self, SEL _cmd, CGRect r, BOOL display) {
    if (isAnchor(self) && (r.size.width <= 0 || r.size.height <= 0)) r = fixAnchor(r);
    else if (isMenu(self)) r.origin = fixMenuOrigin(r.origin, r.size);
    origSetFrame(self, _cmd, r, display);
}

static void hookSetOrigin(id self, SEL _cmd, CGPoint p) {
    if (isMenu(self)) p = fixMenuOrigin(p, rectOf(self, "frame").size);
    origSetOrigin(self, _cmd, p);
}

typedef void (*SetFrameAnimIMP)(id, SEL, CGRect, BOOL, BOOL);
static SetFrameAnimIMP origSetFrameAnim;
static void hookSetFrameAnim(id self, SEL _cmd, CGRect r, BOOL display, BOOL animate) {
    if (isMenu(self)) { os_log(L, "menu setFrame:display:animate:"); r.origin = fixMenuOrigin(r.origin, r.size); }
    origSetFrameAnim(self, _cmd, r, display, animate);
}

// After the menu is on screen: if anything moved it off the tile, put it back (now and shortly after).
static void enforce(id w, const char *when) {
    if (lastTileTime == 0 || now() - lastTileTime > 3) return;
    CGRect f = rectOf(w, "frame");
    CGRect t = lastTile, sf = lastScreen;
    if (!(t.origin.y <= sf.origin.y + 1 && t.size.width < sf.size.width / 4)) return;   // bottom Dock only
    CGPoint want = fixMenuOrigin(f.origin, f.size);
    if (f.origin.x != want.x || f.origin.y != want.y) {
        os_log(L, "%{public}s: menu was at (%.1f,%.1f %.0fx%.0f), putting it back to (%.1f,%.1f)",
               when, f.origin.x, f.origin.y, f.size.width, f.size.height, want.x, want.y);
        origSetFrame(w, sel_registerName("setFrame:display:"), (CGRect){want, f.size}, YES);
    } else {
        os_log(L, "%{public}s: menu in place at (%.1f,%.1f %.0fx%.0f)", when, f.origin.x, f.origin.y, f.size.width, f.size.height);
    }
}

typedef void (*OrderIMP)(id, SEL, NSInteger, NSInteger);
static OrderIMP origOrder;
static void hookOrder(id self, SEL _cmd, NSInteger mode, NSInteger rel) {
    origOrder(self, _cmd, mode, rel);
    if (!isMenu(self) || mode == 0) return;                     // 0 = NSWindowOut
    enforce(self, "shown");
    __weak id weak = self;
    for (int ms = 30; ms <= 240; ms *= 2)
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, ms * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
            id w = weak;
            if (w) enforce(w, "after show");
        });
}

static void trace(const char *what) {
    const char *tp = getenv("DMF_TRACE");
    if (!tp) return;
    FILE *f = fopen(tp, "a");
    if (f) { fprintf(f, "pid=%d %s\n", getpid(), what); fclose(f); }
}

static void tryInstall(void) {
    if (installed) return;
    Class window = objc_getClass("NSWindow");
    if (!window) return;
    Method fm = class_getInstanceMethod(window, sel_registerName("setFrame:display:"));
    Method om = class_getInstanceMethod(window, sel_registerName("setFrameOrigin:"));
    Method am = class_getInstanceMethod(window, sel_registerName("setFrame:display:animate:"));
    Method rm = class_getInstanceMethod(window, sel_registerName("orderWindow:relativeTo:"));
    if (!fm || !om || !am || !rm) return;
    installed = 1;
    origSetFrame = (SetFrameIMP)method_setImplementation(fm, (IMP)hookSetFrame);
    origSetOrigin = (SetOriginIMP)method_setImplementation(om, (IMP)hookSetOrigin);
    origSetFrameAnim = (SetFrameAnimIMP)method_setImplementation(am, (IMP)hookSetFrameAnim);
    origOrder = (OrderIMP)method_setImplementation(rm, (IMP)hookOrder);
    os_log(L, "installed in pid %d", getpid());
    trace("installed");
}

// The image-load callback never fires inside the a2x host, so wait for AppKit on a thread instead.
static void *waiter(void *arg) {
    (void)arg;
    for (int i = 0; i < 600 && !installed; i++) {               // 50 ms steps, at most 30 s
        tryInstall();
        if (!installed) usleep(50000);
    }
    if (!installed) { os_log(L, "AppKit never appeared: not installed"); trace("gave up"); }
    return NULL;
}

__attribute__((constructor)) static void start(void) {
    const char *svc = getenv("XPC_SERVICE_NAME");
    const char *force = getenv("DMF_FORCE");                     // test switch: run outside launchd
    if (!(force && strcmp(force, "1") == 0) && (!svc || strcmp(svc, "com.apple.dock.helper") != 0)) return;
    if (strcmp(getprogname(), "a2xhost-mac") != 0) return;     // a2xlaunch execs a2xhost-mac: wait for that stage
    unsetenv("DYLD_INSERT_LIBRARIES");                          // keep it out of DockHelper's children
    L = os_log_create("nullmoth.dockmenufix", "menu");
    trace("ctor armed");
    pthread_t t;
    if (pthread_create(&t, NULL, waiter, NULL) == 0) pthread_detach(t);
}
