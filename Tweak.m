// Tweak.m - restyle DmGamepad buttons and add an ultimate jutsu shortcut
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSDictionary *StyleFor(NSString *k) {
    // key: @[ring color, SF Symbol, Thai caption]
    static NSDictionary *m;
    if (!m) m = @{
        @"A":  @[@0xFF9430, @"attack", @"โจมตี"],
        @"B":  @[@0x52D985, @"jump", @"กระโดด"],
        @"X":  @[@0x33D6FF, @"chakra", @"จักระ"],
        @"Y":  @[@0x52AAFF, @"shuriken", @"ดาวกระจาย"],
        @"LT": @[@0xBE96FF, @"swap", @"สลับร่าง"],
        @"ZL": @[@0xBE96FF, @"swap", @"สลับร่าง"],
        @"RT": @[@0xDCE4F2, @"guard", @"ป้องกัน"],
        @"ZR": @[@0xDCE4F2, @"guard", @"ป้องกัน"],
        @"LB": @[@0x33D6FF, @"pair1", @""],
        @"L":  @[@0x33D6FF, @"pair1", @""],
        @"RB": @[@0x33D6FF, @"pair2", @""],
        @"R":  @[@0x33D6FF, @"pair2", @""],
        @"R3": @[@0xFF6666, @"lock", @"ล็อกเป้า"],
    };
    return m[k];
}

static UIColor *Hex(unsigned v) {
    return [UIColor colorWithRed:((v>>16)&255)/255.0 green:((v>>8)&255)/255.0
                            blue:(v&255)/255.0 alpha:1];
}

