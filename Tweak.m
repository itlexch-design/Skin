// Tweak.m - draws its own buttons and remaps touches to the game's originals
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <objc/message.h>

static UIColor *Hex(unsigned v) {
    return [UIColor colorWithRed:((v>>16)&255)/255.0 green:((v>>8)&255)/255.0
                            blue:(v&255)/255.0 alpha:1];
}

// ---- icons (commands: M, L, C, Z) ----
static UIBezierPath *Icon(NSString *name, CGFloat size, CGPoint c) {
    static NSDictionary *d;
    if (!d) d = @{
        @"attack": @"M 14.85 -14.85 L 9.90 -1.41 L 1.41 1.41 L -1.41 -1.41 L 1.41 -9.90 Z M 11.31 -11.31 L 4.95 -3.54 L 3.54 -4.95 Z M -3.54 -2.12 L 2.12 3.54 L 0.71 4.95 L -4.95 -0.71 Z M -4.24 1.41 L -1.41 4.24 L -3.18 6.01 L -6.72 3.89 Z M -7.42 4.60 L -3.89 6.72 L -5.66 8.49 L -9.19 6.36 Z M -9.90 7.07 L -6.36 9.19 L -7.78 10.61 L -10.61 7.78 Z M -9.40 9.40 C -7.76 11.04 -7.76 13.70 -9.40 15.34 C -11.04 16.98 -13.70 16.98 -15.34 15.34 C -16.98 13.70 -16.98 11.04 -15.34 9.40 C -13.70 7.76 -11.04 7.76 -9.40 9.40 Z M -10.82 10.82 C -9.96 11.68 -9.96 13.07 -10.82 13.93 C -11.68 14.79 -13.07 14.79 -13.93 13.93 C -14.79 13.07 -14.79 11.68 -13.93 10.82 C -13.07 9.96 -11.68 9.96 -10.82 10.82 Z",
        @"attack2": @"M -14.14 -14.14 L -1.41 -8.49 L 1.06 -1.06 L -1.06 1.06 L -8.49 -1.41 Z M -0.35 1.77 L 1.77 -0.35 L 9.55 7.42 L 7.42 9.55 Z M 8.49 8.49 C 10.05 6.92 12.58 6.92 14.14 8.49 C 15.70 10.05 15.70 12.58 14.14 14.14 C 12.58 15.70 10.05 15.70 8.49 14.14 C 6.92 12.58 6.92 10.05 8.49 8.49 Z M 10.04 10.04 C 10.74 9.34 11.88 9.34 12.59 10.04 C 13.29 10.74 13.29 11.88 12.59 12.59 C 11.88 13.29 10.74 13.29 10.04 12.59 C 9.34 11.88 9.34 10.74 10.04 10.04 Z",
        @"jump": @"M 0 -18 L 14 -3 L 10 0 L 0 -10 L -10 0 L -14 -3 Z M 0 -5 L 11 7 L 7 9 L 0 2 L -7 9 L -11 7 Z M 0 8 L 7 16 L 4 17 L 0 13 L -4 17 L -7 16 Z",
        @"chakra": @"M 3 -20 C 2 -11 14 -7 14 5 C 14 14 8 19 0 19 C -8 19 -14 14 -14 6 C -14 0 -11 -4 -8 -8 C -8 -3 -6 -1 -4 0 C -7 -9 -2 -16 3 -20 Z M 1 1 C 2 6 7 7 6 12 C 5 17 -5 17 -6 12 C -6 8 -1 6 1 1 Z",
        @"shuriken": @"M 0 -19 C 1 -10 4 -6 9 -5 L 19 0 C 10 1 6 4 5 9 L 0 19 C -1 10 -4 6 -9 5 L -19 0 C -10 -1 -6 -4 -5 -9 Z M 0 -3.5 C 1.9330500000000002 -3.5 3.5 -1.9330500000000002 3.5 0 C 3.5 1.9330500000000002 1.9330500000000002 3.5 0 3.5 C -1.9330500000000002 3.5 -3.5 1.9330500000000002 -3.5 0 C -3.5 -1.9330500000000002 -1.9330500000000002 -3.5 0 -3.5 Z",
        @"guard": @"M 0 -19 C 5 -15 10 -14 15 -14 C 16 3 10 13 0 19 C -10 13 -16 3 -15 -14 C -10 -14 -5 -15 0 -19 Z M 0 -14 C -3 -12 -7 -11 -11 -10 C -11 2 -7 9 0 14 C 7 9 11 2 11 -10 C 7 -11 3 -12 0 -14 Z M 0 -10 L 0 9 C 5 5 7.5 0 7.5 -7 C 5 -8 2 -9 0 -10 Z",
        @"swap": @"M -9.33 -3.60 L 5.09 -12.61 C 10.18 -15.79 18.66 -2.22 13.57 0.96 L -0.85 9.96 C -5.94 13.14 -14.42 -0.43 -9.33 -3.60 Z M 6.41 -10.49 C 3.87 -8.90 9.70 0.42 12.24 -1.16 C 14.79 -2.75 8.96 -12.08 6.41 -10.49 Z M 8.64 -6.93 C 9.25 -7.31 10.05 -7.13 10.43 -6.52 C 10.81 -5.91 10.63 -5.11 10.02 -4.73 C 9.41 -4.35 8.61 -4.53 8.23 -5.14 C 7.85 -5.75 8.03 -6.55 8.64 -6.93 Z M -19 3 L -12 -1 L -11 1 L -18 5 Z M -18 10 L -9 5 L -8 7 L -17 12 Z",
        @"ultimate": @"M 0 -21 C 2 -7 7 -2 21 0 C 7 2 2 7 0 21 C -2 7 -7 2 -21 0 C -7 -2 -2 -7 0 -21 Z M 0 -4 C 2.2092 -4 4 -2.2092 4 0 C 4 2.2092 2.2092 4 0 4 C -2.2092 4 -4 2.2092 -4 0 C -4 -2.2092 -2.2092 -4 0 -4 Z M 11.31 -11.31 L 9.19 -6.36 L 6.36 -6.36 L 6.36 -9.19 Z M 11.31 11.31 L 6.36 9.19 L 6.36 6.36 L 9.19 6.36 Z M -11.31 11.31 L -9.19 6.36 L -6.36 6.36 L -6.36 9.19 Z M -11.31 -11.31 L -6.36 -9.19 L -6.36 -6.36 L -9.19 -6.36 Z",
        @"dash": @"M -17 -12 L -9 -12 L 2 0 L -9 12 L -17 12 L -6 0 Z M 0 -12 L 8 -12 L 19 0 L 8 12 L 0 12 L 11 0 Z",
        @"star": @"M 0 -18 L 5 -6 L 18 -5 L 8 4 L 11 17 L 0 10 L -11 17 L -8 4 L -18 -5 L -5 -6 Z",
        @"lock": @"M 0 -13 C 7.1799 -13 13 -7.1799 13 0 C 13 7.1799 7.1799 13 0 13 C -7.1799 13 -13 7.1799 -13 0 C -13 -7.1799 -7.1799 -13 0 -13 Z M 0 -9 C 4.9707 -9 9 -4.9707 9 0 C 9 4.9707 4.9707 9 0 9 C -4.9707 9 -9 4.9707 -9 0 C -9 -4.9707 -4.9707 -9 0 -9 Z M 0 -3 C 1.6569 -3 3 -1.6569 3 0 C 3 1.6569 1.6569 3 0 3 C -1.6569 3 -3 1.6569 -3 0 C -3 -1.6569 -1.6569 -3 0 -3 Z M -1.50 -20.00 L 1.50 -20.00 L 1.50 -15.00 L -1.50 -15.00 Z M 20.00 -1.50 L 20.00 1.50 L 15.00 1.50 L 15.00 -1.50 Z M 1.50 20.00 L -1.50 20.00 L -1.50 15.00 L 1.50 15.00 Z M -20.00 1.50 L -20.00 -1.50 L -15.00 -1.50 L -15.00 1.50 Z",
        @"pair1": @"M 0 -18 C 4.42 -18 8 -14.42 8 -10 C 8 -5.58 4.42 -2 0 -2 C -4.42 -2 -8 -5.58 -8 -10 C -8 -14.42 -4.42 -18 -0 -18 Z M -15 18 C -14.33 6.67 -9.33 1 0 1 C 9.33 1 14.33 6.67 15 18 Z",
        @"pair2": @"M -6 -16 C -2.13 -16 1 -12.87 1 -9 C 1 -5.13 -2.13 -2 -6 -2 C -9.87 -2 -13 -5.13 -13 -9 C -13 -12.87 -9.87 -16 -6 -16 Z M -19 17 C -18.33 6.33 -14 1 -6 1 C 2 1 6.33 6.33 7 17 Z M 8 -13 C 11.31 -13 14 -10.31 14 -7 C 14 -3.69 11.31 -1 8 -1 Z M 11 3 C 16.33 4.33 19.33 9 20 17 L 11 17 Z",
        @"team": @"M 0.00 -18.00 L 4.00 -11.00 L 1.20 -7.00 L 1.20 0.00 L -1.20 0.00 L -1.20 -7.00 L -4.00 -11.00 Z M -16.74 -5.19 L -9.44 -1.75 L -9.44 3.13 L -5.43 8.86 L -7.39 10.24 L -11.41 4.51 L -16.00 2.84 Z M 16.74 -5.19 L 16.00 2.84 L 11.41 4.51 L 7.39 10.24 L 5.43 8.86 L 9.44 3.13 L 9.44 -1.75 Z",
        @"scroll": @"M -15 -18 C -13.8954 -18 -13 -17.1046 -13 -16 C -13 -14.8954 -13.8954 -14 -15 -14 C -16.1046 -14 -17 -14.8954 -17 -16 C -17 -17.1046 -16.1046 -18 -15 -18 Z M -15 14 C -13.8954 14 -13 14.8954 -13 16 C -13 17.1046 -13.8954 18 -15 18 C -16.1046 18 -17 17.1046 -17 16 C -17 14.8954 -16.1046 14 -15 14 Z M 15 -18 C 16.1046 -18 17 -17.1046 17 -16 C 17 -14.8954 16.1046 -14 15 -14 C 13.8954 -14 13 -14.8954 13 -16 C 13 -17.1046 13.8954 -18 15 -18 Z M 15 14 C 16.1046 14 17 14.8954 17 16 C 17 17.1046 16.1046 18 15 18 C 13.8954 18 13 17.1046 13 16 C 13 14.8954 13.8954 14 15 14 Z M -18 -13 L -12 -13 L -12 13 L -18 13 Z M 12 -13 L 18 -13 L 18 13 L 12 13 Z M -10 -11 L 10 -11 L 10 11 L -10 11 Z M 0 -6 C 3.3138 -6 6 -3.3138 6 0 C 6 3.3138 3.3138 6 0 6 C -3.3138 6 -6 3.3138 -6 0 C -6 -3.3138 -3.3138 -6 0 -6 Z M 0 -3 C 1.6569 -3 3 -1.6569 3 0 C 3 1.6569 1.6569 3 0 3 C -1.6569 3 -3 1.6569 -3 0 C -3 -1.6569 -1.6569 -3 0 -3 Z",
        @"orb": @"M 0 -6 C 3.3138 -6 6 -3.3138 6 0 C 6 3.3138 3.3138 6 0 6 C -3.3138 6 -6 3.3138 -6 0 C -6 -3.3138 -3.3138 -6 0 -6 Z M 0.00 -19.00 C 11.00 -19.00 18.00 -11.00 18.00 -1.00 C 14.00 -10.00 7.00 -13.00 0.00 -12.00 C -4.00 -12.00 -4.00 -18.00 0.00 -19.00 Z M 16.45 9.50 C 10.95 19.03 0.53 21.09 -8.13 16.09 C 1.66 17.12 7.76 12.56 10.39 6.00 C 12.39 2.54 17.59 5.54 16.45 9.50 Z M -16.45 9.50 C -21.95 -0.03 -18.53 -10.09 -9.87 -15.09 C -15.66 -7.12 -14.76 0.44 -10.39 6.00 C -8.39 9.46 -13.59 12.46 -16.45 9.50 Z",
        @"cdash": @"M 20 0 C 14 -9 4 -13 -3 -8 C 3 -7 4 -5 5 -4 L -10 -4 L -6 0 L -10 4 L 5 4 C 4 5 3 7 -3 8 C 4 13 14 9 20 0 Z M -20 -9 L -11 -9 L -10 -7 L -19 -7 Z M -19 7 L -10 7 L -11 9 L -20 9 Z",
        @"grab": @"M -10 2 L 11 2 C 12 12 7 19 0 19 C -6 19 -9 14 -16 6 C -18 3 -15 1 -12 4 L -10 6 Z M -10 -11 C -10 -14.5 -5.5 -14.5 -5.5 -11 L -5.5 0 L -10 0 Z M -4.5 -16 C -4.5 -19.5 0.0 -19.5 0.0 -16 L 0.0 0 L -4.5 0 Z M 1 -15 C 1 -18.5 5.5 -18.5 5.5 -15 L 5.5 0 L 1 0 Z M 6.5 -10 C 6.5 -13.5 11.0 -13.5 11.0 -10 L 11.0 0 L 6.5 0 Z",
        @"counter": @"M -16 -2 C -15 -18 6 -23 14 -10 L 18 -13 L 17 1 L 5 -5 L 9 -7 C 3 -16 -10 -13 -11 -2 Z M 16 2 C 15 18 -6 23 -14 10 L -18 13 L -17 -1 L -5 5 L -9 7 C -3 16 10 13 11 2 Z",
        @"eye": @"M -18 0 C -10 -14 10 -14 18 0 C 10 14 -10 14 -18 0 Z M 0 -7 C 3.8661000000000003 -7 7 -3.8661000000000003 7 0 C 7 3.8661000000000003 3.8661000000000003 7 0 7 C -3.8661000000000003 7 -7 3.8661000000000003 -7 0 C -7 -3.8661000000000003 -3.8661000000000003 -7 0 -7 Z M 0 -3 C 1.6569 -3 3 -1.6569 3 0 C 3 1.6569 1.6569 3 0 3 C -1.6569 3 -3 1.6569 -3 0 C -3 -1.6569 -1.6569 -3 0 -3 Z",
        @"left": @"M 14 -17 L -14 0 L 14 17 Z",
        @"right": @"M -14 -17 L 14 0 L -14 17 Z",
        @"chdash": @"M 0 -20 C 11 -20 20 -11 20 0 C 20 11 11 20 0 20 C -11 20 -20 11 -20 0 C -20 -11 -11 -20 0 -20 Z M 0 -16 C -9 -16 -16 -9 -16 0 C -16 9 -9 16 0 16 C 9 16 16 9 16 0 C 16 -9 9 -16 0 -16 Z M -9 -9 L 1 0 L -9 9 L -9 3 L -6 0 L -9 -3 Z M 1 -9 L 11 0 L 1 9 L 1 3 L 4 0 L 1 -3 Z",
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
    {.136,.724,83, 135,285,62, 0xC9CCD3, @"", @""},
    {.928,.724,31, 790,328,40, 0xD9944A, @"attack", @""},
    {.864,.863,31, 702,328,30, 0xC9CCD3, @"jump", @"JUMP"},
    {.799,.724,31, 728,266,30, 0x6FA8C9, @"chakra", @"CHARGE"},
    {.864,.584,31, 790,240,30, 0xC9CCD3, @"shuriken", @"SHURIKEN"},
    {.880,.111,28, 730,182,23, 0x9AA0BC, @"guard", @"GUARD"},
    {.120,.111,28, 790,170,23, 0x9AA0BC, @"swap", @"SUB"},
    {.805,.111,19, 698,108,21, 0xC9CCD3, @"lock", @"LOCK"},
    {.120,.300,26, 746,108,21, 0xC9CCD3, @"pair1", @"ASSIST 1"},
    {.880,.300,26, 794,108,21, 0xC9CCD3, @"pair2", @"ASSIST 2"},
    {.329,.689,19, 258,292,16, 0xC9CCD3, @"", @"↑"},
    {.329,.860,19, 258,352,16, 0xC9CCD3, @"", @"↓"},
    {.289,.774,19, 228,322,16, 0xC9CCD3, @"", @"←"},
    {.369,.774,19, 288,322,16, 0xC9CCD3, @"", @"→"},
    {.433,.061,22, 386,20,13, 0xC9CCD3, @"", @"RESET"},
    {.567,.061,22, 458,20,13, 0xC9CCD3, @"", @"MENU"},
    {.194,.111,19, -200,-200,19, 0x555555, @"", @""},
};
enum { COUNT = sizeof(B) / sizeof(B[0]) };

static CGPoint (*oLoc)(id, SEL, UIView *);
static Class PadClass;

static BOOL Wide(UIView *p) { return p.bounds.size.width > p.bounds.size.height; }
static CGFloat Unit(UIView *p) { return MIN(p.bounds.size.width / 844, p.bounds.size.height / 390); }
static CGPoint NewC(UIView *p, int i) {
    return CGPointMake(p.bounds.size.width * B[i].x / 844, p.bounds.size.height * B[i].y / 390);
}
// where the game really has each control: read from its own layers
static CGPoint Orig[17];
static CGFloat OrigR[17];
static CGPoint OldC(UIView *p, int i) { return Orig[i]; }

typedef struct { CGPoint c; CGFloat r; BOOL used; } SkinKey;

// pick the unused key in the given group with the smallest score
static int Pick(SkinKey *k, int n, BOOL (^keep)(CGPoint), CGFloat (^score)(CGPoint)) {
    int best = -1;
    for (int i = 0; i < n; i++)
        if (!k[i].used && keep(k[i].c) && (best < 0 || score(k[i].c) < score(k[best].c))) best = i;
    return best;
}
static void Put(SkinKey *k, int j, int slot) {
    if (j < 0) return;
    k[j].used = YES; Orig[slot] = k[j].c; OrigR[slot] = k[j].r;
}

static void ReadOriginals(UIView *pad) {
    CGFloat w = pad.bounds.size.width, h = pad.bounds.size.height;
    for (int i = 0; i < 17; i++) { Orig[i] = CGPointMake(-999, -999); OrigR[i] = 0; }
    Ivar kv = class_getInstanceVariable(object_getClass(pad), "_key");
    if (!kv) kv = class_getInstanceVariable(NSClassFromString(@"DmGamepad"), "_key");
    if (!kv) return;
    __unsafe_unretained CAShapeLayer **keys = (__unsafe_unretained CAShapeLayer **)(void *)
        ((char *)(__bridge void *)pad + ivar_getOffset(kv));
    SkinKey k[16]; int n = 0;
    for (int i = 0; i < 16; i++) {
        if (!keys[i].path) continue;
        CGRect b = CGPathGetBoundingBox(keys[i].path);
        k[n].c = [pad.layer convertPoint:CGPointMake(CGRectGetMidX(b), CGRectGetMidY(b)) fromLayer:keys[i]];
        k[n].r = MIN(b.size.width, b.size.height) / 2;
        k[n].used = NO; n++;
    }
    BOOL (^face)(CGPoint) = ^BOOL(CGPoint p) { return p.x > w * 0.6 && p.y > h * 0.45; };
    BOOL (^dpad)(CGPoint) = ^BOOL(CGPoint p) { return p.x < w * 0.5 && p.y > h * 0.45; };
    BOOL (^topL)(CGPoint) = ^BOOL(CGPoint p) { return p.x < w * 0.35 && p.y <= h * 0.45; };
    BOOL (^topR)(CGPoint) = ^BOOL(CGPoint p) { return p.x > w * 0.65 && p.y <= h * 0.45; };
    BOOL (^mid)(CGPoint) = ^BOOL(CGPoint p) { return p.x >= w * 0.35 && p.x <= w * 0.65 && p.y <= h * 0.45; };
    CGFloat (^left)(CGPoint) = ^CGFloat(CGPoint p) { return p.x; };
    CGFloat (^right)(CGPoint) = ^CGFloat(CGPoint p) { return -p.x; };
    CGFloat (^up)(CGPoint) = ^CGFloat(CGPoint p) { return p.y; };
    CGFloat (^down)(CGPoint) = ^CGFloat(CGPoint p) { return -p.y; };
    // Switch diamond: A right, B bottom, X top, Y left
    Put(k, Pick(k, n, face, right), 1); Put(k, Pick(k, n, face, down), 2);
    Put(k, Pick(k, n, face, up), 3);    Put(k, Pick(k, n, face, left), 4);
    Put(k, Pick(k, n, dpad, up), 10);   Put(k, Pick(k, n, dpad, down), 11);
    Put(k, Pick(k, n, dpad, left), 12); Put(k, Pick(k, n, dpad, right), 13);
    Put(k, Pick(k, n, topL, right), 16);                                     // L3
    Put(k, Pick(k, n, topL, up), 6);    Put(k, Pick(k, n, topL, up), 8);     // ZL, L
    Put(k, Pick(k, n, topR, left), 7);                                       // R3
    Put(k, Pick(k, n, topR, up), 5);    Put(k, Pick(k, n, topR, up), 9);     // ZR, R
    Put(k, Pick(k, n, mid, left), 14);  Put(k, Pick(k, n, mid, right), 15);  // minus, plus
    Ivar rv = class_getInstanceVariable(NSClassFromString(@"DmGamepad"), "_ring");
    CAShapeLayer *ring = rv ? object_getIvar(pad, rv) : nil;
    if (ring.path) {
        CGRect b = CGPathGetBoundingBox(ring.path);
        Orig[0] = [pad.layer convertPoint:CGPointMake(CGRectGetMidX(b), CGRectGetMidY(b)) fromLayer:ring];
        OrigR[0] = b.size.width / 2;
    }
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
        if (hypot(p.x - c.x, p.y - c.y) < OrigR[i]) return -2;
    }
    return -1;
}

