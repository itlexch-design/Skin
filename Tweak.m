// Tweak.m - draws its own buttons and remaps touches to the game's originals
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static UIColor *Hex(unsigned v) {
    return [UIColor colorWithRed:((v>>16)&255)/255.0 green:((v>>8)&255)/255.0
                            blue:(v&255)/255.0 alpha:1];
}

// ---- icons (commands: M, L, C, Z) ----
static UIBezierPath *Icon(NSString *name, CGFloat size, CGPoint c) {
    static NSDictionary *d;
    if (!d) d = @{
        @"attack": @"M -15.13 -15.98 L -0.35 -10.96 L 1.06 -2.47 L -0.28 -1.13 Z M -15.98 -15.13 L -10.96 -0.35 L -2.47 1.06 L -1.13 -0.28 Z M 3.54 -3.54 L -3.54 3.54 L -1.84 5.23 L 5.23 -1.84 Z M 4.1 0.71 L 0.71 4.1 L 2.26 5.66 L 5.66 2.26 Z M 6.36 2.97 L 2.97 6.36 L 4.53 7.92 L 7.92 4.53 Z M 8.63 5.23 L 5.23 8.63 L 6.79 10.18 L 10.18 6.79 Z M 8.84 8.84 C 6.89 10.79 6.89 13.96 8.84 15.91 C 10.79 17.86 13.96 17.86 15.91 15.91 C 17.86 13.96 17.86 10.79 15.91 8.84 C 13.96 6.89 10.79 6.89 8.84 8.84 Z M 10.61 10.61 C 9.63 11.58 9.63 13.17 10.61 14.14 C 11.58 15.12 13.17 15.12 14.14 14.14 C 15.12 13.17 15.12 11.58 14.14 10.61 C 13.17 9.63 11.58 9.63 10.61 10.61 Z",
        @"attack2": @"M 15.13 -15.98 L 0.35 -10.96 L -1.06 -2.47 L 0.28 -1.13 Z M 15.98 -15.13 L 10.96 -0.35 L 2.47 1.06 L 1.13 -0.28 Z M -3.54 -3.54 L 3.54 3.54 L 1.84 5.23 L -5.23 -1.84 Z M -4.1 0.71 L -0.71 4.1 L -2.26 5.66 L -5.66 2.26 Z M -6.36 2.97 L -2.97 6.36 L -4.53 7.92 L -7.92 4.53 Z M -8.63 5.23 L -5.23 8.63 L -6.79 10.18 L -10.18 6.79 Z M -8.84 8.84 C -6.89 10.79 -6.89 13.96 -8.84 15.91 C -10.79 17.86 -13.96 17.86 -15.91 15.91 C -17.86 13.96 -17.86 10.79 -15.91 8.84 C -13.96 6.89 -10.79 6.89 -8.84 8.84 Z M -10.61 10.61 C -9.63 11.58 -9.63 13.17 -10.61 14.14 C -11.58 15.12 -13.17 15.12 -14.14 14.14 C -15.12 13.17 -15.12 11.58 -14.14 10.61 C -13.17 9.63 -11.58 9.63 -10.61 10.61 Z",
        @"jump": @"M -14 -1 L 0 -15 L 14 -1 L 9 4 L 0 -5 L -9 4 Z M -14 13 L 0 -1 L 14 13 L 9 18 L 0 9 L -9 18 Z",
        @"chakra": @"M 2 -19 C 16 -6 17 1 15 7 C 12 22 -12 22 -15 7 C -16 -1 -10 -5 -7 -11 C -6 -5 -3 -3 -1 -3 C -4 -10 0 -15 2 -19 Z",
        @"shuriken": @"M 0 -19 L 5 -5 L 19 0 L 5 5 L 0 19 L -5 5 L -19 0 L -5 -5 Z M 0 -4 C -2.21 -4 -4 -2.21 -4 -0 C -4 2.21 -2.21 4 -0 4 C 2.21 4 4 2.21 4 0 C 4 -2.21 2.21 -4 0 -4 Z",
        @"guard": @"M 0 -18 L 15 -12 L 15 2 C 13 9.33 8 15 0 19 C -8 15 -13 9.33 -15 2 L -15 -12 Z",
        @"swap": @"M -16 -10 L 6 -10 L 6 -17 L 18 -7 L 6 3 L 6 -4 L -16 -4 Z M 16 7 L -6 7 L -6 0 L -18 10 L -6 20 L -6 13 L 16 13 Z",
        @"ultimate": @"M 4 -20 L -13 4 L -2 4 L -5 20 L 13 -5 L 1 -5 Z",
        @"dash": @"M -18 -13 L 0 0 L -18 13 L -18 5 L -10 0 L -18 -5 Z M 0 -13 L 18 0 L 0 13 L 0 5 L 8 0 L 0 -5 Z",
        @"star": @"M 0 -18 L 5 -6 L 18 -5 L 8 4 L 11 17 L 0 10 L -11 17 L -8 4 L -18 -5 L -5 -6 Z",
        @"lock": @"M -18 -6 L -18 -18 L -6 -18 L -6 -13 L -13 -13 L -13 -6 Z M 6 -18 L 18 -18 L 18 -6 L 13 -6 L 13 -13 L 6 -13 Z M 18 6 L 18 18 L 6 18 L 6 13 L 13 13 L 13 6 Z M -6 18 L -18 18 L -18 6 L -13 6 L -13 13 L -6 13 Z M 0 -5 C 2.76 -5 5 -2.76 5 0 C 5 2.76 2.76 5 0 5 C -2.76 5 -5 2.76 -5 0 C -5 -2.76 -2.76 -5 -0 -5 Z",
        @"pair1": @"M 0 -18 C 4.42 -18 8 -14.42 8 -10 C 8 -5.58 4.42 -2 0 -2 C -4.42 -2 -8 -5.58 -8 -10 C -8 -14.42 -4.42 -18 -0 -18 Z M -15 18 C -14.33 6.67 -9.33 1 0 1 C 9.33 1 14.33 6.67 15 18 Z",
        @"pair2": @"M -6 -16 C -2.13 -16 1 -12.87 1 -9 C 1 -5.13 -2.13 -2 -6 -2 C -9.87 -2 -13 -5.13 -13 -9 C -13 -12.87 -9.87 -16 -6 -16 Z M -19 17 C -18.33 6.33 -14 1 -6 1 C 2 1 6.33 6.33 7 17 Z M 8 -13 C 11.31 -13 14 -10.31 14 -7 C 14 -3.69 11.31 -1 8 -1 Z M 11 3 C 16.33 4.33 19.33 9 20 17 L 11 17 Z",
    };
    UIBezierPath *path = [UIBezierPath bezierPath];
    NSArray<NSString *> *t = [d[name] componentsSeparatedByString:@" "];
    CGFloat k = size / 40;
    for (NSUInteger i = 0; i < t.count;) {
        NSString *cmd = t[i++];
        if ([cmd isEqualToString:@"Z"]) { [path closePath]; continue; }
        CGPoint p[3];
        int n = [cmd isEqualToString:@"C"] ? 3 : 1;
        for (int j = 0; j < n; j++, i += 2)
            p[j] = CGPointMake(c.x + t[i].doubleValue * k, c.y + t[i + 1].doubleValue * k);
        if (n == 3) [path addCurveToPoint:p[2] controlPoint1:p[0] controlPoint2:p[1]];
        else if ([cmd isEqualToString:@"M"]) [path moveToPoint:p[0]];
        else [path addLineToPoint:p[0]];
    }
    return path;
}