// ---- icons (commands: M, L, C, Z) ----
static UIBezierPath *Icon(NSString *name, CGFloat size, CGPoint c) {
    static NSDictionary *d;
    if (!d) d = @{
        @"attack": @"M -15.13 -15.98 L -0.35 -10.96 L 1.06 -2.47 L -0.28 -1.13 Z M -15.98 -15.13 L -10.96 -0.35 L -2.47 1.06 L -1.13 -0.28 Z M 3.54 -3.54 L -3.54 3.54 L -1.84 5.23 L 5.23 -1.84 Z M 4.1 0.71 L 0.71 4.1 L 2.26 5.66 L 5.66 2.26 Z M 6.36 2.97 L 2.97 6.36 L 4.53 7.92 L 7.92 4.53 Z M 8.63 5.23 L 5.23 8.63 L 6.79 10.18 L 10.18 6.79 Z M 8.84 8.84 C 6.89 10.79 6.89 13.96 8.84 15.91 C 10.79 17.86 13.96 17.86 15.91 15.91 C 17.86 13.96 17.86 10.79 15.91 8.84 C 13.96 6.89 10.79 6.89 8.84 8.84 Z M 10.61 10.61 C 9.63 11.58 9.63 13.17 10.61 14.14 C 11.58 15.12 13.17 15.12 14.14 14.14 C 15.12 13.17 15.12 11.58 14.14 10.61 C 13.17 9.63 11.58 9.63 10.61 10.61 Z",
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

static CALayer *Child(CALayer *p, NSString *name, Class c) {
    for (CALayer *l in p.sublayers) if ([l.name isEqualToString:name]) return l;
    CALayer *l = [c layer];
    l.name = name;
    l.contentsScale = UIScreen.mainScreen.scale;
    [p addSublayer:l];
    return l;
}

static CGPoint (*oPos)(id, SEL, int);

static CGPoint PointFor(UIView *pad, NSString *selName, int i) {
    SEL sel = NSSelectorFromString(selName);
    if (![pad respondsToSelector:sel]) return CGPointMake(-999, -999);
    return ((CGPoint (*)(id, SEL, int))[pad methodForSelector:sel])(pad, sel, i);
}

// A = attack (bottom), B = jump (right), X = chakra (left), Y = shuriken (top)
static NSString *KeyName(UIView *pad, CAShapeLayer *key, CATextLayer *label) {
    if (!key.path) return nil;
    CGRect b = CGPathGetBoundingBox(key.path);
    CGPoint m = [pad.layer convertPoint:CGPointMake(CGRectGetMidX(b), CGRectGetMidY(b)) fromLayer:key];
    SEL cs = NSSelectorFromString(@"faceCenter");
    if ([pad respondsToSelector:cs]) {
        CGPoint c = ((CGPoint (*)(id, SEL))[pad methodForSelector:cs])(pad, cs);
        for (int i = 0; i < 4; i++) {
            CGPoint now = PointFor(pad, @"facePos:", i);
            CGPoint o = oPos ? oPos(pad, NSSelectorFromString(@"facePos:"), i) : now;
            if (hypot(m.x - now.x, m.y - now.y) > 8 && hypot(m.x - o.x, m.y - o.y) > 8) continue;
            CGFloat dx = o.x - c.x, dy = o.y - c.y;
            if (fabs(dx) > fabs(dy)) return dx > 0 ? @"B" : @"X";
            return dy > 0 ? @"A" : @"Y";
        }
    }
    for (int i = 0; i < 2; i++) {
        CGPoint q = PointFor(pad, @"clickCenter:", i);
        if (hypot(m.x - q.x, m.y - q.y) < 8) return @"R3";
    }
    id s = label.string;
    return [s isKindOfClass:NSAttributedString.class] ? [s string] : s;
}

static void Restyle(UIView *pad) {
    Ivar ik = class_getInstanceVariable([pad class], "_key");
    Ivar il = class_getInstanceVariable([pad class], "_label");
    if (!ik || !il) return;
    char *base = (char *)(__bridge void *)pad;
    __unsafe_unretained CAShapeLayer **keys =
        (__unsafe_unretained CAShapeLayer **)(void *)(base + ivar_getOffset(ik));
    __unsafe_unretained CATextLayer **labels =
        (__unsafe_unretained CATextLayer **)(void *)(base + ivar_getOffset(il));

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    for (int i = 0; i < 16; i++) {
        CAShapeLayer *key = keys[i];
        CATextLayer *label = labels[i];
        if (!key || !key.path) continue;
        // the top button right of the gear shows "+" instead of the play arrow
        CGRect kb = CGPathGetBoundingBox(key.path);
        CGPoint km = [[pad layer] convertPoint:CGPointMake(CGRectGetMidX(kb), CGRectGetMidY(kb))
                                     fromLayer:key];
        CGSize ps = [pad bounds].size;
        // same frame on minus and plus
        if (ps.width > ps.height && km.y < ps.height * 0.15 &&
            km.x > ps.width * 0.35 && km.x < ps.width * 0.65) {
            key.strokeColor = Hex(0xAAB2C8).CGColor;
            key.lineWidth = 3;
        }
        if (ps.width > ps.height && km.y < ps.height * 0.15 &&
            km.x > ps.width * 0.53 && km.x < ps.width * 0.65) {
            label.hidden = YES;
            for (CALayer *l in key.sublayers) if (![l.name hasPrefix:@"skin."]) l.hidden = YES;
            CATextLayer *plus = (CATextLayer *)Child(key, @"skin.plus", CATextLayer.class);
            plus.string = @"+";
            plus.fontSize = 22;
            plus.alignmentMode = kCAAlignmentCenter;
            plus.foregroundColor = UIColor.whiteColor.CGColor;
            plus.frame = CGRectMake(CGRectGetMidX(kb) - 15, CGRectGetMidY(kb) - 14, 30, 28);
            continue;
        }
        NSString *name = KeyName(pad, key, label);
        NSArray *st = [name isKindOfClass:NSString.class] ? StyleFor(name) : nil;
        if (!st) {
            static const unsigned other[4] = { 0x52D985, 0xFF7755, 0xBE96FF, 0xF5C857 };
            key.strokeColor = Hex(other[i % 4]).CGColor;
            key.lineWidth = 3;
            key.fillColor = Hex(0x252C42).CGColor;
            label.foregroundColor = UIColor.whiteColor.CGColor;
            NSLog(@"[skin] key %d label=%@", i, name);
            continue;
        }

        CGRect b = CGPathGetBoundingBox(key.path);
        CGFloat d = MIN(b.size.width, b.size.height);
        UIColor *color = Hex([st[0] unsignedIntValue]);
        key.strokeColor = color.CGColor;
        key.lineWidth = 3;
        key.fillColor = ([name isEqualToString:@"A"] ? Hex(0xD96A14) : Hex(0x252C42)).CGColor;
        label.hidden = YES;
        // hide the game's own icon layers
        for (CALayer *l in key.sublayers) if (![l.name hasPrefix:@"skin."]) l.hidden = YES;

        CAShapeLayer *icon = (CAShapeLayer *)Child(key, @"skin.icon", CAShapeLayer.class);
        icon.fillColor = UIColor.whiteColor.CGColor;
        icon.fillRule = kCAFillRuleEvenOdd;
        icon.path = Icon(st[1], d * 0.55, CGPointMake(CGRectGetMidX(b), CGRectGetMidY(b))).CGPath;

        CATextLayer *cap = (CATextLayer *)Child(key, @"skin.caption", CATextLayer.class);
        cap.string = st[2];
        cap.fontSize = 11;
        cap.alignmentMode = kCAAlignmentCenter;
        cap.foregroundColor = UIColor.whiteColor.CGColor;
        cap.frame = CGRectMake(CGRectGetMidX(b)-45, CGRectGetMaxY(b)+2, 90, 16);
    }
    Ivar ir = class_getInstanceVariable([pad class], "_ring");
    Ivar in_ = class_getInstanceVariable([pad class], "_knob");
    CAShapeLayer *ring = ir ? object_getIvar(pad, ir) : nil;
    CAShapeLayer *knob = in_ ? object_getIvar(pad, in_) : nil;
    ring.strokeColor = Hex(0x777E92).CGColor;
    ring.fillColor = [Hex(0x1C2033) colorWithAlphaComponent:0.7].CGColor;
    ring.lineWidth = 3;
    knob.strokeColor = Hex(0xFF9430).CGColor;
    knob.fillColor = Hex(0x2C3450).CGColor;
    knob.lineWidth = 4;
    [CATransaction commit];
}

// ---- Ultimate jutsu shortcut: X, X, A ----
static unsigned long long FaceBits(UIView *pad, NSString *want) {
    Ivar ik = class_getInstanceVariable([pad class], "_key");
    Ivar il = class_getInstanceVariable([pad class], "_label");
    SEL sel = NSSelectorFromString(@"faceAt:");
    if (!ik || !il || ![pad respondsToSelector:sel]) return 0;
    char *base = (char *)(__bridge void *)pad;
    __unsafe_unretained CAShapeLayer **keys =
        (__unsafe_unretained CAShapeLayer **)(void *)(base + ivar_getOffset(ik));
    __unsafe_unretained CATextLayer **labels =
        (__unsafe_unretained CATextLayer **)(void *)(base + ivar_getOffset(il));
    for (int i = 0; i < 16; i++) {
        if (!keys[i].path || ![KeyName(pad, keys[i], labels[i]) isEqual:want]) continue;
        CGRect b = CGPathGetBoundingBox(keys[i].path);
        CGPoint p = [pad.layer convertPoint:CGPointMake(CGRectGetMidX(b), CGRectGetMidY(b))
                                  fromLayer:keys[i]];
        return ((unsigned long long (*)(id, SEL, CGPoint))[pad methodForSelector:sel])(pad, sel, p);
    }
    return 0;
}

static void Send(UIView *pad, unsigned long long bits, BOOL down) {
    Ivar iv = class_getInstanceVariable([pad class], "_faceBits");
    SEL push = NSSelectorFromString(@"pushGame");
    if (!iv || ![pad respondsToSelector:push]) return;
    unsigned long long *p = (unsigned long long *)(void *)
        ((char *)(__bridge void *)pad + ivar_getOffset(iv));
    if (down) *p |= bits; else *p &= ~bits;
    ((void (*)(id, SEL))[pad methodForSelector:push])(pad, push);
}

@interface SkinMacro : NSObject
@end
@implementation SkinMacro
+ (void)run:(UIButton *)btn {
    UIView *pad = objc_getAssociatedObject(btn, "pad");
    NSArray<NSString *> *seq = objc_getAssociatedObject(btn, "seq");
    NSMutableArray<NSNumber *> *bits = [NSMutableArray array];
    for (NSString *n in seq) {
        unsigned long long v = FaceBits(pad, n);
        if (!v) { NSLog(@"[skin] %@ not found", n); return; }
        [bits addObject:@(v)];
    }
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleHeavy] impactOccurred];
    btn.transform = CGAffineTransformMakeScale(0.85, 0.85);
    [UIView animateWithDuration:0.25 animations:^{ btn.transform = CGAffineTransformIdentity; }];
    btn.enabled = NO;
    for (NSUInteger i = 0; i < bits.count; i++) {
        unsigned long long v = bits[i].unsignedLongLongValue;
        double t = i * 0.14;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(t * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ Send(pad, v, YES); });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((t + 0.07) * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ Send(pad, v, NO); });
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{ btn.enabled = YES; });
}
@end