static CGPoint Remap(UIView *pad, int i, CGPoint p) {
    if (i == -1) return p;
    if (i == -2) return CGPointMake(pad.bounds.size.width * 0.6, pad.bounds.size.height * 0.45);
    CGFloat k = OrigR[i] / (B[i].r * Unit(pad));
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
    t.foregroundColor = [UIColor colorWithWhite:1 alpha:0.88].CGColor;
    [host addSublayer:t];
}

// small Xbox name sitting on the top edge of a button
static void Badge(CALayer *host, NSString *name, CGFloat width) {
    if (!name.length) return;
    CGFloat w = 12 + name.length * 6;
    CATextLayer *t = [CATextLayer layer];
    t.name = @"badge";
    t.string = name; t.fontSize = 10;
    t.alignmentMode = kCAAlignmentCenter;
    t.contentsScale = UIScreen.mainScreen.scale;
    t.foregroundColor = [Hex(0xECEEF4) colorWithAlphaComponent:0.85].CGColor;
    t.backgroundColor = [Hex(0x0F131F) colorWithAlphaComponent:0.45].CGColor;
    t.cornerRadius = 4;
    t.frame = CGRectMake((width - w) / 2, -7, w, 13);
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
        c.fillColor = [Hex(0x0F131F) colorWithAlphaComponent:0.28].CGColor;
        c.strokeColor = [Hex(B[i].color) colorWithAlphaComponent:0.6].CGColor;
        c.lineWidth = 1.5;
        // index order follows table B
        NSArray *names = @[@"L", @"A", @"B", @"X", @"Y", @"ZR", @"ZL", @"R3", @"L", @"R",
                           @"", @"", @"", @"", @"", @"", @""];
        NSString *badge = names[i];
        BOOL hasIcon = B[i].icon.length > 0, hasText = B[i].text.length > 0;
        if (hasIcon) {
            CAShapeLayer *ic = [CAShapeLayer layer];
            ic.fillColor = [UIColor colorWithWhite:1 alpha:0.88].CGColor;
            ic.fillRule = kCAFillRuleEvenOdd;
            ic.path = Icon(B[i].icon, d * 0.5, CGPointMake(r, hasText ? r * 0.82 : r)).CGPath;
            [c addSublayer:ic];
        }
        if (hasText) {
            CGFloat size = hasIcon ? MAX(9, r * 0.32) : MIN(r * 0.72, 24 * u);
            CGFloat y = hasIcon ? d * 0.66 : r - size * 0.65;
            Text(c, B[i].text, CGRectMake(-10, y, d + 20, size * 1.4), size);
        }
        Badge(c, badge, d);
        [root addSublayer:c];
        [all addObject:c];
    }
    CAShapeLayer *knob = [CAShapeLayer layer];
    knob.bounds = CGRectMake(0, 0, 54 * u, 54 * u);
    knob.position = NewC(pad, 0);
    knob.path = [UIBezierPath bezierPathWithOvalInRect:knob.bounds].CGPath;
    knob.fillColor = [Hex(0x2C3450) colorWithAlphaComponent:0.25].CGColor;
    knob.strokeColor = Hex(0xD9944A).CGColor;
    knob.lineWidth = 4;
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