// original centre (fraction of screen), new centre and radius (844x390 design)
typedef struct { double ox, oy, orad, x, y, r; unsigned color;
    __unsafe_unretained NSString *icon; __unsafe_unretained NSString *text; } Btn;
static const Btn B[] = {
    {.136,.724,83, 150,268,70, 0x8A93AA, @"", @""},            // 0 stick
    {.864,.863,31, 754,296,60, 0xFF9A3D, @"attack", @""},   // 1
    {.928,.724,31, 642,328,36, 0x5BD68A, @"jump", @"โดด"},    // 2
    {.799,.724,31, 650,236,38, 0x3FD0FF, @"chakra", @"ชาร์จ"},    // 3
    {.864,.584,31, 740,188,36, 0x6AA8FF, @"shuriken", @"ซัดดาว"}, // 4
    {.880,.111,28, 748,102,31, 0xDCE4F2, @"guard", @"บล็อก"},
    {.120,.111,28, 814,168,26, 0xB99BFF, @"swap", @"สลับร่าง"},
    {.805,.111,19, 814,78,22, 0xFF7A7A, @"lock", @"ล็อกเป้า"},
    {.120,.300,26, 56,96,27, 0x3FD0FF, @"pair1", @"ซัพ 1"},
    {.880,.300,26, 120,96,27, 0x3FD0FF, @"pair2", @"ซัพ 2"},
    {.329,.689,19, 288,346,24, 0x8A93AA, @"", @"↑"},
    {.329,.860,19, 342,346,24, 0x8A93AA, @"", @"↓"},
    {.289,.774,19, 396,346,24, 0x8A93AA, @"", @"←"},
    {.369,.774,19, 450,346,24, 0x8A93AA, @"", @"→"},
    {.433,.061,22, 398,56,20, 0x8A93AA, @"", @"−"},
    {.567,.061,22, 446,56,20, 0x8A93AA, @"", @"+"},
    {.194,.111,19, -100,-100,19, 0xFF7A7A, @"lock", @""},         // left lock removed: parked off-screen so its old spot stays blocked
};
enum { COUNT = sizeof(B) / sizeof(B[0]) };