static void AddMacro(UIView *pad) {
    UIView *host = pad.superview;
    if (!host) return;
    NSArray<UIButton *> *list = objc_getAssociatedObject(pad, "macros");
    if (!list) {
        // title, color, sequence, x, y (fractions of screen), size
        NSArray *defs = @[
            @[@"ท่าไม้ตาย", @0xD6336C, @[@"X", @"X", @"A"], @0.773, @0.359, @60],
            @[@"พุ่งจักระ", @0x1787A8, @[@"X", @"B"], @0.666, @0.867, @48],
            @[@"ดาวจักระ", @0x2A6DB8, @[@"X", @"Y"], @0.671, @0.662, @48],
        ];
        NSMutableArray *made = [NSMutableArray array];
        for (NSArray *d in defs) {
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
            [btn setTitle:d[0] forState:UIControlStateNormal];
            btn.titleLabel.font = [UIFont boldSystemFontOfSize:10];
            btn.backgroundColor = [Hex([d[1] unsignedIntValue]) colorWithAlphaComponent:0.85];
            btn.layer.cornerRadius = [d[5] doubleValue] / 2;
            [btn addTarget:SkinMacro.class action:@selector(run:)
          forControlEvents:UIControlEventTouchDown];
            objc_setAssociatedObject(btn, "pad", pad, OBJC_ASSOCIATION_ASSIGN);
            objc_setAssociatedObject(btn, "seq", d[2], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(btn, "def", d, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            btn.layer.borderWidth = 2;
            btn.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.85].CGColor;
            CGFloat size = [d[5] doubleValue];
            CAShapeLayer *mark = [CAShapeLayer layer];
            mark.fillColor = UIColor.whiteColor.CGColor;
            NSString *glyph = @[@"ultimate", @"dash", @"star"][made.count];
            mark.path = Icon(glyph, size * 0.42, CGPointMake(size / 2, size * 0.38)).CGPath;
            [btn.layer addSublayer:mark];
            btn.titleEdgeInsets = UIEdgeInsetsMake(size * 0.45, 0, 0, 0);
            [made addObject:btn];
        }
        list = made;
        objc_setAssociatedObject(pad, "macros", list, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    for (UIButton *btn in list) {
        NSArray *d = objc_getAssociatedObject(btn, "def");
        CGFloat size = [d[5] doubleValue];
        btn.frame = CGRectMake(0, 0, size, size);
        btn.center = CGPointMake(host.bounds.size.width * [d[3] doubleValue],
                                 host.bounds.size.height * [d[4] doubleValue]);
        btn.hidden = pad.hidden;
        if (btn.superview != host) [host addSubview:btn];
    }
}

// ---- move A/B/X/Y (landscape only) ----
static unsigned long long (*oAt)(id, SEL, CGPoint);
static BOOL (*oControl)(id, SEL, CGPoint);

// bottom = attack, right = jump, left = chakra, top = shuriken
static CGPoint NewPos(UIView *pad, int i) {
    CGPoint o = oPos(pad, NSSelectorFromString(@"facePos:"), i);
    CGFloat w = pad.bounds.size.width, h = pad.bounds.size.height;
    SEL cs = NSSelectorFromString(@"faceCenter");
    if (w <= h || ![pad respondsToSelector:cs]) return o;
    CGPoint c = ((CGPoint (*)(id, SEL))[pad methodForSelector:cs])(pad, cs);
    CGFloat dx = o.x - c.x, dy = o.y - c.y;
    if (fabs(dx) > fabs(dy))
        return dx > 0 ? CGPointMake(w * 642/844, h * 328/390)   // jump
                      : CGPointMake(w * 650/844, h * 236/390);  // chakra
    return dy > 0 ? CGPointMake(w * 754/844, h * 296/390)       // attack
                  : CGPointMake(w * 740/844, h * 188/390);      // shuriken
}

static int FaceHit(UIView *pad, CGPoint p) {
    for (int i = 0; i < 4; i++) {
        CGPoint q = NewPos(pad, i);
        if (hypot(p.x - q.x, p.y - q.y) < 36) return i;
    }
    return -1;
}

static void MoveFace(Class c) {
    Method mp = class_getInstanceMethod(c, NSSelectorFromString(@"facePos:"));
    Method ma = class_getInstanceMethod(c, NSSelectorFromString(@"faceAt:"));
    Method mc = class_getInstanceMethod(c, NSSelectorFromString(@"controlAt:"));
    if (!mp || !ma || !mc) { NSLog(@"[skin] cannot move face buttons"); return; }
    oPos = (void *)method_getImplementation(mp);
    oAt = (void *)method_getImplementation(ma);
    oControl = (void *)method_getImplementation(mc);
    method_setImplementation(mp, imp_implementationWithBlock(^CGPoint(UIView *self, int i) {
        return NewPos(self, i);
    }));
    method_setImplementation(ma, imp_implementationWithBlock(
        ^unsigned long long(UIView *self, CGPoint p) {
        SEL at = NSSelectorFromString(@"faceAt:");
        if (self.bounds.size.width <= self.bounds.size.height) return oAt(self, at, p);
        int i = FaceHit(self, p);
        if (i < 0) return 0;
        return oAt(self, at, oPos(self, NSSelectorFromString(@"facePos:"), i));
    }));
    method_setImplementation(mc, imp_implementationWithBlock(^BOOL(UIView *self, CGPoint p) {
        if (self.bounds.size.width > self.bounds.size.height && FaceHit(self, p) >= 0) return YES;
        return oControl(self, NSSelectorFromString(@"controlAt:"), p);
    }));
}

// ---- move ZL, ZR, L, R and the right lock button (landscape only) ----
static void MoveOthers(Class c) {
    Method mr = class_getInstanceMethod(c, NSSelectorFromString(@"pillRect:"));
    if (mr) {
        CGRect (*orig)(id, SEL, int) = (void *)method_getImplementation(mr);
        method_setImplementation(mr, imp_implementationWithBlock(^CGRect(UIView *self, int i) {
            CGRect r = orig(self, NSSelectorFromString(@"pillRect:"), i);
            CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
            if (w <= h || CGRectIsEmpty(r)) return r;
            CGFloat x = CGRectGetMidX(r) / w, y = CGRectGetMidY(r) / h;
            if (y > 0.45 || (x > 0.3 && x < 0.7)) return r;   // minus and plus stay
            CGPoint t;
            if (x < 0.5) t = y < 0.2 ? CGPointMake(814, 168)   // ZL: swap
                                     : CGPointMake(56, 96);    // L: pair 1
            else t = y < 0.2 ? CGPointMake(748, 102)           // ZR: guard
                             : CGPointMake(120, 96);           // R: pair 2
            CGFloat d = MIN(r.size.width, r.size.height) * 0.85;
            return CGRectMake(w * t.x / 844 - d / 2, h * t.y / 390 - d / 2, d, d);
        }));
    }
    Method mk = class_getInstanceMethod(c, NSSelectorFromString(@"clickCenter:"));
    if (mk) {
        CGPoint (*orig)(id, SEL, int) = (void *)method_getImplementation(mk);
        method_setImplementation(mk, imp_implementationWithBlock(^CGPoint(UIView *self, int i) {
            CGPoint p = orig(self, NSSelectorFromString(@"clickCenter:"), i);
            CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
            if (w <= h || p.x < w / 2) return p;
            return CGPointMake(w * 814 / 844, h * 56 / 390);
        }));
    }
}

static void Hook(Class c, NSString *selName) {
    Method m = class_getInstanceMethod(c, NSSelectorFromString(selName));
    if (!m) return;
    SEL sel = method_getName(m);
    void (*orig)(id, SEL) = (void (*)(id, SEL))method_getImplementation(m);
    method_setImplementation(m, imp_implementationWithBlock(^(id self) {
        orig(self, sel);
        Restyle(self);
        AddMacro(self);
    }));
}

__attribute__((constructor)) static void Init(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        Class c = NSClassFromString(@"DmGamepad");
        if (!c) { NSLog(@"[skin] DmGamepad not found"); return; }
        MoveFace(c);
        MoveOthers(c);
        Hook(c, @"layoutSubviews");
        Hook(c, @"refresh");
    });
}