// ---- chakra gauge: read its colours from the screen ----
// Chakra needed by each entry of defs (0 = always shown). Adjust to taste.
//                             ULT  TEAM  J1    J2    CDASH DASH GRAB COUNTER HIDE
static const double Need[] = { .40, 0,    .20,  .20,  .15, .25,  0,   0,   0,      0,   0,   0 };
enum { SAMPLES = 20 };
static double Chakra = 1;          // 0..1
static double Storm = 1;           // 0..1, the orange gauge (TEAM needs it full)
// 1P chakra bar as fractions of the game's 16:9 picture
static const double BarL = .108, BarR = .413, BarY = .1327;
static const double StormL = .285, StormR = .408, StormY = .157;

// filled part of the bar from the left; 1 (show everything) if the screen can't be read
static double Level(UIWindow *w, double BarL, double BarR, double BarY, BOOL orange) {
    // where the picture sits: the app's "Picture" setting is Fit or Fill
    CGSize sz = w.bounds.size;
    const char *mode = getenv("DM_PICTURE_FIT");
    BOOL fill = mode && strcmp(mode, "fill") == 0;
    CGFloat sx = sz.width / 16, sy = sz.height / 9, k = fill ? MAX(sx, sy) : MIN(sx, sy);
    CGFloat W = 16 * k, H = 9 * k, left = (sz.width - W) / 2;
    CGFloat y = (sz.height - H) / 2 + H * BarY;
    int x0 = floor(left + W * BarL), n = ceil(left + W * BarR) - x0 + 1;
    uint8_t *buf = calloc(n, 4);
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(buf, n, 1, 8, n * 4, cs,
                                             (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(cs);
    if (!ctx) { free(buf); return 1; }
    CGContextTranslateCTM(ctx, 0, 1);
    CGContextScaleCTM(ctx, 1, -1);
    CGContextTranslateCTM(ctx, -x0, -floor(y));
    UIGraphicsPushContext(ctx);
    BOOL ok = [w drawViewHierarchyInRect:w.bounds afterScreenUpdates:NO];
    UIGraphicsPopContext();
    int filled = 0, miss = 0, sum = 0;
    for (int i = 0; i < SAMPLES; i++) {
        double x = left + W * (BarL + (BarR - BarL) * (i + 0.5) / SAMPLES);
        uint8_t *px = buf + 4 * ((int)x - x0);
        sum += px[0] + px[1] + px[2];
        BOOL blue = orange ? (px[0] > 180 && px[1] > 100 && px[2] < 130)   // orange = filled
                           : (px[2] > 150 && px[2] > px[0] + 40);             // blue = filled
        if (miss < 2) {
            if (blue) { filled = i + 1; miss = 0; } else miss++;
        }
    }
    CGContextRelease(ctx);
    free(buf);
    return ok && sum > 0 ? (double)filled / SAMPLES : 1;
}

// ---- shortcut buttons ----
// A stand-in finger: the game handles it exactly like a real touch
@interface SkinTouch : NSObject
@property (nonatomic) CGPoint point;
@property (nonatomic) UITouchPhase phase;
@property (nonatomic, weak) UIView *view;
@end
@implementation SkinTouch
- (CGPoint)locationInView:(UIView *)v { return self.point; }
- (CGPoint)preciseLocationInView:(UIView *)v { return self.point; }
- (CGPoint)previousLocationInView:(UIView *)v { return self.point; }
- (UITouchType)type { return UITouchTypeDirect; }
- (NSTimeInterval)timestamp { return NSProcessInfo.processInfo.systemUptime; }
- (NSUInteger)tapCount { return 1; }
- (CGFloat)force { return 0; }
- (CGFloat)maximumPossibleForce { return 0; }
- (CGFloat)majorRadius { return 10; }
- (UIWindow *)window { return self.view.window; }
// anything else a UITouch might be asked: answer nil/zero instead of crashing
- (NSMethodSignature *)methodSignatureForSelector:(SEL)sel {
    return [super methodSignatureForSelector:sel] ?: [NSMethodSignature signatureWithObjCTypes:"@@:"];
}
- (void)forwardInvocation:(NSInvocation *)inv {
    void *zero = NULL;
    [inv setReturnValue:&zero];
}
@end

typedef void (*TouchFn)(id, SEL, NSSet *, UIEvent *);
static TouchFn GameBegan, GameMoved, GameEnded;   // the game's own handlers

static void Tap(UIView *pad, int button, double delay, double hold) {
    SkinTouch *t = [SkinTouch new];
    t.view = pad;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        t.point = OldC(pad, button);
        t.phase = UITouchPhaseBegan;
        GameBegan(pad, NSSelectorFromString(@"touchesBegan:withEvent:"), [NSSet setWithObject:t], nil);
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((delay + hold) * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        t.phase = UITouchPhaseEnded;
        GameEnded(pad, NSSelectorFromString(@"touchesEnded:withEvent:"), [NSSet setWithObject:t], nil);
    });
}

// The app's right stick floats: a finger on empty space in its right area.
// Change team leader = put a finger there, flick it sideways, lift.
// (Don't use controlAt: here. It answers YES all over the free stick area.)
static void Flick(UIView *pad, CGFloat dir) {
    SEL area = NSSelectorFromString(@"inRightArea:"), face = NSSelectorFromString(@"faceAt:"),
        radius = NSSelectorFromString(@"stickR:");
    Ivar sticks = class_getInstanceVariable(PadClass, "_stick");
    if (!GameMoved || !sticks || ![pad respondsToSelector:area] || ![pad respondsToSelector:face]
        || ![pad respondsToSelector:radius]) return;
    void *const *held = (void *const *)((uint8_t *)(__bridge void *)pad + ivar_getOffset(sticks));
    if (held[1]) return;       // a real finger is already on the right stick
    CGFloat R = ((double (*)(id, SEL, int))objc_msgSend)(pad, radius, 1);
    CGSize sz = pad.bounds.size;
    CGPoint start = CGPointZero;
    CGFloat clear = 0;         // pick the spot farthest from the app's own buttons
    for (int gy = 0; gy < 8; gy++) for (int gx = 0; gx < 8; gx++) {
        CGPoint p = CGPointMake(sz.width * (.54 + .03 * gx), sz.height * (.25 + .07 * gy));
        if (!((BOOL (*)(id, SEL, CGPoint))objc_msgSend)(pad, area, p)) continue;
        if (((NSUInteger (*)(id, SEL, CGPoint))objc_msgSend)(pad, face, p)) continue;
        CGFloat gap = CGFLOAT_MAX;
        for (int i = 1; i < COUNT; i++)
            gap = MIN(gap, hypot(p.x - Orig[i].x, p.y - Orig[i].y) - OrigR[i]);
        if (gap > clear) { clear = gap; start = p; }
    }
    if (clear <= 0) return;
    SkinTouch *t = [SkinTouch new];
    t.view = pad; t.point = start; t.phase = UITouchPhaseBegan;
    GameBegan(pad, NSSelectorFromString(@"touchesBegan:withEvent:"), [NSSet setWithObject:t], nil);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        t.point = CGPointMake(start.x + dir * R, start.y);
        t.phase = UITouchPhaseMoved;
        GameMoved(pad, NSSelectorFromString(@"touchesMoved:withEvent:"), [NSSet setWithObject:t], nil);
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.22 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        t.phase = UITouchPhaseEnded;
        GameEnded(pad, NSSelectorFromString(@"touchesEnded:withEvent:"), [NSSet setWithObject:t], nil);
    });
}