static CGPoint (*oLoc)(id, SEL, UIView *);
static Class PadClass;

static BOOL Wide(UIView *p) { return p.bounds.size.width > p.bounds.size.height; }
static CGFloat Unit(UIView *p) { return MIN(p.bounds.size.width / 844, p.bounds.size.height / 390); }
static CGPoint NewC(UIView *p, int i) {
    return CGPointMake(p.bounds.size.width * B[i].x / 844, p.bounds.size.height * B[i].y / 390);
}
static CGPoint OldC(UIView *p, int i) {
    return CGPointMake(p.bounds.size.width * B[i].ox, p.bounds.size.height * B[i].oy);
}

// -1 = leave the touch alone, -2 = old spot of a moved button (ignore it)
static UIView *MacroAt(UIView *pad, CGPoint p);
static int IndexAt(UIView *pad, CGPoint p) {
    if (MacroAt(pad, p)) return -2;
    int best = -1; CGFloat score = 1.15;
    for (int i = 0; i < COUNT; i++) {
        CGPoint c = NewC(pad, i);
        CGFloat s = hypot(p.x - c.x, p.y - c.y) / (B[i].r * Unit(pad));
        if (s < score) { score = s; best = i; }
    }
    if (best >= 0) return best;
    for (int i = 0; i < COUNT; i++) {
        CGPoint c = OldC(pad, i);
        if (hypot(p.x - c.x, p.y - c.y) < B[i].orad * Unit(pad)) return -2;
    }
    return -1;
}

static CGPoint Remap(UIView *pad, int i, CGPoint p) {
    if (i == -1) return p;
    if (i == -2) return CGPointMake(pad.bounds.size.width * 0.6, pad.bounds.size.height * 0.45);
    CGFloat k = B[i].orad / B[i].r;
    CGPoint n = NewC(pad, i), o = OldC(pad, i);
    return CGPointMake(o.x + (p.x - n.x) * k, o.y + (p.y - n.y) * k);
}

