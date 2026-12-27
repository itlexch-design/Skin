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
    {.136,.724,83, 140,274,70, 0xFFFFFF, @"", @""},            // 0 stick
    {.928,.724,31, 748,310,54, 0xFF9F43, @"attack", @""},   // 1
    {.864,.863,31, 640,340,36, 0xFFFFFF, @"jump", @"JUMP"},    // 2
    {.864,.584,31, 660,252,36, 0x3FE0FF, @"chakra", @"CHARGE"},    // 3
    {.799,.724,31, 724,208,32, 0xFFFFFF, @"shuriken", @"SHURIKEN"}, // 4
    {.880,.111,28, 782,142,28, 0x8FA8FF, @"guard", @"GUARD"},
    {.120,.111,28, 782,212,26, 0x8FA8FF, @"swap", @"SUB"},
    {.805,.111,19, 678,60,18, 0xFFFFFF, @"lock", @"LOCK"},
    {.120,.300,26, 730,72,24, 0xFFFFFF, @"pair1", @"ASSIST 1"},
    {.880,.300,26, 782,72,24, 0xFFFFFF, @"pair2", @"ASSIST 2"},
    {.329,.689,19, 100,86,20, 0xFFFFFF, @"", @"↑"},
    {.329,.860,19, 100,154,20, 0xFFFFFF, @"", @"↓"},
    {.289,.774,19, 66,120,20, 0xFFFFFF, @"", @"←"},
    {.369,.774,19, 134,120,20, 0xFFFFFF, @"", @"→"},
    {.433,.061,22, 398,40,20, 0xFFFFFF, @"", @"RESET"},
    {.567,.061,22, 446,40,20, 0xFFFFFF, @"", @"MENU"},
    {.194,.111,19, 678,60,18, 0xFFFFFF, @"", @""},             // left lock, stacked under the right one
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
static int IndexAt(UIView *pad, CGPoint p) {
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
    t.font = (__bridge CFTypeRef)@"AvenirNextCondensed-HeavyItalic";
    t.alignmentMode = kCAAlignmentCenter;
    t.contentsScale = UIScreen.mainScreen.scale;
    t.foregroundColor = [Hex(0xFFFFFF) colorWithAlphaComponent:0.7].CGColor;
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
        c.strokeColor = [Hex(B[i].color) colorWithAlphaComponent:B[i].color == 0xFFFFFF ? 0.3 : 0.55].CGColor;
        c.lineWidth = 1.5;
        if (i > 0) {
            CAShapeLayer *ring = [CAShapeLayer layer];
            ring.path = [UIBezierPath bezierPathWithOvalInRect:CGRectInset(c.bounds, 4 * u, 4 * u)].CGPath;
            ring.fillColor = UIColor.clearColor.CGColor;
            ring.strokeColor = [Hex(B[i].color) colorWithAlphaComponent:0.2].CGColor;
            ring.lineWidth = 1;
            [c addSublayer:ring];
        }
        BOOL hasIcon = B[i].icon.length > 0, hasText = B[i].text.length > 0;
        if (hasIcon) {
            CAShapeLayer *ic = [CAShapeLayer layer];
            ic.fillColor = [Hex(0xFFFFFF) colorWithAlphaComponent:0.65].CGColor;
            ic.fillRule = kCAFillRuleEvenOdd;
            ic.path = Icon(B[i].icon, d * 0.5, CGPointMake(r, hasText ? r * 0.82 : r)).CGPath;
            [c addSublayer:ic];
            if ([B[i].icon isEqualToString:@"attack"]) {   // second, crossed kunai
                CAShapeLayer *ic2 = [CAShapeLayer layer];
                ic2.fillColor = [Hex(0xFFFFFF) colorWithAlphaComponent:0.65].CGColor;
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
    knob.strokeColor = [Hex(0xFFFFFF) colorWithAlphaComponent:0.45].CGColor;
    knob.lineWidth = 2;
    [root addSublayer:knob];
    [all addObject:knob];
    objc_setAssociatedObject(pad, "root", root, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(pad, "layers", all, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void HideOriginals(UIView *pad) {
    for (NSString *name in @[@"_key", @"_label"]) {
        Ivar v = class_getInstanceVariable(PadClass, name.UTF8String);
        if (!v) continue;
        __unsafe_unretained CALayer **a = (__unsafe_unretained CALayer **)(void *)
            ((char *)(__bridge void *)pad + ivar_getOffset(v));
        for (int i = 0; i < 16; i++) a[i].opacity = 0;
    }
    for (NSString *name in @[@"_ring", @"_knob"]) {
        Ivar v = class_getInstanceVariable(PadClass, name.UTF8String);
        if (v) ((CALayer *)object_getIvar(pad, v)).opacity = 0;
    }
}

// ---- shortcut buttons ----
static void Send(UIView *pad, unsigned long long bits, BOOL down) {
    Ivar iv = class_getInstanceVariable(PadClass, "_faceBits");
    SEL push = NSSelectorFromString(@"recompute");
    if (!iv || ![pad respondsToSelector:push]) return;
    unsigned long long *p = (unsigned long long *)(void *)
        ((char *)(__bridge void *)pad + ivar_getOffset(iv));
    if (down) *p |= bits; else *p &= ~bits;
    ((void (*)(id, SEL))[pad methodForSelector:push])(pad, push);
}

static void AddMacro(UIView *pad);

@interface SkinMacro : NSObject
@end
@implementation SkinMacro
+ (void)run:(UIButton *)btn {
    UIView *pad = objc_getAssociatedObject(btn, "pad");
    SEL at = NSSelectorFromString(@"faceAt:");
    if (![pad respondsToSelector:at]) return;
    NSArray<NSNumber *> *seq = objc_getAssociatedObject(btn, "seq");
    if (seq.count == 0) {   // show / hide the extra combos
        BOOL open = ![objc_getAssociatedObject(pad, "open") boolValue];
        objc_setAssociatedObject(pad, "open", @(open), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [btn setTitle:open ? @"HIDE" : @"MORE" forState:UIControlStateNormal];
        AddMacro(pad);
        return;
    }
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleHeavy] impactOccurred];
    btn.enabled = NO;
    // leading 5 = hold guard (ZR, npad bit 9) while the rest of the sequence is pressed
    BOOL guard = seq.firstObject.intValue == 5;
    NSUInteger first = guard ? 1 : 0;
    double lead = guard ? 0.07 : 0;
    if (guard) Send(pad, 1ULL << 9, YES);
    for (NSUInteger i = first; i < seq.count; i++) {
        unsigned long long v = ((unsigned long long (*)(id, SEL, CGPoint))
            [pad methodForSelector:at])(pad, at, OldC(pad, seq[i].intValue));
        double t = lead + (i - first) * 0.14;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(t * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ Send(pad, v, YES); });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((t + 0.07) * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ Send(pad, v, NO); });
    }
    if (guard)
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((lead + (seq.count - first) * 0.14) * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ Send(pad, 1ULL << 9, NO); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(MAX(0.5, seq.count * 0.14 + 0.1) * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{ btn.enabled = YES; });
}
@end

static void AddMacro(UIView *pad) {
    UIView *host = pad.superview;
    if (!host) return;
    NSArray<UIButton *> *list = objc_getAssociatedObject(pad, "macros");
    // title, color, sequence (1 attack, 2 jump, 3 chakra, 4 shuriken, 5 hold guard), x, y, size
    NSArray *defs = @[
        @[@"ULT XXA", @0xFFD34D, @[@3, @3, @1], @668, @176, @60],
        @[@"JUTSU", @0x3FE0FF, @[@3, @1], @590, @214, @52],
        @[@"C-DASH", @0x3FE0FF, @[@3, @2], @574, @280, @52],
        @[@"MORE", @0xFFFFFF, @[], @516, @344, @44],
        @[@"TEAM ULT", @0xFFD34D, @[@3, @3, @3, @1], @600, @148, @52],
        @[@"C-SHOT", @0x3FE0FF, @[@3, @4], @516, @248, @48],
        @[@"DASH", @0xFFFFFF, @[@2, @2], @564, @344, @48],
        @[@"COUNTER", @0x8FA8FF, @[@5, @4], @690, @110, @44],
        @[@"GRAB", @0x8FA8FF, @[@5, @3], @636, @100, @44],
    ];
    if (!list) {
        NSMutableArray *made = [NSMutableArray array];
        for (NSArray *d in defs) {
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
            [btn setTitle:d[0] forState:UIControlStateNormal];
            btn.titleLabel.font = [UIFont fontWithName:@"AvenirNextCondensed-HeavyItalic" size:13];
            btn.titleLabel.adjustsFontSizeToFitWidth = YES;
            btn.titleLabel.minimumScaleFactor = 0.6;
            btn.backgroundColor = [Hex(0x0F131F) colorWithAlphaComponent:0.15];
            btn.layer.borderColor = [Hex([d[1] unsignedIntValue]) colorWithAlphaComponent:[d[1] unsignedIntValue] == 0xFFFFFF ? 0.3 : 0.55].CGColor;
            [btn setTitleColor:[Hex(0xFFFFFF) colorWithAlphaComponent:0.7] forState:UIControlStateNormal];
            btn.layer.borderWidth = 1.5;
            [btn addTarget:SkinMacro.class action:@selector(run:)
          forControlEvents:UIControlEventTouchDown];
            objc_setAssociatedObject(btn, "pad", pad, OBJC_ASSOCIATION_ASSIGN);
            objc_setAssociatedObject(btn, "seq", d[2], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [made addObject:btn];
        }
        list = made;
        objc_setAssociatedObject(pad, "macros", list, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    for (NSUInteger i = 0; i < list.count; i++) {
        UIButton *btn = list[i];
        CGFloat size = [defs[i][5] doubleValue] * Unit(pad);
        btn.bounds = CGRectMake(0, 0, size, size);
        btn.layer.cornerRadius = size / 2;
        CGPoint p = CGPointMake(pad.bounds.size.width * [defs[i][3] doubleValue] / 844,
                                pad.bounds.size.height * [defs[i][4] doubleValue] / 390);
        btn.center = [host convertPoint:p fromView:pad];
        btn.hidden = pad.hidden || !Wide(pad) ||
            (i > 3 && ![objc_getAssociatedObject(pad, "open") boolValue]);
        if (btn.superview != host) [host addSubview:btn];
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
    Swap(PadClass, s, ^(UIView *self, NSSet *t, UIEvent *e) {
        Press(self, t, down);
        orig(self, s, t, e);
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
        if (Wide(self)) p = Remap(self, IndexAt(self, p), p);
        return oHit(self, hit, p, e);
    });

    HookTouches(@"touchesBegan:withEvent:", YES);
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
            HideOriginals(self);
            [CATransaction commit];
        });
    }

    // keep shortcut buttons in step when the game hides or shows its pad
    SEL vis = NSSelectorFromString(@"updateControlVisibility");
    Method vm = class_getInstanceMethod(PadClass, vis);
    if (vm) {
        void (*oVis)(id, SEL) = (void *)method_getImplementation(vm);
        Swap(PadClass, vis, ^(UIView *self) {
            oVis(self, vis);
            if (objc_getAssociatedObject(self, "macros")) AddMacro(self);
        });
    }

    SEL hide = @selector(setHidden:);
    void (*oHide)(id, SEL, BOOL) = (void *)method_getImplementation(class_getInstanceMethod(PadClass, hide));
    Swap(PadClass, hide, ^(UIView *self, BOOL h) {
        oHide(self, hide, h);
        if (objc_getAssociatedObject(self, "macros")) AddMacro(self);
    });

    SEL lay = @selector(layoutSubviews);
    void (*oLay)(id, SEL) = (void *)method_getImplementation(class_getInstanceMethod(PadClass, lay));
    Swap(PadClass, lay, ^(UIView *self) {
        oLay(self, lay);
        if (!Wide(self)) return;
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        Build(self);
        HideOriginals(self);
        [self.layer addSublayer:objc_getAssociatedObject(self, "root")];
        [CATransaction commit];
        AddMacro(self);
    });
}

__attribute__((constructor)) static void Init(void) {
    dispatch_async(dispatch_get_main_queue(), ^{ Install(); });
}