static void AddMacro(UIView *pad);

@interface SkinMacro : NSObject
@end
@implementation SkinMacro
+ (void)run:(UIButton *)btn {
    UIView *pad = objc_getAssociatedObject(btn, "pad");
    NSArray<NSNumber *> *seq = objc_getAssociatedObject(btn, "seq");
    if (!pad) return;
    if (seq.count == 0) {   // HIDE: fade everything, buttons keep working
        BOOL hide = ![objc_getAssociatedObject(pad, "faded") boolValue];
        objc_setAssociatedObject(pad, "faded", @(hide), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        AddMacro(pad);
        return;
    }
    if (!GameBegan || !GameEnded) return;
    if (seq.firstObject.intValue == 8) {   // charged chakra dash: X, then keep B held
        Tap(pad, 3, 0, 0.09);
        Tap(pad, 2, 0.18, 0.9);
        return;
    }
    if (seq.firstObject.intValue >= 6) {   // 6 = leader left, 7 = leader right
        Flick(pad, seq.firstObject.intValue == 6 ? -1 : 1);
        return;
    }
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleHeavy] impactOccurred];
    btn.enabled = NO;
    if (seq.firstObject.intValue == 5) {   // hold guard (5), press the second button
        Tap(pad, 5, 0, 0.3);
        Tap(pad, seq[1].intValue, 0.08, 0.12);
    } else {
        // XXXA needs quicker presses than the other chains
        double step = seq.count == 4 ? 0.12 : 0.18, hold = seq.count == 4 ? 0.06 : 0.09;
        for (NSUInteger i = 0; i < seq.count; i++) Tap(pad, seq[i].intValue, i * step, hold);
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((seq.count * 0.18 + 0.1) * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{ btn.enabled = YES; });
}
@end