static int TouchIndex(UIView *pad, UITouch *t) {
    NSNumber *v = objc_getAssociatedObject(t, "idx");
    if (!v || t.phase == UITouchPhaseBegan) {
        v = @(IndexAt(pad, oLoc(t, @selector(locationInView:), pad)));
        objc_setAssociatedObject(t, "idx", v, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return v.intValue;
}

static NSArray<CALayer *> *Layers(UIView *pad) { return objc_getAssociatedObject(pad, "layers"); }

static void Text(CALayer *host, NSString *s, CGRect f, CGFloat size) {
    CATextLayer *t = [CATextLayer layer];
    t.string = s; t.fontSize = size; t.frame = f;
    t.alignmentMode = kCAAlignmentCenter;
    t.contentsScale = UIScreen.mainScreen.scale;
    t.foregroundColor = UIColor.whiteColor.CGColor;
    [host addSublayer:t];
}

static void Build(UIView *pad) {
    CALayer *root = objc_getAssociatedObject(pad, "root");
    [root removeFromSuperlayer];
    root = [CALayer layer];
    root.frame = pad.bounds;
    NSMutableArray *all = [NSMutableArray array];
    CGFloat u = Unit(pad);
    for (int i = 0; i < COUNT; i++) {
        CGFloat r = B[i].r * u, d = r * 2;
        CAShapeLayer *c = [CAShapeLayer layer];
        c.bounds = CGRectMake(0, 0, d, d);
        c.position = NewC(pad, i);
        c.path = [UIBezierPath bezierPathWithOvalInRect:c.bounds].CGPath;
        c.fillColor = [Hex(0x0F131F) colorWithAlphaComponent:0.15].CGColor;
        c.strokeColor = Hex(B[i].color).CGColor;
        c.lineWidth = 3;
        BOOL hasIcon = B[i].icon.length > 0, hasText = B[i].text.length > 0;
        if (hasIcon) {
            CAShapeLayer *ic = [CAShapeLayer layer];
            ic.fillColor = UIColor.whiteColor.CGColor;
            ic.fillRule = kCAFillRuleEvenOdd;
            ic.path = Icon(B[i].icon, d * 0.5, CGPointMake(r, hasText ? r * 0.82 : r)).CGPath;
            [c addSublayer:ic];
            if ([B[i].icon isEqualToString:@"attack"]) {   // second, crossed kunai
                CAShapeLayer *ic2 = [CAShapeLayer layer];
                ic2.fillColor = UIColor.whiteColor.CGColor;
                ic2.fillRule = kCAFillRuleEvenOdd;
                ic2.path = Icon(@"attack2", d * 0.6, CGPointMake(r, r)).CGPath;
                ic.path = Icon(@"attack", d * 0.6, CGPointMake(r, r)).CGPath;
                [c addSublayer:ic2];
            }
        }
        if (hasText) {
            CGFloat size = hasIcon ? MAX(9, r * 0.32) : r * 0.9;
            CGFloat y = hasIcon ? d * 0.66 : r - size * 0.65;
            Text(c, B[i].text, CGRectMake(-10, y, d + 20, size * 1.4), size);
        }
        [root addSublayer:c];
        [all addObject:c];
    }
    CAShapeLayer *knob = [CAShapeLayer layer];
    knob.bounds = CGRectMake(0, 0, 62 * u, 62 * u);
    knob.position = NewC(pad, 0);
    knob.path = [UIBezierPath bezierPathWithOvalInRect:knob.bounds].CGPath;
    knob.fillColor = [Hex(0x2C3450) colorWithAlphaComponent:0.25].CGColor;
    knob.strokeColor = Hex(0xFF9430).CGColor;
    knob.lineWidth = 4;
    [root addSublayer:knob];
    [all addObject:knob];
    objc_setAssociatedObject(pad, "root", root, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(pad, "layers", all, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void SetOriginals(UIView *pad, float alpha) {
    for (NSString *name in @[@"_key", @"_label"]) {
        Ivar v = class_getInstanceVariable(PadClass, name.UTF8String);
        if (!v) continue;
        __unsafe_unretained CALayer **a = (__unsafe_unretained CALayer **)(void *)
            ((char *)(__bridge void *)pad + ivar_getOffset(v));
        for (int i = 0; i < 16; i++) a[i].opacity = alpha;
    }
    for (NSString *name in @[@"_ring", @"_knob"]) {
        Ivar v = class_getInstanceVariable(PadClass, name.UTF8String);
        if (v) ((CALayer *)object_getIvar(pad, v)).opacity = alpha;
    }
}

// ---- shortcut buttons (shown only when the gauge is high enough) ----
#define SKIN_GAUGE_DEMO 0   // 1 = fake a filling gauge to preview the pop-ups

static _Atomic double gChakra = -1;   // 0..1; negative = no data, show every button
static BOOL gBusy;

// Call this with the chakra gauge (0..1) from your own source. Safe on any thread.
__attribute__((visibility("default"), used)) void SkinSetChakra(double v) { gChakra = v; }

static void Send(UIView *pad, unsigned long long bits, BOOL down, unsigned long long *added) {
    Ivar iv = class_getInstanceVariable(PadClass, "_faceBits");
    SEL push = NSSelectorFromString(@"recompute");
    if (!iv || ![pad respondsToSelector:push]) return;
    unsigned long long *p = (unsigned long long *)(void *)
        ((char *)(__bridge void *)pad + ivar_getOffset(iv));
    if (down) { *added = bits & ~*p; *p |= bits; }
    else *p &= ~*added;   // never release a button the player is still holding
    ((void (*)(id, SEL))[pad methodForSelector:push])(pad, push);
}

@interface SkinButton : UIButton
@property (nonatomic, weak) UIView *pad;
@property (nonatomic, copy) NSArray<NSNumber *> *seq;
@property (nonatomic) double need, diameter;
@property (nonatomic) CGPoint designPoint;
@end
@implementation SkinButton
- (void)run {
    self.alpha = 0.3;   // flash: the tap arrived
    [UIView animateWithDuration:0.3 animations:^{ self.alpha = 1; }];
    UIView *pad = self.pad;
    SEL at = NSSelectorFromString(@"faceAt:");
    if (gBusy || ![pad respondsToSelector:at]) return;
    gBusy = YES;
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleHeavy] impactOccurred];
    NSArray<NSNumber *> *seq = self.seq;
    for (NSUInteger i = 0; i < seq.count; i++) {
        unsigned long long v = ((unsigned long long (*)(id, SEL, CGPoint))
            [pad methodForSelector:at])(pad, at, OldC(pad, seq[i].intValue));
        __block unsigned long long added = 0;
        double t = i * 0.14;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(t * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ Send(pad, v, YES, &added); });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((t + 0.07) * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ Send(pad, v, NO, &added); });
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{ gBusy = NO; });
}
@end

static NSMutableArray<SkinButton *> *gButtons;

// the combo buttons are drawing only; the pad takes their touches
static UIView *MacroAt(UIView *pad, CGPoint p) {
    if (!Wide(pad)) return nil;
    for (SkinButton *b in gButtons) {
        if (b.pad != pad || b.hidden || !b.superview) continue;
        CGPoint c = [b.superview convertPoint:b.center toView:pad];
        if (hypot(p.x - c.x, p.y - c.y) < b.bounds.size.width * 0.55) return b;
    }
    return nil;
}

// run a combo when a finger lands on it; return the touches meant for the game
static NSSet *TakeMacroTouches(UIView *pad, NSSet *touches) {
    NSMutableSet *rest = [touches mutableCopy];
    for (UITouch *t in touches) {
        if (t.phase == UITouchPhaseBegan) {
            SkinButton *b = (SkinButton *)MacroAt(pad, oLoc(t, @selector(locationInView:), pad));
            objc_setAssociatedObject(t, "macro", b, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [b run];
        }
        if (objc_getAssociatedObject(t, "macro")) [rest removeObject:t];
    }
    return rest;
}

static void Update(void) {
#if SKIN_GAUGE_DEMO
    gChakra = fmod(CACurrentMediaTime() / 6, 1.0);
#endif
    double g = gChakra;
    for (SkinButton *b in [gButtons copy]) {
        UIView *pad = b.pad, *host = pad.superview;
        if (!pad) { [b removeFromSuperview]; [gButtons removeObject:b]; continue; }
        BOOL show = host && pad.window && !pad.hidden && pad.alpha > 0.01
                    && Wide(pad) && (g < 0 || g >= b.need);
        if (!show) { b.hidden = YES; continue; }
        CGFloat s = b.diameter * Unit(pad);
        b.bounds = CGRectMake(0, 0, s, s);
        b.layer.cornerRadius = s / 2;
        b.center = [host convertPoint:CGPointMake(pad.bounds.size.width * b.designPoint.x / 844,
                                                  pad.bounds.size.height * b.designPoint.y / 390)
                             fromView:pad];
        if (b.superview != host) [host addSubview:b];
        if (!b.hidden) continue;

        // just became available: spring in, then pulse
        b.hidden = NO;
        b.alpha = 0;
        b.transform = CGAffineTransformMakeScale(0.3, 0.3);
        [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.55
              initialSpringVelocity:0.8 options:UIViewAnimationOptionAllowUserInteraction
                         animations:^{ b.alpha = 1; b.transform = CGAffineTransformIdentity; }
                         completion:nil];
        [b.layer removeAnimationForKey:@"pulse"];
        if (g < 0) continue;
        CABasicAnimation *pulse = [CABasicAnimation animationWithKeyPath:@"shadowOpacity"];
        pulse.fromValue = @0.2; pulse.toValue = @1;
        pulse.duration = 0.6; pulse.autoreverses = YES; pulse.repeatCount = HUGE_VALF;
        [b.layer addAnimation:pulse forKey:@"pulse"];
        if (b.need >= 0.5)
            [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium] impactOccurred];
    }
}

static void AddMacro(UIView *pad) {
    if (objc_getAssociatedObject(pad, "macros")) return;
    objc_setAssociatedObject(pad, "macros", @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (!gButtons) {
        gButtons = [NSMutableArray array];
        NSTimer *timer = [NSTimer timerWithTimeInterval:0.1 repeats:YES
                                                  block:^(NSTimer *x) { Update(); }];
        [NSRunLoop.mainRunLoop addTimer:timer forMode:NSRunLoopCommonModes];
    }
    // title, color, sequence (1 attack, 2 jump, 3 chakra, 4 shuriken), x, y, size,
    // chakra needed (starting guesses: tune these)
    NSArray *defs = @[
        @[@"อัลติ", @0xFF5C8D, @[@3, @3, @1], @652, @140, @70, @0.50],
        @[@"สกิล", @0xFF9A3D, @[@3, @1], @568, @176, @60, @0.25],
        @[@"แดช", @0x3FD0FF, @[@3, @2], @562, @338, @56, @0.10],
        @[@"ดาวเดือด", @0x6AA8FF, @[@3, @4], @566, @258, @56, @0.10],
    ];
    for (NSArray *d in defs) {
        SkinButton *b = [[SkinButton alloc] initWithFrame:CGRectZero];
        [b setTitle:d[0] forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont boldSystemFontOfSize:11];
        b.backgroundColor = [Hex(0x0F131F) colorWithAlphaComponent:0.15];
        UIColor *color = Hex([d[1] unsignedIntValue]);
        b.layer.borderColor = color.CGColor;
        b.layer.borderWidth = 3;
        b.layer.shadowColor = color.CGColor;
        b.layer.shadowOffset = CGSizeZero;
        b.layer.shadowRadius = 10;
        b.pad = pad;
        b.seq = d[2];
        b.designPoint = CGPointMake([d[3] doubleValue], [d[4] doubleValue]);
        b.diameter = [d[5] doubleValue];
        b.need = [d[6] doubleValue];
        b.hidden = YES;
        b.userInteractionEnabled = NO;
        [gButtons addObject:b];
    }
}

// ---- hooks ----
static IMP Swap(Class c, SEL s, id block) {
    Method m = class_getInstanceMethod(c, s);
    if (!m) return NULL;
    IMP old = method_getImplementation(m);
    class_replaceMethod(c, s, imp_implementationWithBlock(block), method_getTypeEncoding(m));
    return old;
}

static void Press(UIView *pad, NSSet *touches, BOOL down) {
    NSArray<CALayer *> *all = Layers(pad);
    if (all.count != COUNT + 1 || !Wide(pad)) return;
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    for (UITouch *t in touches) {
        int i = TouchIndex(pad, t);
        if (i == 0 && !down) all[COUNT].position = NewC(pad, 0);
        if (i > 0) all[i].opacity = down ? 0.55 : 1;
    }
    [CATransaction commit];
}

static void HookTouches(NSString *name, BOOL down) {
    SEL s = NSSelectorFromString(name);
    Method m = class_getInstanceMethod(PadClass, s);
    if (!m) return;
    void (*orig)(id, SEL, NSSet *, UIEvent *) = (void *)method_getImplementation(m);
    Swap(PadClass, s, ^(UIView *self, NSSet *touches, UIEvent *e) {
        NSSet *t = TakeMacroTouches(self, touches);
        if (!t.count) return;
        if (down) Press(self, t, down);
        orig(self, s, t, e);
        // reset after the game has read the touch, or the knob can stick off-centre
        if (!down) Press(self, t, down);
    });
}

static void Install(void) {
    PadClass = NSClassFromString(@"DmGamepad");
    if (!PadClass) return;
    SEL loc = @selector(locationInView:);
    oLoc = (void *)method_getImplementation(class_getInstanceMethod(UITouch.class, loc));
    Swap(UITouch.class, loc, ^CGPoint(UITouch *t, UIView *v) {
        CGPoint p = oLoc(t, loc, v);
        if (![v isKindOfClass:PadClass] || !Wide(v)) return p;
        int i = TouchIndex(v, t);
        NSArray<CALayer *> *all = Layers(v);
        if (i == 0 && all.count == COUNT + 1) {   // move our stick knob
            CGPoint c = NewC(v, 0);
            CGFloat dx = p.x - c.x, dy = p.y - c.y, len = hypot(dx, dy), max = B[0].r * Unit(v);
            if (len > max) { dx *= max / len; dy *= max / len; }
            [CATransaction begin];
            [CATransaction setDisableActions:YES];
            all[COUNT].position = CGPointMake(c.x + dx, c.y + dy);
            [CATransaction commit];
        }
        return Remap(v, i, p);
    });

    SEL hit = @selector(hitTest:withEvent:);
    Method hm = class_getInstanceMethod(PadClass, hit);
    UIView *(*oHit)(id, SEL, CGPoint, UIEvent *) = (void *)method_getImplementation(hm);
    Swap(PadClass, hit, ^UIView *(UIView *self, CGPoint p, UIEvent *e) {
        if (!self.hidden && self.userInteractionEnabled && MacroAt(self, p)) return self;
        if (Wide(self)) p = Remap(self, IndexAt(self, p), p);
        return oHit(self, hit, p, e);
    });

    HookTouches(@"touchesBegan:withEvent:", YES);
    HookTouches(@"touchesMoved:withEvent:", YES);
    HookTouches(@"touchesEnded:withEvent:", NO);
    HookTouches(@"touchesCancelled:withEvent:", NO);

    // the game redraws its buttons on press: hide them again
    SEL ref = NSSelectorFromString(@"refresh");
    Method rm = class_getInstanceMethod(PadClass, ref);
    if (rm) {
        void (*oRef)(id, SEL) = (void *)method_getImplementation(rm);
        Swap(PadClass, ref, ^(UIView *self) {
            oRef(self, ref);
            if (!Wide(self) || !Layers(self)) return;
            [CATransaction begin];
            [CATransaction setDisableActions:YES];
            SetOriginals(self, 0);
            [CATransaction commit];
        });
    }

    SEL lay = @selector(layoutSubviews);
    void (*oLay)(id, SEL) = (void *)method_getImplementation(class_getInstanceMethod(PadClass, lay));
    Swap(PadClass, lay, ^(UIView *self) {
        oLay(self, lay);
        if (!Wide(self)) {   // portrait: take the skin off again
            CALayer *root = objc_getAssociatedObject(self, "root");
            if (root.superlayer) { [root removeFromSuperlayer]; SetOriginals(self, 1); }
            return;
        }
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        Build(self);
        SetOriginals(self, 0);
        [self.layer addSublayer:objc_getAssociatedObject(self, "root")];
        [CATransaction commit];
        AddMacro(self);
        Update();
    });
}

__attribute__((constructor)) static void Init(void) {
    dispatch_async(dispatch_get_main_queue(), ^{ Install(); });
}