static void AddMacro(UIView *pad) {
    UIView *host = pad.superview;
    if (!host) return;
    NSArray<UIButton *> *list = objc_getAssociatedObject(pad, "macros");
    // title, color, sequence (1 attack, 2 jump, 3 chakra, 4 shuriken), x, y, size
    // sequence: 1 attack, 2 jump, 3 chakra, 4 shuriken; empty = show/hide
    NSArray *defs = @[
        @[@"ULT XXA", @0xC9AE6B, @[@3, @3, @1], @604, @203, @50, @"ultimate"],
        @[@"TEAM ULT", @0xC9AE6B, @[@3, @3, @3, @1], @646, @156, @50, @"team"],
        @[@"JUTSU 1", @0x6FA8C9, @[@3, @1], @566, @320, @48, @"scroll"],
        @[@"JUTSU 2", @0x6FA8C9, @[@3, @4], @577, @259, @48, @"orb"],
        @[@"C-DASH", @0x6FA8C9, @[@3, @2], @644, @268, @46, @"cdash"],
        @[@"HOLD DASH", @0x6FA8C9, @[@8], @678, @216, @46, @"chdash"],
        @[@"DASH", @0xC9CCD3, @[@2, @2], @632, @328, @46, @"dash"],
        @[@"GRAB", @0x9AA0BC, @[@5, @1], @602, @108, @42, @"grab"],     // guard + attack
        @[@"COUNTER", @0x9AA0BC, @[@5, @4], @650, @108, @42, @"counter"],  // guard + shuriken
        @[@"LEADER", @0xD9944A, @[@6], @418, @350, @36, @"left"],
        @[@"LEADER", @0xD9944A, @[@7], @464, @350, @36, @"right"],
        @[@"HIDE", @0xC9CCD3, @[], @510, @350, @36, @"eye"],
    ];
    if (!list) {
        NSMutableArray *made = [NSMutableArray array];
        for (NSArray *d in defs) {
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
            [btn setTitle:d[0] forState:UIControlStateNormal];
            btn.titleLabel.font = [UIFont fontWithName:@"AvenirNextCondensed-HeavyItalic" size:13];
            btn.backgroundColor = [Hex(0x0F131F) colorWithAlphaComponent:0.28];
            btn.layer.borderColor = [Hex([d[1] unsignedIntValue]) colorWithAlphaComponent:0.6].CGColor;
            btn.layer.borderWidth = 1.5;
            btn.contentVerticalAlignment = UIControlContentVerticalAlignmentBottom;
            CAShapeLayer *glyph = [CAShapeLayer layer];
            glyph.fillColor = [UIColor colorWithWhite:1 alpha:0.88].CGColor;
            glyph.fillRule = kCAFillRuleEvenOdd;
            [btn.layer addSublayer:glyph];
            objc_setAssociatedObject(btn, "glyph", glyph, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            btn.titleLabel.adjustsFontSizeToFitWidth = YES;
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
        CAShapeLayer *glyph = objc_getAssociatedObject(btn, "glyph");
        glyph.path = Icon(defs[i][6], size * 0.46, CGPointMake(size / 2, size * 0.41)).CGPath;
        btn.titleLabel.font = [UIFont fontWithName:@"AvenirNextCondensed-HeavyItalic" size:size * 0.19];
        btn.contentEdgeInsets = UIEdgeInsetsMake(0, 2, size * 0.09, 2);
        CGPoint p = CGPointMake(pad.bounds.size.width * [defs[i][3] doubleValue] / 844,
                                pad.bounds.size.height * [defs[i][4] doubleValue] / 390);
        btn.center = [host convertPoint:p fromView:pad];
        btn.hidden = pad.hidden || !Wide(pad) || Chakra < Need[i];   // TEAM always shows until the storm reader is confirmed
        BOOL faded = [objc_getAssociatedObject(pad, "faded") boolValue];
        btn.alpha = (faded && i + 1 < list.count) ? 0.08 : 1;
        ((CALayer *)objc_getAssociatedObject(pad, "root")).opacity = faded ? 0.08 : 1;
        if (btn.superview != host) [host addSubview:btn];
        // shortcut buttons show the presses they send
        NSArray<NSNumber *> *seq = defs[i][2];
        if (seq.count && !objc_getAssociatedObject(btn, "badged")) {
            NSDictionary *x = @{@1: @"A", @2: @"B", @3: @"X", @4: @"Y", @5: @"ZR+", @6: @"R ←", @7: @"R →", @8: @"XB ●"};
            NSMutableArray *parts = [NSMutableArray array];
            for (NSNumber *n in seq) [parts addObject:x[n]];
            NSString *name = [[parts componentsJoinedByString:@" "]
                stringByReplacingOccurrencesOfString:@"+ " withString:@"+"];
            Badge(btn.layer, name, size);
            objc_setAssociatedObject(btn, "badged", @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    }
}

static void Watch(UIView *pad) {
    static NSTimer *timer;
    static __weak UIView *current;
    current = pad;
    if (timer) return;
    timer = [NSTimer scheduledTimerWithTimeInterval:0.3 repeats:YES block:^(NSTimer *t) {
        UIView *p = current;
        if (!p.window || !Wide(p)) return;
        Chakra = Level(p.window, BarL, BarR, BarY, NO);
        Storm = Level(p.window, StormL, StormR, StormY, YES);
        AddMacro(p);
    }];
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

    GameBegan = (TouchFn)method_getImplementation(class_getInstanceMethod(PadClass, NSSelectorFromString(@"touchesBegan:withEvent:")));
    GameEnded = (TouchFn)method_getImplementation(class_getInstanceMethod(PadClass, NSSelectorFromString(@"touchesEnded:withEvent:")));
    GameMoved = (TouchFn)method_getImplementation(class_getInstanceMethod(PadClass, NSSelectorFromString(@"touchesMoved:withEvent:")));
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

    SEL lay = @selector(layoutSubviews);
    void (*oLay)(id, SEL) = (void *)method_getImplementation(class_getInstanceMethod(PadClass, lay));
    Swap(PadClass, lay, ^(UIView *self) {
        oLay(self, lay);
        if (!Wide(self)) return;
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        ReadOriginals(self);
        Build(self);
        HideOriginals(self);
        [self.layer addSublayer:objc_getAssociatedObject(self, "root")];
        [CATransaction commit];
        AddMacro(self);
        Watch(self);
    });
}

__attribute__((constructor)) static void Init(void) {
    dispatch_async(dispatch_get_main_queue(), ^{ Install(); });
}
