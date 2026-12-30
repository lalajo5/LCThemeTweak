// ThemeTweak.m  --  LCThemeTweak v2 "Theme Studio"
// Build: clang -dynamiclib -fobjc-arc, link UIKit QuartzCore CoreGraphics Foundation PhotosUI AudioToolbox

#import <UIKit/UIKit.h>
#import <PhotosUI/PhotosUI.h>
#import <AudioToolbox/AudioToolbox.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

#pragma mark - Settings keys

#define LCD ([NSUserDefaults standardUserDefaults])

static NSString *const LCK_Enabled    = @"LCT2_Enabled";
static NSString *const LCK_Accent     = @"LCT2_Accent";
static NSString *const LCK_TextOn     = @"LCT2_TextOn";
static NSString *const LCK_TextHex    = @"LCT2_TextHex";
static NSString *const LCK_Font       = @"LCT2_Font";
static NSString *const LCK_FontScale  = @"LCT2_FontScale";
static NSString *const LCK_Appearance = @"LCT2_Appearance";
static NSString *const LCK_Grad       = @"LCT2_Grad";
static NSString *const LCK_GradAnim   = @"LCT2_GradAnim";
static NSString *const LCK_Place      = @"LCT2_Place";
static NSString *const LCK_Blend      = @"LCT2_Blend";
static NSString *const LCK_OvAlpha    = @"LCT2_OvAlpha";
static NSString *const LCK_Blur       = @"LCT2_Blur";
static NSString *const LCK_Dim        = @"LCT2_Dim";
static NSString *const LCK_Parallax   = @"LCT2_Parallax";
static NSString *const LCK_Bars       = @"LCT2_Bars";
static NSString *const LCK_Cells      = @"LCT2_Cells";
static NSString *const LCK_Part       = @"LCT2_Part";
static NSString *const LCK_PartAmt    = @"LCT2_PartAmt";
static NSString *const LCK_Glow       = @"LCT2_Glow";
static NSString *const LCK_BtnIcon    = @"LCT2_BtnIcon";
static NSString *const LCK_BtnSize    = @"LCT2_BtnSize";
static NSString *const LCK_BtnIdle    = @"LCT2_BtnIdle";
static NSString *const LCK_BtnSide    = @"LCT2_BtnSide";
static NSString *const LCK_BtnY       = @"LCT2_BtnY";
static NSString *const LCK_Haptic     = @"LCT2_Haptic";
static NSString *const LCK_Sound      = @"LCT2_Sound";
static NSString *const LCK_Themes     = @"LCT2_Themes";

static void LCRegisterDefaults(void) {
    [LCD registerDefaults:@{
        LCK_Enabled: @YES, LCK_Accent: @"#0A84FF", LCK_TextOn: @NO, LCK_TextHex: @"#FFFFFF",
        LCK_Font: @"System", LCK_FontScale: @1.0, LCK_Appearance: @0, LCK_GradAnim: @NO,
        LCK_Place: @1, LCK_Blend: @0, LCK_OvAlpha: @0.55, LCK_Blur: @0, LCK_Dim: @0.1, LCK_Parallax: @NO,
        LCK_Bars: @NO, LCK_Cells: @0, LCK_Part: @0, LCK_PartAmt: @0.5, LCK_Glow: @NO,
        LCK_BtnIcon: @0, LCK_BtnSize: @1, LCK_BtnIdle: @0.9, LCK_BtnSide: @1, LCK_BtnY: @0.22,
        LCK_Haptic: @2, LCK_Sound: @1
    }];
}

static BOOL LCB(NSString *k) { return [LCD boolForKey:k]; }
static NSInteger LCI(NSString *k) { return [LCD integerForKey:k]; }
static CGFloat LCF(NSString *k) { return (CGFloat)[LCD floatForKey:k]; }
static NSString *LCS(NSString *k) { return [LCD stringForKey:k]; }
static void LCSet(NSString *k, id v) { if (v) [LCD setObject:v forKey:k]; else [LCD removeObjectForKey:k]; }
static NSNumber *LCNumber(id o) { return [o isKindOfClass:[NSNumber class]] ? o : nil; }
static NSString *LCString(id o) { return [o isKindOfClass:[NSString class]] ? o : nil; }

#pragma mark - Colour helpers

static UIColor *LCColor(NSString *hex) {
    if (![hex isKindOfClass:[NSString class]]) return nil;
    NSString *c = [[hex stringByReplacingOccurrencesOfString:@"#" withString:@""] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (c.length != 6) return nil;
    unsigned int rgb = 0;
    if (![[NSScanner scannerWithString:c] scanHexInt:&rgb]) return nil;
    return [UIColor colorWithRed:((rgb >> 16) & 0xFF) / 255.0 green:((rgb >> 8) & 0xFF) / 255.0 blue:(rgb & 0xFF) / 255.0 alpha:1.0];
}

static NSString *LCHex(UIColor *c) {
    CGFloat r = 1, g = 1, b = 1, a = 1;
    if (![c getRed:&r green:&g blue:&b alpha:&a]) {
        CGFloat w = 1;
        if ([c getWhite:&w alpha:&a]) { r = w; g = w; b = w; }
    }
    int R = (int)lround(MAX(0.0, MIN(1.0, r)) * 255.0);
    int G = (int)lround(MAX(0.0, MIN(1.0, g)) * 255.0);
    int B = (int)lround(MAX(0.0, MIN(1.0, b)) * 255.0);
    return [NSString stringWithFormat:@"#%02X%02X%02X", R, G, B];
}

#pragma mark - Haptics & sounds

static SystemSoundID LCSoundForIndex(NSInteger i) {
    switch (i) {
        case 1: return 1104;   // Tock
        case 2: return 1103;   // Tink
        case 3: return 1306;   // Key click
        case 4: return 1108;   // Shutter
        case 5: return 1001;   // Swoosh
        default: return 0;
    }
}

static void LCPlayHaptic(NSInteger i) {
    if (i <= 0) return;
    if (i == 6) { AudioServicesPlaySystemSound(kSystemSoundID_Vibrate); return; }
    UIImpactFeedbackStyle st = UIImpactFeedbackStyleMedium;
    switch (i) {
        case 1: st = UIImpactFeedbackStyleSoft; break;
        case 2: st = UIImpactFeedbackStyleLight; break;
        case 3: st = UIImpactFeedbackStyleMedium; break;
        case 4: st = UIImpactFeedbackStyleHeavy; break;
        case 5: st = UIImpactFeedbackStyleRigid; break;
        default: break;
    }
    UIImpactFeedbackGenerator *g = [[UIImpactFeedbackGenerator alloc] initWithStyle:st];
    [g impactOccurred];
}

static void LCFeedbackTap(void) {
    LCPlayHaptic(LCI(LCK_Haptic));
    SystemSoundID s = LCSoundForIndex(LCI(LCK_Sound));
    if (s) AudioServicesPlaySystemSound(s);
}

static void LCFeedbackSuccess(void) {
    if (LCI(LCK_Haptic) > 0) {
        UINotificationFeedbackGenerator *n = [[UINotificationFeedbackGenerator alloc] init];
        [n notificationOccurred:UINotificationFeedbackTypeSuccess];
    }
    SystemSoundID s = LCSoundForIndex(LCI(LCK_Sound));
    if (s) AudioServicesPlaySystemSound(s);
}

#pragma mark - Preset data

static NSArray<NSDictionary *> *LCAccentPalette(void) {
    return @[
        @{@"n": @"Blue",   @"h": @"#0A84FF"}, @{@"n": @"Purple", @"h": @"#BF5AF2"},
        @{@"n": @"Red",    @"h": @"#FF453A"}, @{@"n": @"Green",  @"h": @"#30D158"},
        @{@"n": @"Orange", @"h": @"#FF9F0A"}, @{@"n": @"Cyan",   @"h": @"#64D2FF"},
        @{@"n": @"Pink",   @"h": @"#FF375F"}, @{@"n": @"Indigo", @"h": @"#5E5CE6"},
        @{@"n": @"Mint",   @"h": @"#63E6E2"}, @{@"n": @"Yellow", @"h": @"#FFD60A"},
        @{@"n": @"White",  @"h": @"#FFFFFF"}, @{@"n": @"Gray",   @"h": @"#8E8E93"}
    ];
}

static NSArray<NSDictionary *> *LCGradientPresets(void) {
    return @[
        @{@"n": @"Cyberpunk",      @"c": @[@"#1F0A47", @"#73106B", @"#0D4073"]},
        @{@"n": @"Midnight Ocean", @"c": @[@"#050F2E", @"#0D3A61"]},
        @{@"n": @"Sunset Vapor",   @"c": @[@"#4A0F3D", @"#A62D38", @"#26134A"]},
        @{@"n": @"Emerald Matrix", @"c": @[@"#03200F", @"#0A4D24"]},
        @{@"n": @"Obsidian Gold",  @"c": @[@"#141416", @"#473610"]},
        @{@"n": @"Aurora",         @"c": @[@"#02131F", @"#0B5A5A", @"#4B2A8C"]},
        @{@"n": @"Rose Quartz",    @"c": @[@"#FFDDE8", @"#FFB3CE"]},
        @{@"n": @"Arctic",         @"c": @[@"#EAF4FF", @"#BFD9FF"]},
        @{@"n": @"Ember",          @"c": @[@"#1A0500", @"#7A1E00", @"#FF8A1F"]},
        @{@"n": @"Slate",          @"c": @[@"#0F1115", @"#2A2F3A"]},
        @{@"n": @"Candy",          @"c": @[@"#FF9ACB", @"#9A7BFF", @"#5EE7FF"]},
        @{@"n": @"Forest",         @"c": @[@"#06150B", @"#1D4D2B", @"#6B8F3A"]}
    ];
}

static NSDictionary *LCTheme(NSString *name, NSString *accent, NSArray *grad, BOOL anim, NSInteger appearance,
                             NSString *font, NSString *text, NSInteger blend, CGFloat alpha, NSInteger particles, BOOL glow) {
    return @{@"name": name, @"accent": accent, @"grad": grad, @"anim": @(anim), @"appearance": @(appearance),
             @"font": font, @"text": (text ?: @""), @"blend": @(blend), @"ovAlpha": @(alpha),
             @"particles": @(particles), @"glow": @(glow), @"place": @1};
}

static NSArray<NSDictionary *> *LCPresetThemes(void) {
    return @[
        LCTheme(@"Cyberpunk",   @"#FF2BD6", @[@"#1F0A47", @"#73106B", @"#0D4073"], YES, 1, @"Mono",       @"#F5E9FF", 1, 0.90, 0, YES),
        LCTheme(@"Midnight",    @"#64D2FF", @[@"#050F2E", @"#0D3A61"],             NO,  1, @"Rounded",    @"",        1, 0.85, 4, NO),
        LCTheme(@"Sunset",      @"#FF9F0A", @[@"#4A0F3D", @"#A62D38", @"#26134A"], YES, 1, @"Serif",      @"",        1, 0.85, 3, NO),
        LCTheme(@"Matrix",      @"#30D158", @[@"#03200F", @"#0A4D24"],             NO,  1, @"Mono",       @"#B6FFC9", 1, 0.90, 2, NO),
        LCTheme(@"Gold",        @"#FFD60A", @[@"#141416", @"#473610"],             NO,  1, @"Didot",      @"#FFF3C4", 1, 0.90, 0, YES),
        LCTheme(@"Sakura",      @"#FF4F8B", @[@"#FFDDE8", @"#FFB3CE"],             NO,  2, @"Rounded",    @"#4A1030", 1, 0.80, 1, NO),
        LCTheme(@"Arctic",      @"#0A84FF", @[@"#EAF4FF", @"#BFD9FF"],             NO,  2, @"System",     @"",        1, 0.80, 1, NO),
        LCTheme(@"Neon Nights", @"#BF5AF2", @[@"#0B0020", @"#3A0CA3", @"#F72585"], YES, 1, @"Futura",     @"#FFFFFF", 1, 0.90, 2, YES),
        LCTheme(@"Aurora",      @"#63E6E2", @[@"#02131F", @"#0B5A5A", @"#4B2A8C"], YES, 1, @"Optima",     @"",        1, 0.90, 2, NO),
        LCTheme(@"Ink",         @"#FFFFFF", @[@"#000000", @"#1C1C1E"],             NO,  1, @"AvenirNext", @"#FFFFFF", 0, 0.60, 0, NO)
    ];
}

static NSArray<NSDictionary *> *LCFontTable(void) {
    static NSArray *t;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        t = @[
            @{@"k": @"System",      @"t": @"System",            @"r": @"", @"b": @""},
            @{@"k": @"Rounded",     @"t": @"Rounded",           @"r": @"", @"b": @""},
            @{@"k": @"Serif",       @"t": @"Serif",             @"r": @"", @"b": @""},
            @{@"k": @"Mono",        @"t": @"Monospace",         @"r": @"", @"b": @""},
            @{@"k": @"AvenirNext",  @"t": @"Avenir Next",       @"r": @"AvenirNext-Regular", @"b": @"AvenirNext-Bold"},
            @{@"k": @"HelveticaNeue", @"t": @"Helvetica Neue",  @"r": @"HelveticaNeue", @"b": @"HelveticaNeue-Bold"},
            @{@"k": @"Georgia",     @"t": @"Georgia",           @"r": @"Georgia", @"b": @"Georgia-Bold"},
            @{@"k": @"Menlo",       @"t": @"Menlo",             @"r": @"Menlo-Regular", @"b": @"Menlo-Bold"},
            @{@"k": @"Courier",     @"t": @"Courier New",       @"r": @"CourierNewPSMT", @"b": @"CourierNewPS-BoldMT"},
            @{@"k": @"Futura",      @"t": @"Futura",            @"r": @"Futura-Medium", @"b": @"Futura-Bold"},
            @{@"k": @"Optima",      @"t": @"Optima",            @"r": @"Optima-Regular", @"b": @"Optima-Bold"},
            @{@"k": @"Palatino",    @"t": @"Palatino",          @"r": @"Palatino-Roman", @"b": @"Palatino-Bold"},
            @{@"k": @"Baskerville", @"t": @"Baskerville",       @"r": @"Baskerville", @"b": @"Baskerville-Bold"},
            @{@"k": @"Didot",       @"t": @"Didot",             @"r": @"Didot", @"b": @"Didot-Bold"},
            @{@"k": @"Copperplate", @"t": @"Copperplate",       @"r": @"Copperplate", @"b": @"Copperplate-Bold"},
            @{@"k": @"Typewriter",  @"t": @"American Typewriter", @"r": @"AmericanTypewriter", @"b": @"AmericanTypewriter-Bold"},
            @{@"k": @"MarkerFelt",  @"t": @"Marker Felt",       @"r": @"MarkerFelt-Thin", @"b": @"MarkerFelt-Wide"},
            @{@"k": @"Chalkboard",  @"t": @"Chalkboard SE",     @"r": @"ChalkboardSE-Regular", @"b": @"ChalkboardSE-Bold"},
            @{@"k": @"Noteworthy",  @"t": @"Noteworthy",        @"r": @"Noteworthy-Light", @"b": @"Noteworthy-Bold"},
            @{@"k": @"Verdana",     @"t": @"Verdana",           @"r": @"Verdana", @"b": @"Verdana-Bold"},
            @{@"k": @"Trebuchet",   @"t": @"Trebuchet MS",      @"r": @"TrebuchetMS", @"b": @"TrebuchetMS-Bold"},
            @{@"k": @"GillSans",    @"t": @"Gill Sans",         @"r": @"GillSans", @"b": @"GillSans-Bold"}
        ];
    });
    return t;
}

static NSDictionary *LCFontEntry(NSString *key) {
    for (NSDictionary *d in LCFontTable()) if ([d[@"k"] isEqualToString:key]) return d;
    return LCFontTable().firstObject;
}

#pragma mark - Associated-object keys

static char kBGKey, kFontOrigKey, kFontAppliedKey, kColOrigKey, kColAppliedKey, kTintKey;
static char kCellBGKey, kCellCfgKey, kBarStoreKey, kBarMarkKey, kWinTintKey;
static char kRowKey, kValKey, kThemeKey;

#pragma mark - Theming facets (applied per view, always reversible)

@interface LCCtx : NSObject
@property (nonatomic, strong) UIColor *accent;
@property (nonatomic, strong) UIColor *textColor;
@property (nonatomic, copy) NSString *fontKey;
@property (nonatomic, assign) CGFloat fontScale;
@property (nonatomic, assign) CGFloat winArea;
@property (nonatomic, assign) BOOL fontActive;
@property (nonatomic, assign) BOOL clearBG;
@property (nonatomic, assign) BOOL bars;
@property (nonatomic, assign) NSInteger cells;
@property (nonatomic, strong) NSSet *skipSet;
@end
@implementation LCCtx
@end

static BOOL LCSameFont(UIFont *a, UIFont *b) {
    if (a == b) return YES;
    if (!a || !b) return NO;
    return [a.fontName isEqualToString:b.fontName] && fabs(a.pointSize - b.pointSize) < 0.01;
}

static BOOL LCIsIconFont(UIFont *f) {
    NSString *n = f.fontName.lowercaseString;
    for (NSString *bad in @[@"icon", @"awesome", @"glyph", @"symbol", @"material", @"feather", @"fontello", @"emoji", @"ionicons"]) {
        if ([n containsString:bad]) return YES;
    }
    return NO;
}

static BOOL LCFontIsBold(UIFont *f) {
    if (f.fontDescriptor.symbolicTraits & UIFontDescriptorTraitBold) return YES;
    NSDictionary *traits = [f.fontDescriptor objectForKey:UIFontDescriptorTraitsAttribute];
    NSNumber *w = traits[UIFontWeightTrait];
    return w != nil && w.doubleValue >= 0.3;
}

static UIFont *LCMakeFont(UIFont *base, NSString *key, CGFloat scale) {
    CGFloat size = MAX(6.0, base.pointSize * scale);
    if (key.length == 0 || [key isEqualToString:@"System"]) {
        if (fabs(scale - 1.0) < 0.001) return base;
        return [base fontWithSize:size];
    }
    BOOL bold = LCFontIsBold(base);
    UIFontWeight weight = bold ? UIFontWeightBold : UIFontWeightRegular;
    if ([key isEqualToString:@"Rounded"] || [key isEqualToString:@"Serif"]) {
        UIFont *sys = [UIFont systemFontOfSize:size weight:weight];
        UIFontDescriptorSystemDesign design = [key isEqualToString:@"Rounded"] ? UIFontDescriptorSystemDesignRounded : UIFontDescriptorSystemDesignSerif;
        UIFontDescriptor *d = [sys.fontDescriptor fontDescriptorWithDesign:design];
        return d ? [UIFont fontWithDescriptor:d size:size] : sys;
    }
    if ([key isEqualToString:@"Mono"]) return [UIFont monospacedSystemFontOfSize:size weight:weight];
    NSDictionary *e = LCFontEntry(key);
    NSString *name = bold ? e[@"b"] : e[@"r"];
    UIFont *f = name.length ? [UIFont fontWithName:name size:size] : nil;
    return f ?: [UIFont systemFontOfSize:size weight:weight];
}

static BOOL LCLabelIsRich(UILabel *l) {
    NSAttributedString *a = l.attributedText;
    if (a.length == 0) return NO;
    NSRange r = NSMakeRange(0, 0);
    (void)[a attributesAtIndex:0 effectiveRange:&r];
    return r.length < a.length;
}

static BOOL LCIsNeutral(UIColor *col, UITraitCollection *tc, CGFloat *outAlpha) {
    UIColor *r = [col resolvedColorWithTraitCollection:tc];
    CGFloat h = 0, s = 0, b = 0, a = 1;
    if (![r getHue:&h saturation:&s brightness:&b alpha:&a]) return NO;
    if (outAlpha) *outAlpha = a;
    return s < 0.2;
}

static void LCThemeTextView(UIView *v, LCCtx *c) {
    BOOL isLabel = [v isKindOfClass:[UILabel class]];
    BOOL isField = [v isKindOfClass:[UITextField class]];
    if (!isLabel && !isField) return;

    // ---- font ----
    UIFont *appliedF = objc_getAssociatedObject(v, &kFontAppliedKey);
    if (c.fontActive || appliedF) {
        if (!(isLabel && LCLabelIsRich((UILabel *)v))) {
            UIFont *cur = [v valueForKey:@"font"];
            if (cur) {
                UIFont *orig = objc_getAssociatedObject(v, &kFontOrigKey);
                BOOL ours = (appliedF != nil && LCSameFont(cur, appliedF));
                if (!ours) {
                    orig = cur;
                    objc_setAssociatedObject(v, &kFontOrigKey, cur, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    objc_setAssociatedObject(v, &kFontAppliedKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
                if (c.fontActive && orig && !LCIsIconFont(orig)) {
                    UIFont *nf = LCMakeFont(orig, c.fontKey, c.fontScale);
                    if (!LCSameFont(nf, cur)) [v setValue:nf forKey:@"font"];
                    UIFont *now = [v valueForKey:@"font"];
                    objc_setAssociatedObject(v, &kFontAppliedKey, (now ?: nf), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                } else if (ours && orig) {
                    [v setValue:orig forKey:@"font"];
                    objc_setAssociatedObject(v, &kFontAppliedKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    objc_setAssociatedObject(v, &kFontOrigKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
            }
        }
    }

    // ---- colour ----
    UIColor *appliedC = objc_getAssociatedObject(v, &kColAppliedKey);
    if (c.textColor || appliedC) {
        if (!(isLabel && LCLabelIsRich((UILabel *)v))) {
            UIColor *curC = [v valueForKey:@"textColor"];
            if (curC) {
                UIColor *origC = objc_getAssociatedObject(v, &kColOrigKey);
                BOOL oursC = (appliedC != nil && [curC isEqual:appliedC]);
                if (!oursC) {
                    origC = curC;
                    objc_setAssociatedObject(v, &kColOrigKey, curC, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    objc_setAssociatedObject(v, &kColAppliedKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
                CGFloat al = 1.0;
                BOOL inButton = [v.superview isKindOfClass:[UIButton class]];
                if (c.textColor && origC && !inButton && LCIsNeutral(origC, v.traitCollection, &al)) {
                    CGFloat base = CGColorGetAlpha(c.textColor.CGColor);
                    UIColor *nc = [c.textColor colorWithAlphaComponent:al * base];
                    if (![curC isEqual:nc]) [v setValue:nc forKey:@"textColor"];
                    objc_setAssociatedObject(v, &kColAppliedKey, nc, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                } else if (oursC && origC) {
                    [v setValue:origC forKey:@"textColor"];
                    objc_setAssociatedObject(v, &kColAppliedKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    objc_setAssociatedObject(v, &kColOrigKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
            }
        }
    }
}

static BOOL LCEligible(UIView *v, CGFloat winArea) {
    if (v.hidden || v.alpha < 0.01) return NO;
    if ([v isKindOfClass:[UIControl class]] || [v isKindOfClass:[UIImageView class]] || [v isKindOfClass:[UILabel class]] ||
        [v isKindOfClass:[UIVisualEffectView class]] || [v isKindOfClass:[UINavigationBar class]] ||
        [v isKindOfClass:[UITabBar class]] || [v isKindOfClass:[UIToolbar class]] || [v isKindOfClass:[UISearchBar class]]) return NO;
    NSString *cn = NSStringFromClass([v class]);
    if ([cn containsString:@"Effect"] || [cn containsString:@"Backdrop"] || [cn containsString:@"Dimming"] || [cn containsString:@"Shadow"]) return NO;
    return (v.bounds.size.width * v.bounds.size.height) >= winArea * 0.25;
}

static void LCSetBG(UIView *v, BOOL clear) {
    id st = objc_getAssociatedObject(v, &kBGKey);
    if (clear) {
        UIColor *cur = v.backgroundColor;
        if (cur == nil || CGColorGetAlpha(cur.CGColor) < 0.001) return;
        if (st == nil) objc_setAssociatedObject(v, &kBGKey, cur, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        v.backgroundColor = [UIColor clearColor];
    } else if (st != nil) {
        v.backgroundColor = [st isKindOfClass:[UIColor class]] ? st : nil;
        objc_setAssociatedObject(v, &kBGKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

static void LCTintFacet(UIView *v, UIColor *color) {
    NSString *prop = nil;
    if ([v isKindOfClass:[UISwitch class]]) prop = @"onTintColor";
    else if ([v isKindOfClass:[UISlider class]]) prop = @"minimumTrackTintColor";
    else if ([v isKindOfClass:[UIProgressView class]]) prop = @"progressTintColor";
    else if ([v isKindOfClass:[UIPageControl class]]) prop = @"currentPageIndicatorTintColor";
    if (!prop) return;
    id st = objc_getAssociatedObject(v, &kTintKey);
    if (color) {
        if (st == nil) {
            id orig = [v valueForKey:prop];
            objc_setAssociatedObject(v, &kTintKey, (orig ?: (id)[NSNull null]), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        id curv = [v valueForKey:prop];
        if (![curv isEqual:color]) [v setValue:color forKey:prop];
    } else if (st != nil) {
        [v setValue:([st isKindOfClass:[NSNull class]] ? nil : st) forKey:prop];
        objc_setAssociatedObject(v, &kTintKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

static void LCStyleCell(UIView *cell, NSInteger style) {
    BOOL isTV = [cell isKindOfClass:[UITableViewCell class]];
    BOOL isCV = [cell isKindOfClass:[UICollectionViewListCell class]];
    if (!isTV && !isCV) return;
    id stored = objc_getAssociatedObject(cell, &kCellBGKey);
    if (style == 0) {
        if (stored != nil) {
            cell.backgroundColor = [stored isKindOfClass:[UIColor class]] ? stored : nil;
            id cfg = objc_getAssociatedObject(cell, &kCellCfgKey);
            UIBackgroundConfiguration *bc = [cfg isKindOfClass:[UIBackgroundConfiguration class]] ? cfg : nil;
            if (isTV) ((UITableViewCell *)cell).backgroundConfiguration = bc;
            else ((UICollectionViewListCell *)cell).backgroundConfiguration = bc;
            objc_setAssociatedObject(cell, &kCellBGKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(cell, &kCellCfgKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        return;
    }
    BOOL dark = (cell.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark);
    UIColor *col = (style == 1) ? [UIColor colorWithWhite:1.0 alpha:(dark ? 0.12 : 0.40)] : [UIColor clearColor];
    UIBackgroundConfiguration *existing = isTV ? ((UITableViewCell *)cell).backgroundConfiguration
                                               : ((UICollectionViewListCell *)cell).backgroundConfiguration;
    if (stored == nil) {
        objc_setAssociatedObject(cell, &kCellBGKey, (cell.backgroundColor ?: (id)[NSNull null]), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(cell, &kCellCfgKey, (existing ?: (id)[NSNull null]), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (existing.backgroundColor != nil && [existing.backgroundColor isEqual:col]) return;
    UIBackgroundConfiguration *cfg = [UIBackgroundConfiguration clearConfiguration];
    cfg.backgroundColor = col;
    cell.backgroundColor = [UIColor clearColor];
    if (isTV) ((UITableViewCell *)cell).backgroundConfiguration = cfg;
    else ((UICollectionViewListCell *)cell).backgroundConfiguration = cfg;
}

static void LCStyleBars(UIView *v, BOOL on, UIColor *text) {
    NSString *mark = on ? (text ? LCHex(text) : @"on") : nil;
    if ([v isKindOfClass:[UINavigationBar class]]) {
        UINavigationBar *b = (UINavigationBar *)v;
        NSArray *st = objc_getAssociatedObject(b, &kBarStoreKey);
        if (on) {
            if (st == nil) {
                NSArray *save = @[b.standardAppearance ?: (id)[NSNull null], b.scrollEdgeAppearance ?: (id)[NSNull null], b.compactAppearance ?: (id)[NSNull null]];
                objc_setAssociatedObject(b, &kBarStoreKey, save, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }
            if ([objc_getAssociatedObject(b, &kBarMarkKey) isEqual:mark]) return;
            UINavigationBarAppearance *ap = [[UINavigationBarAppearance alloc] init];
            [ap configureWithTransparentBackground];
            if (text) {
                NSDictionary *at = @{NSForegroundColorAttributeName: text};
                ap.titleTextAttributes = at;
                ap.largeTitleTextAttributes = at;
            }
            b.standardAppearance = ap;
            b.scrollEdgeAppearance = ap;
            b.compactAppearance = ap;
            objc_setAssociatedObject(b, &kBarMarkKey, mark, OBJC_ASSOCIATION_COPY_NONATOMIC);
        } else if (st != nil) {
            if ([st[0] isKindOfClass:[UINavigationBarAppearance class]]) b.standardAppearance = st[0];
            b.scrollEdgeAppearance = [st[1] isKindOfClass:[UINavigationBarAppearance class]] ? st[1] : nil;
            b.compactAppearance = [st[2] isKindOfClass:[UINavigationBarAppearance class]] ? st[2] : nil;
            objc_setAssociatedObject(b, &kBarStoreKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(b, &kBarMarkKey, nil, OBJC_ASSOCIATION_COPY_NONATOMIC);
        }
    } else if ([v isKindOfClass:[UITabBar class]]) {
        UITabBar *b = (UITabBar *)v;
        NSArray *st = objc_getAssociatedObject(b, &kBarStoreKey);
        if (on) {
            if (st == nil) {
                NSArray *save = @[b.standardAppearance ?: (id)[NSNull null], b.scrollEdgeAppearance ?: (id)[NSNull null]];
                objc_setAssociatedObject(b, &kBarStoreKey, save, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }
            if ([objc_getAssociatedObject(b, &kBarMarkKey) isEqual:mark]) return;
            UITabBarAppearance *ap = [[UITabBarAppearance alloc] init];
            [ap configureWithTransparentBackground];
            b.standardAppearance = ap;
            b.scrollEdgeAppearance = ap;
            objc_setAssociatedObject(b, &kBarMarkKey, mark, OBJC_ASSOCIATION_COPY_NONATOMIC);
        } else if (st != nil) {
            if ([st[0] isKindOfClass:[UITabBarAppearance class]]) b.standardAppearance = st[0];
            b.scrollEdgeAppearance = [st[1] isKindOfClass:[UITabBarAppearance class]] ? st[1] : nil;
            objc_setAssociatedObject(b, &kBarStoreKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(b, &kBarMarkKey, nil, OBJC_ASSOCIATION_COPY_NONATOMIC);
        }
    }
}

@class LCBackdropView;
static void LCWalk(UIView *v, LCCtx *c);

#pragma mark - View classes

@interface LCGradientView : UIView
@end
@implementation LCGradientView
+ (Class)layerClass { return [CAGradientLayer class]; }
@end

@interface LCBackdropView : UIView
@property (nonatomic, strong) UIView *content;
@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) LCGradientView *gradientView;
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UIView *dimView;
@property (nonatomic, assign) BOOL parallaxOn;
- (void)configureWithImage:(UIImage *)image colors:(NSArray<UIColor *> *)colors animated:(BOOL)animated blur:(NSInteger)blur dim:(CGFloat)dim parallax:(BOOL)parallax;
@end

@implementation LCBackdropView
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (self) {
        self.userInteractionEnabled = NO;
        self.clipsToBounds = YES;
        self.backgroundColor = [UIColor clearColor];
        _content = [[UIView alloc] initWithFrame:self.bounds];
        [self addSubview:_content];
        _gradientView = [[LCGradientView alloc] initWithFrame:self.bounds];
        [_content addSubview:_gradientView];
        _imageView = [[UIImageView alloc] initWithFrame:self.bounds];
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
        _imageView.clipsToBounds = YES;
        [_content addSubview:_imageView];
        _blurView = [[UIVisualEffectView alloc] initWithEffect:nil];
        [self addSubview:_blurView];
        _dimView = [[UIView alloc] initWithFrame:self.bounds];
        _dimView.backgroundColor = [UIColor blackColor];
        _dimView.alpha = 0;
        [self addSubview:_dimView];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat m = self.parallaxOn ? 26.0 : 0.0;
    self.content.frame = CGRectInset(self.bounds, -m, -m);
    self.gradientView.frame = self.content.bounds;
    self.imageView.frame = self.content.bounds;
    self.blurView.frame = self.bounds;
    self.dimView.frame = self.bounds;
}

- (void)addGradientMotion:(CAGradientLayer *)gl {
    if ([gl animationForKey:@"lcMoveStart"]) return;
    NSArray *s = @[[NSValue valueWithCGPoint:CGPointMake(0, 0)], [NSValue valueWithCGPoint:CGPointMake(1, 0)],
                   [NSValue valueWithCGPoint:CGPointMake(1, 1)], [NSValue valueWithCGPoint:CGPointMake(0, 1)],
                   [NSValue valueWithCGPoint:CGPointMake(0, 0)]];
    NSArray *e = @[[NSValue valueWithCGPoint:CGPointMake(1, 1)], [NSValue valueWithCGPoint:CGPointMake(0, 1)],
                   [NSValue valueWithCGPoint:CGPointMake(0, 0)], [NSValue valueWithCGPoint:CGPointMake(1, 0)],
                   [NSValue valueWithCGPoint:CGPointMake(1, 1)]];
    CAKeyframeAnimation *a1 = [CAKeyframeAnimation animationWithKeyPath:@"startPoint"];
    a1.values = s; a1.duration = 18; a1.repeatCount = HUGE_VALF;
    CAKeyframeAnimation *a2 = [CAKeyframeAnimation animationWithKeyPath:@"endPoint"];
    a2.values = e; a2.duration = 18; a2.repeatCount = HUGE_VALF;
    [gl addAnimation:a1 forKey:@"lcMoveStart"];
    [gl addAnimation:a2 forKey:@"lcMoveEnd"];
}

- (void)configureWithImage:(UIImage *)image colors:(NSArray<UIColor *> *)colors animated:(BOOL)animated blur:(NSInteger)blur dim:(CGFloat)dim parallax:(BOOL)parallax {
    if (self.imageView.image != image) self.imageView.image = image;
    self.imageView.hidden = (image == nil);
    CAGradientLayer *gl = (CAGradientLayer *)self.gradientView.layer;
    BOOL hasGrad = (image == nil && colors.count > 0);
    self.gradientView.hidden = !hasGrad;
    if (hasGrad) {
        NSMutableArray *cg = [NSMutableArray array];
        for (UIColor *c in colors) [cg addObject:(id)c.CGColor];
        if (cg.count == 1) [cg addObject:cg.firstObject];
        gl.colors = cg;
        if (animated) {
            [self addGradientMotion:gl];
        } else {
            [gl removeAnimationForKey:@"lcMoveStart"];
            [gl removeAnimationForKey:@"lcMoveEnd"];
            gl.startPoint = CGPointMake(0, 0);
            gl.endPoint = CGPointMake(1, 1);
        }
    }
    UIBlurEffect *eff = nil;
    if (blur == 1) eff = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    else if (blur == 2) eff = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial];
    else if (blur >= 3) eff = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThickMaterial];
    self.blurView.effect = eff;
    self.dimView.alpha = MAX(0.0, MIN(0.9, dim));
    if (parallax != self.parallaxOn) {
        self.parallaxOn = parallax;
        for (UIMotionEffect *me in [self.content.motionEffects copy]) [self.content removeMotionEffect:me];
        if (parallax) {
            UIInterpolatingMotionEffect *h = [[UIInterpolatingMotionEffect alloc] initWithKeyPath:@"center.x" type:UIInterpolatingMotionEffectTypeTiltAlongHorizontalAxis];
            h.minimumRelativeValue = @(-22); h.maximumRelativeValue = @(22);
            UIInterpolatingMotionEffect *vv = [[UIInterpolatingMotionEffect alloc] initWithKeyPath:@"center.y" type:UIInterpolatingMotionEffectTypeTiltAlongVerticalAxis];
            vv.minimumRelativeValue = @(-22); vv.maximumRelativeValue = @(22);
            UIMotionEffectGroup *g = [[UIMotionEffectGroup alloc] init];
            g.motionEffects = @[h, vv];
            [self.content addMotionEffect:g];
        }
        [self setNeedsLayout];
    }
}
@end

static UIImage *LCDotImage(void) {
    static UIImage *img;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(16, 16)];
        img = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
            [[UIColor whiteColor] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(0, 0, 16, 16)] fill];
        }];
    });
    return img;
}

@interface LCParticleView : UIView
@property (nonatomic, strong) CAEmitterLayer *emitter;
@property (nonatomic, assign) NSInteger pStyle;
@property (nonatomic, assign) CGFloat pAmount;
@property (nonatomic, strong) UIColor *pColor;
@property (nonatomic, assign) CGSize lastSize;
- (void)configureStyle:(NSInteger)style amount:(CGFloat)amount color:(UIColor *)color;
@end

@implementation LCParticleView
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (self) {
        self.userInteractionEnabled = NO;
        _emitter = [CAEmitterLayer layer];
        [self.layer addSublayer:_emitter];
        _pStyle = 0;
    }
    return self;
}

- (void)configureStyle:(NSInteger)style amount:(CGFloat)amount color:(UIColor *)color {
    if (style == self.pStyle && fabs(amount - self.pAmount) < 0.001 && [color isEqual:self.pColor]) return;
    self.pStyle = style; self.pAmount = amount; self.pColor = color;
    [self rebuild];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (!CGSizeEqualToSize(self.lastSize, self.bounds.size)) {
        self.lastSize = self.bounds.size;
        [self rebuild];
    }
}

- (void)rebuild {
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
    CAEmitterLayer *e = self.emitter;
    e.frame = self.bounds;
    if (self.pStyle <= 0 || w < 1) { e.emitterCells = @[]; e.hidden = YES; return; }
    e.hidden = NO;
    CGFloat amt = MAX(0.1, MIN(1.0, self.pAmount));
    CAEmitterCell *c = [CAEmitterCell emitterCell];
    c.contents = (id)LCDotImage().CGImage;
    e.renderMode = kCAEmitterLayerUnordered;
    e.emitterMode = kCAEmitterLayerOutline;
    UIColor *accent = self.pColor ?: [UIColor whiteColor];
    switch (self.pStyle) {
        case 1: { // snow
            e.emitterShape = kCAEmitterLayerLine;
            e.emitterPosition = CGPointMake(w / 2, -8);
            e.emitterSize = CGSizeMake(w, 1);
            c.birthRate = 16 * amt; c.lifetime = 14; c.velocity = 40; c.velocityRange = 25;
            c.emissionLongitude = M_PI_2; c.emissionRange = M_PI / 8; c.yAcceleration = 3;
            c.scale = 0.30; c.scaleRange = 0.2; c.alphaRange = 0.5; c.spinRange = 1;
            c.color = [UIColor colorWithWhite:1 alpha:0.9].CGColor;
            break;
        }
        case 2: { // stars
            e.emitterShape = kCAEmitterLayerRectangle;
            e.emitterMode = kCAEmitterLayerSurface;
            e.emitterPosition = CGPointMake(w / 2, h / 2);
            e.emitterSize = CGSizeMake(w, h);
            e.renderMode = kCAEmitterLayerAdditive;
            c.birthRate = 7 * amt; c.lifetime = 6; c.velocity = 0;
            c.scale = 0.10; c.scaleRange = 0.08; c.alphaSpeed = -0.17;
            c.color = [UIColor colorWithWhite:1 alpha:1].CGColor;
            break;
        }
        case 3: { // embers
            e.emitterShape = kCAEmitterLayerLine;
            e.emitterPosition = CGPointMake(w / 2, h + 8);
            e.emitterSize = CGSizeMake(w, 1);
            e.renderMode = kCAEmitterLayerAdditive;
            c.birthRate = 10 * amt; c.lifetime = 7; c.velocity = 60; c.velocityRange = 40;
            c.emissionLongitude = -M_PI_2; c.emissionRange = M_PI / 5;
            c.scale = 0.22; c.scaleRange = 0.18; c.scaleSpeed = -0.02; c.alphaSpeed = -0.14;
            c.color = accent.CGColor;
            break;
        }
        default: { // bubbles
            e.emitterShape = kCAEmitterLayerLine;
            e.emitterPosition = CGPointMake(w / 2, h + 20);
            e.emitterSize = CGSizeMake(w, 1);
            c.birthRate = 3 * amt; c.lifetime = 12; c.velocity = 35; c.velocityRange = 25;
            c.emissionLongitude = -M_PI_2; c.emissionRange = M_PI / 8;
            c.scale = 0.5; c.scaleRange = 0.4; c.alphaSpeed = -0.05;
            c.color = [UIColor colorWithWhite:1 alpha:0.22].CGColor;
            break;
        }
    }
    e.emitterCells = @[c];
}
@end

@interface LCGlowView : UIView
@property (nonatomic, strong) CAShapeLayer *ring;
@property (nonatomic, assign) CGFloat corner;
- (void)applyColor:(UIColor *)c corner:(CGFloat)r;
@end

@implementation LCGlowView
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (self) {
        self.userInteractionEnabled = NO;
        _corner = 0;
        _ring = [CAShapeLayer layer];
        _ring.fillColor = nil;
        _ring.lineWidth = 3;
        _ring.shadowOffset = CGSizeZero;
        _ring.shadowRadius = 14;
        _ring.shadowOpacity = 1;
        [self.layer addSublayer:_ring];
        [self addPulse];
    }
    return self;
}
- (void)addPulse {
    if ([self.ring animationForKey:@"pulse"]) return;
    CABasicAnimation *p = [CABasicAnimation animationWithKeyPath:@"opacity"];
    p.fromValue = @1.0; p.toValue = @0.35; p.duration = 2.4; p.autoreverses = YES; p.repeatCount = HUGE_VALF;
    p.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [self.ring addAnimation:p forKey:@"pulse"];
}
- (void)didMoveToWindow { [super didMoveToWindow]; if (self.window) [self addPulse]; }
- (void)applyColor:(UIColor *)c corner:(CGFloat)r {
    self.corner = r;
    self.ring.strokeColor = c.CGColor;
    self.ring.shadowColor = c.CGColor;
    [self setNeedsLayout];
    [self addPulse];
}
- (void)layoutSubviews {
    [super layoutSubviews];
    self.ring.frame = self.bounds;
    self.ring.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(self.bounds, 1.5, 1.5) cornerRadius:self.corner].CGPath;
}
@end

@interface LCFloatingButton : UIButton
@property (nonatomic, strong) UIVisualEffectView *glass;
@property (nonatomic, assign) BOOL dragging;
@end

@implementation LCFloatingButton
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (self) {
        _glass = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterialDark]];
        _glass.userInteractionEnabled = NO;
        _glass.clipsToBounds = YES;
        [self insertSubview:_glass atIndex:0];
        self.layer.shadowOffset = CGSizeMake(0, 3);
        self.layer.shadowRadius = 10;
        self.layer.shadowOpacity = 0.55;
        self.layer.borderWidth = 1.2;
        self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.5].CGColor;
        self.accessibilityLabel = @"Theme Studio";
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    self.glass.frame = self.bounds;
    self.glass.layer.cornerRadius = self.bounds.size.width / 2;
    self.layer.cornerRadius = self.bounds.size.width / 2;
    [self sendSubviewToBack:self.glass];
}
@end

@interface LCOverlayWindow : UIWindow
@end
@implementation LCOverlayWindow
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    if (hit == nil || hit == self || hit == self.rootViewController.view) return nil;
    return hit;
}
@end

@interface LCOverlayRootVC : UIViewController
@property (nonatomic, strong) LCParticleView *particles;
@property (nonatomic, strong) LCGlowView *glow;
@end

@interface LCEngine : NSObject
@property (nonatomic, strong) LCOverlayWindow *overlayWindow;
@property (nonatomic, strong) LCOverlayRootVC *overlayRoot;
@property (nonatomic, strong) LCBackdropView *backdrop;
@property (nonatomic, strong) LCFloatingButton *button;
@property (nonatomic, weak) UIWindow *appWindow;
@property (nonatomic, strong) UIImage *wallpaper;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) BOOL triedDisk;
@property (nonatomic, assign) BOOL started;
@property (nonatomic, assign) BOOL pending;
@property (nonatomic, assign) BOOL pendingDeep;
+ (instancetype)shared;
- (void)start;
- (void)refresh;
- (void)refreshLight;
- (UIColor *)accent;
- (UIWindow *)findAppWindow;
- (NSString *)wallpaperPath;
- (void)setWallpaperImage:(UIImage *)img completion:(void (^)(NSString *error))done;
- (void)clearWallpaperQuiet;
- (void)clearWallpaper;
- (void)resetAll;
- (void)openStudio;
- (void)studioClosed;
- (void)toast:(NSString *)text;
- (void)layoutButton;
- (NSDictionary *)currentThemeDict;
- (void)applyThemeDict:(NSDictionary *)t;
@end

@implementation LCOverlayRootVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];
    self.particles = [[LCParticleView alloc] initWithFrame:self.view.bounds];
    self.particles.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.particles];
    self.glow = [[LCGlowView alloc] initWithFrame:self.view.bounds];
    self.glow.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.glow.hidden = YES;
    [self.view addSubview:self.glow];
}
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [[LCEngine shared] layoutButton];
}
- (UIInterfaceOrientationMask)supportedInterfaceOrientations { return UIInterfaceOrientationMaskAll; }
- (BOOL)shouldAutorotate { return YES; }
@end

#pragma mark - Tree walk

static void LCWalk(UIView *v, LCCtx *c) {
    if ([v isKindOfClass:[LCBackdropView class]]) return;
    BOOL saved = c.clearBG;
    if (saved && [c.skipSet containsObject:v]) c.clearBG = NO;
    LCSetBG(v, c.clearBG && LCEligible(v, c.winArea));
    LCTintFacet(v, c.accent);
    LCThemeTextView(v, c);
    LCStyleCell(v, c.cells);
    LCStyleBars(v, c.bars, c.textColor);
    for (UIView *s in v.subviews) LCWalk(s, c);
    c.clearBG = saved;
}

static void LCThemeWindow(UIWindow *w, LCCtx *c) {
    id st = objc_getAssociatedObject(w, &kWinTintKey);
    if (c.accent) {
        if (st == nil) objc_setAssociatedObject(w, &kWinTintKey, (w.tintColor ?: (id)[NSNull null]), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        if (![w.tintColor isEqual:c.accent]) w.tintColor = c.accent;
    } else if (st != nil) {
        w.tintColor = [st isKindOfClass:[UIColor class]] ? st : nil;
        objc_setAssociatedObject(w, &kWinTintKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    c.winArea = w.bounds.size.width * w.bounds.size.height;
    NSMutableSet *skip = [NSMutableSet set];
    UIViewController *p = w.rootViewController.presentedViewController;
    while (p) {
        if (p.isViewLoaded) [skip addObject:p.view];
        p = p.presentedViewController;
    }
    c.skipSet = skip;
    for (UIView *sub in [w.subviews copy]) LCWalk(sub, c);
}

static UIImage *LCDownscale(UIImage *img, CGFloat maxDim) {
    CGSize s = img.size;
    CGFloat m = MAX(s.width, s.height);
    if (m <= maxDim || m <= 0) return img;
    CGFloat k = maxDim / m;
    CGSize ns = CGSizeMake(floor(s.width * k), floor(s.height * k));
    UIGraphicsImageRendererFormat *f = [UIGraphicsImageRendererFormat preferredFormat];
    f.scale = 1;
    f.opaque = YES;
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:ns format:f];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [img drawInRect:CGRectMake(0, 0, ns.width, ns.height)];
    }];
}

static NSString *LCBlendFilter(NSInteger i) {
    switch (i) {
        case 1: return @"softLightBlendMode";
        case 2: return @"overlayBlendMode";
        case 3: return @"multiplyBlendMode";
        case 4: return @"screenBlendMode";
        default: return nil;
    }
}

@interface LCRow : NSObject
@property (nonatomic, assign) NSInteger type;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *key;
@property (nonatomic, strong) NSArray *options;
@property (nonatomic, assign) double lo;
@property (nonatomic, assign) double hi;
@property (nonatomic, assign) double mult;
@property (nonatomic, copy) NSString *format;
@property (nonatomic, assign) BOOL destructive;
@property (nonatomic, assign) BOOL light;
@property (nonatomic, copy) void (^action)(void);
@property (nonatomic, copy) UIColor *(^getColor)(void);
@property (nonatomic, copy) void (^setColor)(UIColor *);
@property (nonatomic, copy) NSInteger (^indexGetter)(void);
@property (nonatomic, copy) void (^indexSetter)(NSInteger);
@property (nonatomic, copy) NSString *(^currentTitle)(void);
@end

@interface LCStudioVC : UITableViewController <PHPickerViewControllerDelegate, UIColorPickerViewControllerDelegate, UIAdaptivePresentationControllerDelegate>
@property (nonatomic, strong) NSArray<NSDictionary *> *sections;
@property (nonatomic, strong) LCRow *pickingRow;
@end

#pragma mark - Engine

@implementation LCEngine

+ (instancetype)shared {
    static LCEngine *e;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        LCRegisterDefaults();
        e = [[LCEngine alloc] init];
    });
    return e;
}

- (UIColor *)accent { return LCColor(LCS(LCK_Accent)) ?: [UIColor systemBlueColor]; }

- (NSString *)wallpaperPath {
    NSString *d = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    return [d stringByAppendingPathComponent:@"LCThemeWallpaper.jpg"];
}

- (void)start {
    if (self.started) return;
    self.started = YES;
    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    __weak typeof(self) ws = self;
    void (^kick)(NSNotification *) = ^(NSNotification *n) { [ws refresh]; };
    [nc addObserverForName:UIApplicationDidBecomeActiveNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:kick];
    [nc addObserverForName:UISceneDidActivateNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:kick];
    self.timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tick) userInfo:nil repeats:YES];
    [self refresh];
}

- (void)tick { [self applyNow:YES]; }

- (void)refresh { [self scheduleDeep:YES]; }
- (void)refreshLight { [self scheduleDeep:NO]; }

- (void)scheduleDeep:(BOOL)deep {
    if (deep) self.pendingDeep = YES;
    if (self.pending) return;
    self.pending = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        self.pending = NO;
        BOOL d = self.pendingDeep;
        self.pendingDeep = NO;
        [self applyNow:d];
    });
}

#pragma mark windows

- (NSArray<UIWindow *> *)appWindows {
    NSMutableArray *out = [NSMutableArray array];
    for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
        if (![s isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)s).windows) {
            if (w == self.overlayWindow || [w isKindOfClass:[LCOverlayWindow class]]) continue;
            if (w.hidden || w.windowLevel != UIWindowLevelNormal) continue;
            NSString *cn = NSStringFromClass([w class]);
            if ([cn containsString:@"Keyboard"] || [cn containsString:@"TextEffects"] || [cn containsString:@"Remote"]) continue;
            if (!w.rootViewController) continue;
            [out addObject:w];
        }
    }
    return out;
}

- (UIWindow *)findAppWindow {
    NSArray<UIWindow *> *ws = [self appWindows];
    for (UIWindow *w in ws) if (w.isKeyWindow) return w;
    return ws.firstObject;
}

- (void)ensureOverlayFor:(UIWindow *)win {
    UIWindowScene *scene = win.windowScene;
    if (!scene) return;
    if (self.overlayWindow && self.overlayWindow.windowScene == scene) return;
    LCOverlayWindow *ow = [[LCOverlayWindow alloc] initWithWindowScene:scene];
    ow.windowLevel = UIWindowLevelAlert + 100;
    ow.backgroundColor = [UIColor clearColor];
    LCOverlayRootVC *rvc = [[LCOverlayRootVC alloc] init];
    ow.rootViewController = rvc;
    ow.hidden = NO;
    self.overlayWindow = ow;
    self.overlayRoot = rvc;
    self.button = nil;
}

#pragma mark apply

- (void)applyNow:(BOOL)deep {
    @try {
        UIWindow *win = [self findAppWindow];
        if (!win) return;
        self.appWindow = win;
        BOOL en = LCB(LCK_Enabled);
        [self ensureOverlayFor:win];

        UIUserInterfaceStyle style = UIUserInterfaceStyleUnspecified;
        if (en) {
            NSInteger m = LCI(LCK_Appearance);
            if (m == 1) style = UIUserInterfaceStyleDark;
            else if (m == 2) style = UIUserInterfaceStyleLight;
        }
        NSArray<UIWindow *> *wins = [self appWindows];
        for (UIWindow *w in wins) if (w.overrideUserInterfaceStyle != style) w.overrideUserInterfaceStyle = style;
        self.overlayWindow.overrideUserInterfaceStyle = style;
        self.overlayWindow.tintColor = [self accent];

        [self updateBackdropIn:win enabled:en];
        [self updateAtmosphere:en];
        [self updateButton];

        if (deep) {
            LCCtx *c = [[LCCtx alloc] init];
            c.accent = en ? [self accent] : nil;
            c.textColor = (en && LCB(LCK_TextOn)) ? LCColor(LCS(LCK_TextHex)) : nil;
            c.fontKey = en ? (LCS(LCK_Font) ?: @"System") : @"System";
            c.fontScale = en ? LCF(LCK_FontScale) : 1.0;
            if (c.fontScale < 0.5) c.fontScale = 1.0;
            c.fontActive = (![c.fontKey isEqualToString:@"System"]) || fabs(c.fontScale - 1.0) > 0.01;
            c.cells = en ? LCI(LCK_Cells) : 0;
            c.bars = en && LCB(LCK_Bars);
            c.clearBG = en && LCI(LCK_Place) == 0 && self.backdrop != nil;
            for (UIWindow *w in wins) LCThemeWindow(w, c);
        }
    } @catch (NSException *ex) {
    }
}

- (void)loadWallpaperIfNeeded {
    if (self.triedDisk) return;
    self.triedDisk = YES;
    UIImage *img = [UIImage imageWithContentsOfFile:[self wallpaperPath]];
    if (img) self.wallpaper = img;
}

- (void)updateBackdropIn:(UIWindow *)win enabled:(BOOL)en {
    [self loadWallpaperIfNeeded];
    NSMutableArray<UIColor *> *colors = [NSMutableArray array];
    for (id h in ([LCD arrayForKey:LCK_Grad] ?: @[])) {
        UIColor *c = LCColor(LCString(h));
        if (c) [colors addObject:c];
    }
    BOOL has = en && (self.wallpaper != nil || colors.count > 0);
    if (!has) {
        if (self.backdrop) { [self.backdrop removeFromSuperview]; self.backdrop = nil; }
        return;
    }
    if (!self.backdrop) self.backdrop = [[LCBackdropView alloc] initWithFrame:win.bounds];
    LCBackdropView *bd = self.backdrop;
    [bd configureWithImage:self.wallpaper colors:colors animated:LCB(LCK_GradAnim) blur:LCI(LCK_Blur) dim:LCF(LCK_Dim) parallax:LCB(LCK_Parallax)];
    bd.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    if (LCI(LCK_Place) == 0) {
        bd.alpha = 1.0;
        bd.layer.compositingFilter = nil;
        if (bd.superview != win || win.subviews.firstObject != bd) {
            [bd removeFromSuperview];
            bd.frame = win.bounds;
            [win insertSubview:bd atIndex:0];
        }
    } else {
        bd.alpha = MAX(0.05, MIN(1.0, LCF(LCK_OvAlpha)));
        bd.layer.compositingFilter = LCBlendFilter(LCI(LCK_Blend));
        if (bd.superview != win || win.subviews.lastObject != bd) {
            [bd removeFromSuperview];
            bd.frame = win.bounds;
            [win addSubview:bd];
        }
    }
    if (!CGRectEqualToRect(bd.frame, win.bounds)) bd.frame = win.bounds;
}

- (void)updateAtmosphere:(BOOL)en {
    LCOverlayRootVC *r = self.overlayRoot;
    if (!r) return;
    [r loadViewIfNeeded];
    NSInteger st = en ? LCI(LCK_Part) : 0;
    [r.particles configureStyle:st amount:LCF(LCK_PartAmt) color:[self accent]];
    BOOL glow = en && LCB(LCK_Glow);
    r.glow.hidden = !glow;
    if (glow) {
        UIEdgeInsets in = self.appWindow.safeAreaInsets;
        CGFloat m = MAX(in.top, MAX(in.left, in.right));
        CGFloat corner = m >= 50 ? 55 : (m >= 40 ? 44 : 0);
        [r.glow applyColor:[self accent] corner:corner];
    }
}

- (void)updateButton {
    LCOverlayRootVC *r = self.overlayRoot;
    if (!r) return;
    [r loadViewIfNeeded];
    CGFloat sizes[3] = {40, 50, 60};
    NSInteger si = MAX(0, MIN(2, LCI(LCK_BtnSize)));
    CGFloat sz = sizes[si];
    if (!self.button) {
        LCFloatingButton *b = [[LCFloatingButton alloc] initWithFrame:CGRectMake(0, 0, sz, sz)];
        [b addTarget:self action:@selector(buttonTap) forControlEvents:UIControlEventTouchUpInside];
        [b addTarget:self action:@selector(buttonDown) forControlEvents:UIControlEventTouchDown];
        [b addTarget:self action:@selector(buttonUp) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        [b addGestureRecognizer:pan];
        UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLong:)];
        lp.minimumPressDuration = 0.65;
        [b addGestureRecognizer:lp];
        [r.view addSubview:b];
        self.button = b;
    }
    LCFloatingButton *b = self.button;
    if (fabs(b.bounds.size.width - sz) > 0.5) b.bounds = CGRectMake(0, 0, sz, sz);
    NSArray *names = @[@"paintpalette.fill", @"sparkles", @"moon.stars.fill", @"circle.fill", @"drop.fill", @"bolt.fill"];
    NSInteger ii = MAX(0, MIN((NSInteger)names.count - 1, LCI(LCK_BtnIcon)));
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:sz * 0.42 weight:UIImageSymbolWeightSemibold];
    UIImage *img = [UIImage systemImageNamed:names[ii] withConfiguration:cfg];
    [b setImage:img forState:UIControlStateNormal];
    b.tintColor = [UIColor whiteColor];
    UIColor *ac = [self accent];
    b.backgroundColor = [ac colorWithAlphaComponent:0.55];
    b.layer.shadowColor = ac.CGColor;
    if (!b.dragging) {
        CGFloat idle = MAX(0.25, MIN(1.0, LCF(LCK_BtnIdle)));
        b.alpha = LCB(LCK_Enabled) ? idle : MIN(idle, 0.5);
    }
    [r.view bringSubviewToFront:b];
    [self layoutButton];
}

- (void)layoutButton {
    UIView *host = self.overlayRoot.view;
    LCFloatingButton *b = self.button;
    if (!host || !b || b.dragging) return;
    CGFloat W = host.bounds.size.width, H = host.bounds.size.height;
    if (W < 1 || H < 1) return;
    UIEdgeInsets si = host.safeAreaInsets;
    CGFloat sz = b.bounds.size.width, pad = 10;
    BOOL right = LCI(LCK_BtnSide) != 0;
    CGFloat cx = right ? (W - si.right - sz / 2 - pad) : (si.left + sz / 2 + pad);
    CGFloat minY = si.top + sz / 2 + 6, maxY = H - si.bottom - sz / 2 - 6;
    CGFloat cy = LCF(LCK_BtnY) * H;
    cy = MAX(minY, MIN(maxY, cy));
    b.center = CGPointMake(cx, cy);
}

#pragma mark button actions

- (void)buttonTap { LCFeedbackTap(); [self openStudio]; }

- (void)buttonDown {
    [UIView animateWithDuration:0.12 animations:^{ self.button.transform = CGAffineTransformMakeScale(0.88, 0.88); }];
}

- (void)buttonUp {
    if (self.button.dragging) return;
    [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.5 initialSpringVelocity:0.8 options:0
                     animations:^{ self.button.transform = CGAffineTransformIdentity; } completion:nil];
}

- (void)handlePan:(UIPanGestureRecognizer *)g {
    LCFloatingButton *b = self.button;
    UIView *host = self.overlayRoot.view;
    if (!b || !host) return;
    if (g.state == UIGestureRecognizerStateBegan) {
        b.dragging = YES;
        b.alpha = 1.0;
        [UIView animateWithDuration:0.15 animations:^{ b.transform = CGAffineTransformMakeScale(1.12, 1.12); }];
    } else if (g.state == UIGestureRecognizerStateChanged) {
        CGPoint t = [g translationInView:host];
        b.center = CGPointMake(b.center.x + t.x, b.center.y + t.y);
        [g setTranslation:CGPointZero inView:host];
    } else if (g.state == UIGestureRecognizerStateEnded || g.state == UIGestureRecognizerStateCancelled || g.state == UIGestureRecognizerStateFailed) {
        b.dragging = NO;
        CGFloat W = MAX(1, host.bounds.size.width), H = MAX(1, host.bounds.size.height);
        LCSet(LCK_BtnSide, @(b.center.x > W / 2 ? 1 : 0));
        LCSet(LCK_BtnY, @(b.center.y / H));
        [UIView animateWithDuration:0.45 delay:0 usingSpringWithDamping:0.75 initialSpringVelocity:0.6
                            options:UIViewAnimationOptionBeginFromCurrentState
                         animations:^{ b.transform = CGAffineTransformIdentity; [self layoutButton]; } completion:nil];
        LCFeedbackTap();
        [self updateButton];
    }
}

- (void)handleLong:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    BOOL now = !LCB(LCK_Enabled);
    LCSet(LCK_Enabled, @(now));
    LCFeedbackSuccess();
    [self toast:now ? @"Theme on" : @"Theme off"];
    [self refresh];
}

- (void)toast:(NSString *)t {
    UIView *host = self.overlayRoot.view;
    if (!host || t.length == 0) return;
    UILabel *l = [[UILabel alloc] init];
    l.text = t;
    l.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    l.textColor = [UIColor whiteColor];
    l.backgroundColor = [UIColor colorWithWhite:0 alpha:0.75];
    l.textAlignment = NSTextAlignmentCenter;
    l.layer.cornerRadius = 15;
    l.clipsToBounds = YES;
    CGSize s = [l sizeThatFits:CGSizeMake(320, 30)];
    l.frame = CGRectMake(0, 0, MIN(s.width + 32, 340), 30);
    l.center = CGPointMake(host.bounds.size.width / 2, host.safeAreaInsets.top + 44);
    l.alpha = 0;
    [host addSubview:l];
    [UIView animateWithDuration:0.2 animations:^{ l.alpha = 1; } completion:^(BOOL f) {
        [UIView animateWithDuration:0.3 delay:1.4 options:0 animations:^{ l.alpha = 0; } completion:^(BOOL f2) { [l removeFromSuperview]; }];
    }];
}

#pragma mark studio


- (void)openStudio {
    LCOverlayRootVC *r = self.overlayRoot;
    if (!r || r.presentedViewController) return;
    LCStudioVC *vc = [[LCStudioVC alloc] initWithStyle:UITableViewStyleInsetGrouped];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    UISheetPresentationController *sheet = nav.sheetPresentationController;
    if (sheet) {
        sheet.detents = @[[UISheetPresentationControllerDetent mediumDetent], [UISheetPresentationControllerDetent largeDetent]];
        sheet.prefersGrabberVisible = YES;
        sheet.largestUndimmedDetentIdentifier = UISheetPresentationControllerDetentIdentifierMedium;
        sheet.prefersScrollingExpandsWhenScrolledToEdge = NO;
    }
    nav.presentationController.delegate = vc;
    [self.overlayWindow makeKeyWindow];
    [r presentViewController:nav animated:YES completion:nil];
}

- (void)studioClosed {
    UIWindow *w = self.appWindow ?: [self findAppWindow];
    [w makeKeyWindow];
}

- (void)setWallpaperImage:(UIImage *)img completion:(void (^)(NSString *))done {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        UIImage *small = LCDownscale(img, 2400);
        NSData *data = UIImageJPEGRepresentation(small, 0.88);
        NSError *err = nil;
        BOOL ok = (data != nil) && [data writeToFile:[self wallpaperPath] options:NSDataWritingAtomic error:&err];
        dispatch_async(dispatch_get_main_queue(), ^{
            self.wallpaper = small;
            self.triedDisk = YES;
            LCSet(LCK_Grad, @[]);
            [self refresh];
            if (done) done(ok ? nil : [NSString stringWithFormat:@"The wallpaper is applied for now, but it couldn't be saved to disk%@", err ? [@": " stringByAppendingString:err.localizedDescription] : @"."]);
        });
    });
}

- (void)clearWallpaperQuiet {
    self.wallpaper = nil;
    self.triedDisk = YES;
    [[NSFileManager defaultManager] removeItemAtPath:[self wallpaperPath] error:nil];
}

- (void)clearWallpaper {
    [self clearWallpaperQuiet];
    LCSet(LCK_Grad, @[]);
    [self refresh];
}

- (void)resetAll {
    for (NSString *k in [[LCD dictionaryRepresentation] allKeys]) {
        if ([k hasPrefix:@"LCT2_"] && ![k isEqualToString:LCK_Themes]) [LCD removeObjectForKey:k];
    }
    [self clearWallpaperQuiet];
    [self refresh];
}

- (NSDictionary *)currentThemeDict {
    return @{@"accent": (LCS(LCK_Accent) ?: @"#0A84FF"),
             @"grad": ([LCD arrayForKey:LCK_Grad] ?: @[]),
             @"anim": @(LCB(LCK_GradAnim)),
             @"appearance": @(LCI(LCK_Appearance)),
             @"font": (LCS(LCK_Font) ?: @"System"),
             @"text": (LCB(LCK_TextOn) ? (LCS(LCK_TextHex) ?: @"") : @""),
             @"blend": @(LCI(LCK_Blend)),
             @"ovAlpha": @(LCF(LCK_OvAlpha)),
             @"particles": @(LCI(LCK_Part)),
             @"glow": @(LCB(LCK_Glow)),
             @"place": @(LCI(LCK_Place)),
             @"blur": @(LCI(LCK_Blur)),
             @"dim": @(LCF(LCK_Dim))};
}

- (void)applyThemeDict:(NSDictionary *)t {
    if (![t isKindOfClass:[NSDictionary class]]) return;
    NSString *accent = LCString(t[@"accent"]);
    if (accent && LCColor(accent)) LCSet(LCK_Accent, accent);
    if ([t[@"grad"] isKindOfClass:[NSArray class]]) {
        NSMutableArray *g = [NSMutableArray array];
        for (id h in (NSArray *)t[@"grad"]) if (LCString(h) && LCColor(h)) [g addObject:h];
        LCSet(LCK_Grad, g);
    }
    if (LCNumber(t[@"anim"])) LCSet(LCK_GradAnim, t[@"anim"]);
    if (LCNumber(t[@"appearance"])) LCSet(LCK_Appearance, t[@"appearance"]);
    NSString *font = LCString(t[@"font"]);
    if (font) LCSet(LCK_Font, font);
    NSString *text = LCString(t[@"text"]);
    if (text) {
        if (text.length > 0 && LCColor(text)) { LCSet(LCK_TextHex, text); LCSet(LCK_TextOn, @YES); }
        else LCSet(LCK_TextOn, @NO);
    }
    if (LCNumber(t[@"blend"])) LCSet(LCK_Blend, t[@"blend"]);
    if (LCNumber(t[@"ovAlpha"])) LCSet(LCK_OvAlpha, t[@"ovAlpha"]);
    if (LCNumber(t[@"particles"])) LCSet(LCK_Part, t[@"particles"]);
    if (LCNumber(t[@"glow"])) LCSet(LCK_Glow, t[@"glow"]);
    if (LCNumber(t[@"place"])) LCSet(LCK_Place, t[@"place"]);
    if (LCNumber(t[@"blur"])) LCSet(LCK_Blur, t[@"blur"]);
    if (LCNumber(t[@"dim"])) LCSet(LCK_Dim, t[@"dim"]);
    [self clearWallpaperQuiet];
    LCSet(LCK_Enabled, @YES);
    [self refresh];
}

@end

#pragma mark - Studio UI

enum { LCRowSwitch = 0, LCRowSegment, LCRowSlider, LCRowButton, LCRowColor, LCRowMenu, LCRowSwatches, LCRowThemes };

@implementation LCRow
@end

static LCRow *RSwitch(NSString *t, NSString *k) {
    LCRow *r = [LCRow new]; r.type = LCRowSwitch; r.title = t; r.key = k; return r;
}
static LCRow *RSeg(NSString *t, NSString *k, NSArray *opts) {
    LCRow *r = [LCRow new]; r.type = LCRowSegment; r.title = t; r.options = opts;
    r.indexGetter = ^NSInteger{ return LCI(k); };
    r.indexSetter = ^(NSInteger i) { LCSet(k, @(i)); };
    return r;
}
static LCRow *RMenu(NSString *t, NSString *k, NSArray *opts) {
    LCRow *r = [LCRow new]; r.type = LCRowMenu; r.title = t; r.options = opts;
    r.indexGetter = ^NSInteger{ return LCI(k); };
    r.indexSetter = ^(NSInteger i) { LCSet(k, @(i)); };
    return r;
}
static LCRow *RSlider(NSString *t, NSString *k, double lo, double hi, NSString *fmt, double mult, BOOL light) {
    LCRow *r = [LCRow new]; r.type = LCRowSlider; r.title = t; r.key = k; r.lo = lo; r.hi = hi;
    r.format = fmt; r.mult = mult; r.light = light; return r;
}
static LCRow *RButton(NSString *t, BOOL destructive, void (^a)(void)) {
    LCRow *r = [LCRow new]; r.type = LCRowButton; r.title = t; r.destructive = destructive; r.action = a; return r;
}
static LCRow *RColor(NSString *t, UIColor *(^g)(void), void (^s)(UIColor *)) {
    LCRow *r = [LCRow new]; r.type = LCRowColor; r.title = t; r.getColor = g; r.setColor = s; return r;
}
static LCRow *RPlain(NSInteger type) { LCRow *r = [LCRow new]; r.type = type; return r; }

static UIImage *LCSym(NSString *name) {
    return [UIImage systemImageNamed:name] ?: [[UIImage alloc] init];
}

static NSString *LCSliderText(LCRow *r, float v) {
    double m = (r.mult != 0) ? r.mult : 1.0;
    return [NSString stringWithFormat:(r.format ?: @"%.2f"), (double)v * m];
}

static UIColor *LCGradColor(NSInteger idx) {
    NSArray *a = [LCD arrayForKey:LCK_Grad];
    if (idx < (NSInteger)a.count) { UIColor *c = LCColor(LCString(a[idx])); if (c) return c; }
    return [UIColor colorWithWhite:0.4 alpha:1];
}

static void LCSetGradColor(NSInteger idx, UIColor *c) {
    NSMutableArray *a = [([LCD arrayForKey:LCK_Grad] ?: @[]) mutableCopy];
    while ((NSInteger)a.count <= idx) [a addObject:(a.lastObject ?: @"#1C1C1E")];
    a[idx] = LCHex(c);
    LCSet(LCK_Grad, a);
    [[LCEngine shared] clearWallpaperQuiet];
}

static NSInteger LCCurrentGradientPresetIndex(void) {
    NSArray *a = [LCD arrayForKey:LCK_Grad];
    if (a.count == 0) return 0;
    NSArray *mine = [a valueForKey:@"uppercaseString"];
    NSArray *presets = LCGradientPresets();
    for (NSUInteger i = 0; i < presets.count; i++) {
        NSArray *theirs = [presets[i][@"c"] valueForKey:@"uppercaseString"];
        if ([mine isEqualToArray:theirs]) return (NSInteger)i + 1;
    }
    return -1;
}

@implementation LCStudioVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Theme Studio";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(close)];
    [self buildSections];
}

- (void)close {
    LCFeedbackTap();
    [self dismissViewControllerAnimated:YES completion:^{ [[LCEngine shared] studioClosed]; }];
}

- (void)presentationControllerDidDismiss:(UIPresentationController *)presentationController {
    [[LCEngine shared] studioClosed];
}

- (void)alert:(NSString *)msg {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:nil message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)buildSections {
    __weak typeof(self) ws = self;
    LCEngine *E = [LCEngine shared];

    LCRow *fontMenu = [LCRow new];
    fontMenu.type = LCRowMenu; fontMenu.title = @"Font";
    NSMutableArray *fontNames = [NSMutableArray array];
    for (NSDictionary *d in LCFontTable()) [fontNames addObject:d[@"t"]];
    fontMenu.options = fontNames;
    fontMenu.indexGetter = ^NSInteger{
        NSInteger i = 0;
        for (NSDictionary *d in LCFontTable()) { if ([d[@"k"] isEqualToString:(LCS(LCK_Font) ?: @"System")]) return i; i++; }
        return 0;
    };
    fontMenu.indexSetter = ^(NSInteger i) {
        NSArray *t = LCFontTable();
        if (i >= 0 && i < (NSInteger)t.count) LCSet(LCK_Font, t[i][@"k"]);
    };

    LCRow *gradMenu = [LCRow new];
    gradMenu.type = LCRowMenu; gradMenu.title = @"Gradient preset";
    NSMutableArray *gNames = [NSMutableArray arrayWithObject:@"None"];
    for (NSDictionary *d in LCGradientPresets()) [gNames addObject:d[@"n"]];
    NSArray *gNamesCopy = [gNames copy];
    gradMenu.options = gNamesCopy;
    gradMenu.indexGetter = ^NSInteger{ return LCCurrentGradientPresetIndex(); };
    gradMenu.indexSetter = ^(NSInteger i) {
        if (i <= 0) { LCSet(LCK_Grad, @[]); }
        else { [E clearWallpaperQuiet]; LCSet(LCK_Grad, LCGradientPresets()[i - 1][@"c"]); }
    };
    gradMenu.currentTitle = ^NSString *{
        NSInteger i = LCCurrentGradientPresetIndex();
        return (i >= 0 && i < (NSInteger)gNamesCopy.count) ? gNamesCopy[i] : @"Custom";
    };

    NSArray *themeSec = @[
        RPlain(LCRowThemes),
        RButton(@"Save current look as theme…", NO, ^{ [ws promptSaveTheme]; }),
        RButton(@"Copy theme code", NO, ^{ [ws copyThemeCode]; }),
        RButton(@"Paste theme code", NO, ^{ [ws pasteThemeCode]; })
    ];
    NSArray *generalSec = @[
        RSwitch(@"Theme enabled", LCK_Enabled),
        RSeg(@"Interface style", LCK_Appearance, @[@"System", @"Dark", @"Light"])
    ];
    NSArray *colourSec = @[
        RPlain(LCRowSwatches),
        RColor(@"Custom accent colour", ^UIColor *{ return LCColor(LCS(LCK_Accent)) ?: [UIColor systemBlueColor]; },
               ^(UIColor *c) { LCSet(LCK_Accent, LCHex(c)); }),
        RSwitch(@"Custom text colour", LCK_TextOn),
        RColor(@"Text colour", ^UIColor *{ return LCColor(LCS(LCK_TextHex)) ?: [UIColor whiteColor]; },
               ^(UIColor *c) { LCSet(LCK_TextHex, LCHex(c)); LCSet(LCK_TextOn, @YES); })
    ];
    NSArray *typeSec = @[
        fontMenu,
        RSlider(@"Text size", LCK_FontScale, 0.8, 1.5, @"%.2f×", 1.0, NO)
    ];
    NSArray *bgSec = @[
        RButton(@"Choose wallpaper from Photos", NO, ^{ [ws pickPhoto]; }),
        RButton(@"Use image from clipboard", NO, ^{ [ws pasteImage]; }),
        gradMenu,
        RColor(@"Gradient colour 1", ^UIColor *{ return LCGradColor(0); }, ^(UIColor *c) { LCSetGradColor(0, c); }),
        RColor(@"Gradient colour 2", ^UIColor *{ return LCGradColor(1); }, ^(UIColor *c) { LCSetGradColor(1, c); }),
        RColor(@"Gradient colour 3", ^UIColor *{ return LCGradColor(2); }, ^(UIColor *c) { LCSetGradColor(2, c); }),
        RSwitch(@"Animated gradient", LCK_GradAnim),
        RSeg(@"Placement", LCK_Place, @[@"Behind app", @"Over app"]),
        RMenu(@"Blend (over app)", LCK_Blend, @[@"Normal", @"Soft light", @"Overlay", @"Multiply", @"Screen"]),
        RSlider(@"Opacity (over app)", LCK_OvAlpha, 0.05, 1.0, @"%.0f%%", 100, YES),
        RSeg(@"Blur", LCK_Blur, @[@"None", @"Soft", @"Frost", @"Heavy"]),
        RSlider(@"Darken", LCK_Dim, 0.0, 0.85, @"%.0f%%", 100, YES),
        RSwitch(@"Parallax tilt", LCK_Parallax),
        RButton(@"Clear wallpaper & gradient", YES, ^{ [E clearWallpaper]; [ws.tableView reloadData]; })
    ];
    NSArray *surfSec = @[
        RSwitch(@"Transparent bars", LCK_Bars),
        RSeg(@"List cells", LCK_Cells, @[@"Off", @"Glass", @"Clear"])
    ];
    NSArray *atmoSec = @[
        RSeg(@"Particles", LCK_Part, @[@"Off", @"Snow", @"Stars", @"Embers", @"Bubbles"]),
        RSlider(@"Particle amount", LCK_PartAmt, 0.1, 1.0, @"%.0f%%", 100, YES),
        RSwitch(@"Edge glow", LCK_Glow)
    ];
    NSArray *btnSec = @[
        RSeg(@"Icon", LCK_BtnIcon, @[LCSym(@"paintpalette.fill"), LCSym(@"sparkles"), LCSym(@"moon.stars.fill"), LCSym(@"circle.fill"), LCSym(@"drop.fill"), LCSym(@"bolt.fill")]),
        RSeg(@"Size", LCK_BtnSize, @[@"Small", @"Medium", @"Large"]),
        RSlider(@"Idle opacity", LCK_BtnIdle, 0.25, 1.0, @"%.0f%%", 100, YES),
        RButton(@"Reset button position", NO, ^{ LCSet(LCK_BtnSide, @1); LCSet(LCK_BtnY, @0.22); [E refreshLight]; })
    ];
    NSArray *fbSec = @[
        RMenu(@"Haptics", LCK_Haptic, @[@"Off", @"Soft", @"Light", @"Medium", @"Heavy", @"Rigid", @"Buzz"]),
        RMenu(@"Click sound", LCK_Sound, @[@"Off", @"Tock", @"Tink", @"Key click", @"Shutter", @"Swoosh"]),
        RButton(@"Test feedback", NO, ^{ LCFeedbackSuccess(); })
    ];
    NSArray *resetSec = @[
        RButton(@"Reset all settings", YES, ^{ [ws confirmReset]; })
    ];

    self.sections = @[
        @{@"title": @"THEMES", @"footer": @"Tap a theme to apply it. Long-press a saved theme to delete it.", @"rows": themeSec},
        @{@"title": @"GENERAL", @"footer": @"Long-press the floating button to switch the whole theme on or off.", @"rows": generalSec},
        @{@"title": @"COLOUR", @"footer": @"Text colour only affects neutral text (black, white, grey) so red, green and link colours keep their meaning.", @"rows": colourSec},
        @{@"title": @"TYPOGRAPHY", @"footer": @"Works on UIKit text. SwiftUI text can't be restyled from outside the app.", @"rows": typeSec},
        @{@"title": @"BACKGROUND", @"footer": @"Behind app replaces the app's own background and works best in UIKit apps. Over app lays the image on top and works everywhere.", @"rows": bgSec},
        @{@"title": @"SURFACES", @"footer": @"", @"rows": surfSec},
        @{@"title": @"ATMOSPHERE", @"footer": @"", @"rows": atmoSec},
        @{@"title": @"FLOATING BUTTON", @"footer": @"Drag it anywhere; it snaps to the nearest edge.", @"rows": btnSec},
        @{@"title": @"FEEDBACK", @"footer": @"Click sounds follow your ringer switch. Haptics work either way.", @"rows": fbSec},
        @{@"title": @"RESET", @"footer": @"", @"rows": resetSec}
    ];
}

#pragma mark table data

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return (NSInteger)self.sections.count; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return (NSInteger)[self.sections[s][@"rows"] count]; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return self.sections[s][@"title"]; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    NSString *f = self.sections[s][@"footer"];
    return f.length ? f : nil;
}

- (CGFloat)tableView:(UITableView *)tv heightForRowAtIndexPath:(NSIndexPath *)ip {
    LCRow *row = self.sections[ip.section][@"rows"][ip.row];
    if (row.type == LCRowSwatches) return 64;
    if (row.type == LCRowThemes) return 112;
    return UITableViewAutomaticDimension;
}

- (void)stackInCell:(UITableViewCell *)cell views:(NSArray<UIView *> *)views {
    UIStackView *st = [[UIStackView alloc] initWithArrangedSubviews:views];
    st.axis = UILayoutConstraintAxisVertical;
    st.spacing = 10;
    st.translatesAutoresizingMaskIntoConstraints = NO;
    [cell.contentView addSubview:st];
    UILayoutGuide *g = cell.contentView.layoutMarginsGuide;
    [NSLayoutConstraint activateConstraints:@[
        [st.topAnchor constraintEqualToAnchor:g.topAnchor constant:6],
        [st.bottomAnchor constraintEqualToAnchor:g.bottomAnchor constant:-6],
        [st.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
        [st.trailingAnchor constraintEqualToAnchor:g.trailingAnchor]
    ]];
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    LCRow *row = self.sections[ip.section][@"rows"][ip.row];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    __weak typeof(self) ws = self;

    switch (row.type) {
        case LCRowSwitch: {
            cell.textLabel.text = row.title;
            UISwitch *sw = [[UISwitch alloc] init];
            sw.on = [LCD boolForKey:row.key];
            objc_setAssociatedObject(sw, &kRowKey, row, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
            break;
        }
        case LCRowSegment: {
            UILabel *t = [[UILabel alloc] init];
            t.text = row.title;
            t.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
            UISegmentedControl *sc = [[UISegmentedControl alloc] initWithItems:row.options];
            NSInteger cur = row.indexGetter ? row.indexGetter() : 0;
            sc.selectedSegmentIndex = (cur >= 0 && cur < (NSInteger)row.options.count) ? cur : UISegmentedControlNoSegment;
            objc_setAssociatedObject(sc, &kRowKey, row, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [sc addTarget:self action:@selector(onSegment:) forControlEvents:UIControlEventValueChanged];
            [self stackInCell:cell views:@[t, sc]];
            break;
        }
        case LCRowSlider: {
            UILabel *t = [[UILabel alloc] init];
            t.text = row.title;
            t.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
            UILabel *val = [[UILabel alloc] init];
            val.textColor = [UIColor secondaryLabelColor];
            val.textAlignment = NSTextAlignmentRight;
            [val setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
            UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[t, val]];
            top.axis = UILayoutConstraintAxisHorizontal;
            UISlider *sl = [[UISlider alloc] init];
            sl.minimumValue = (float)row.lo;
            sl.maximumValue = (float)row.hi;
            sl.value = [LCD floatForKey:row.key];
            val.text = LCSliderText(row, sl.value);
            objc_setAssociatedObject(sl, &kRowKey, row, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(sl, &kValKey, val, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [sl addTarget:self action:@selector(onSlider:) forControlEvents:UIControlEventValueChanged];
            [sl addTarget:self action:@selector(onSliderEnd:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside];
            [self stackInCell:cell views:@[top, sl]];
            break;
        }
        case LCRowButton: {
            cell.textLabel.text = row.title;
            cell.textLabel.textColor = row.destructive ? [UIColor systemRedColor] : self.view.tintColor;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            break;
        }
        case LCRowColor: {
            cell.textLabel.text = row.title;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 30, 30)];
            dot.layer.cornerRadius = 15;
            dot.layer.borderWidth = 1.5;
            dot.layer.borderColor = [UIColor separatorColor].CGColor;
            dot.backgroundColor = row.getColor ? row.getColor() : [UIColor grayColor];
            cell.accessoryView = dot;
            break;
        }
        case LCRowMenu: {
            cell.textLabel.text = row.title;
            NSInteger cur = row.indexGetter ? row.indexGetter() : 0;
            NSString *curTitle = row.currentTitle ? row.currentTitle() : ((cur >= 0 && cur < (NSInteger)row.options.count) ? row.options[cur] : @"—");
            UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
            [b setTitle:curTitle forState:UIControlStateNormal];
            NSMutableArray *acts = [NSMutableArray array];
            for (NSInteger i = 0; i < (NSInteger)row.options.count; i++) {
                NSInteger idx = i;
                UIAction *a = [UIAction actionWithTitle:row.options[i] image:nil identifier:nil handler:^(__kindof UIAction *action) {
                    if (row.indexSetter) row.indexSetter(idx);
                    LCFeedbackTap();
                    [[LCEngine shared] refresh];
                    [ws.tableView reloadRowsAtIndexPaths:@[ip] withRowAnimation:UITableViewRowAnimationNone];
                }];
                if (i == cur) a.state = UIMenuElementStateOn;
                [acts addObject:a];
            }
            b.menu = [UIMenu menuWithTitle:@"" children:acts];
            b.showsMenuAsPrimaryAction = YES;
            [b sizeToFit];
            cell.accessoryView = b;
            break;
        }
        case LCRowSwatches: {
            UIScrollView *sv = [[UIScrollView alloc] init];
            sv.showsHorizontalScrollIndicator = NO;
            sv.translatesAutoresizingMaskIntoConstraints = NO;
            [cell.contentView addSubview:sv];
            [NSLayoutConstraint activateConstraints:@[
                [sv.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor],
                [sv.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor],
                [sv.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor],
                [sv.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor]
            ]];
            NSArray *pal = LCAccentPalette();
            CGFloat x = 16;
            NSString *curHex = [(LCS(LCK_Accent) ?: @"") uppercaseString];
            for (NSInteger i = 0; i < (NSInteger)pal.count; i++) {
                UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
                b.frame = CGRectMake(x, 12, 40, 40);
                b.layer.cornerRadius = 20;
                b.backgroundColor = LCColor(pal[i][@"h"]);
                b.tag = i;
                b.accessibilityLabel = pal[i][@"n"];
                [self styleSwatch:b selected:[curHex isEqualToString:[pal[i][@"h"] uppercaseString]]];
                [b addTarget:self action:@selector(onSwatch:) forControlEvents:UIControlEventTouchUpInside];
                [sv addSubview:b];
                x += 50;
            }
            sv.contentSize = CGSizeMake(x + 10, 64);
            break;
        }
        case LCRowThemes: {
            UIScrollView *sv = [[UIScrollView alloc] init];
            sv.showsHorizontalScrollIndicator = NO;
            sv.translatesAutoresizingMaskIntoConstraints = NO;
            [cell.contentView addSubview:sv];
            [NSLayoutConstraint activateConstraints:@[
                [sv.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor],
                [sv.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor],
                [sv.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor],
                [sv.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor]
            ]];
            NSMutableArray *all = [NSMutableArray arrayWithArray:LCPresetThemes()];
            NSArray *saved = [LCD arrayForKey:LCK_Themes] ?: @[];
            NSInteger presetCount = (NSInteger)all.count;
            [all addObjectsFromArray:saved];
            CGFloat x = 16;
            for (NSInteger i = 0; i < (NSInteger)all.count; i++) {
                NSDictionary *th = all[i];
                if (![th isKindOfClass:[NSDictionary class]]) continue;
                UIButton *card = [UIButton buttonWithType:UIButtonTypeCustom];
                card.frame = CGRectMake(x, 12, 118, 88);
                card.layer.cornerRadius = 14;
                card.clipsToBounds = YES;
                LCGradientView *g = [[LCGradientView alloc] initWithFrame:card.bounds];
                g.userInteractionEnabled = NO;
                NSMutableArray *cg = [NSMutableArray array];
                for (id h in ([th[@"grad"] isKindOfClass:[NSArray class]] ? th[@"grad"] : @[])) {
                    UIColor *c = LCColor(LCString(h));
                    if (c) [cg addObject:(id)c.CGColor];
                }
                UIColor *acc = LCColor(LCString(th[@"accent"])) ?: [UIColor systemBlueColor];
                if (cg.count == 0) { [cg addObject:(id)acc.CGColor]; [cg addObject:(id)[acc colorWithAlphaComponent:0.5].CGColor]; }
                if (cg.count == 1) [cg addObject:cg.firstObject];
                CAGradientLayer *gl = (CAGradientLayer *)g.layer;
                gl.colors = cg;
                gl.startPoint = CGPointMake(0, 0);
                gl.endPoint = CGPointMake(1, 1);
                [card addSubview:g];
                UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(10, 10, 16, 16)];
                dot.userInteractionEnabled = NO;
                dot.layer.cornerRadius = 8;
                dot.backgroundColor = acc;
                dot.layer.borderWidth = 1.5;
                dot.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.8].CGColor;
                [card addSubview:dot];
                UILabel *nl = [[UILabel alloc] initWithFrame:CGRectMake(10, 58, 98, 22)];
                nl.userInteractionEnabled = NO;
                nl.text = LCString(th[@"name"]) ?: @"Theme";
                nl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
                nl.textColor = [UIColor whiteColor];
                nl.layer.shadowColor = [UIColor blackColor].CGColor;
                nl.layer.shadowOpacity = 0.6;
                nl.layer.shadowRadius = 2;
                nl.layer.shadowOffset = CGSizeZero;
                [card addSubview:nl];
                objc_setAssociatedObject(card, &kThemeKey, th, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                [card addTarget:self action:@selector(onTheme:) forControlEvents:UIControlEventTouchUpInside];
                if (i >= presetCount) {
                    NSInteger savedIdx = i - presetCount;
                    UIAction *del = [UIAction actionWithTitle:@"Delete theme" image:[UIImage systemImageNamed:@"trash"] identifier:nil handler:^(__kindof UIAction *action) {
                        NSMutableArray *arr = [([LCD arrayForKey:LCK_Themes] ?: @[]) mutableCopy];
                        if (savedIdx < (NSInteger)arr.count) { [arr removeObjectAtIndex:savedIdx]; LCSet(LCK_Themes, arr); }
                        [ws.tableView reloadData];
                    }];
                    del.attributes = UIMenuElementAttributesDestructive;
                    card.menu = [UIMenu menuWithTitle:@"" children:@[del]];
                }
                [sv addSubview:card];
                x += 128;
            }
            sv.contentSize = CGSizeMake(x + 8, 112);
            break;
        }
        default: break;
    }
    return cell;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    LCRow *row = self.sections[ip.section][@"rows"][ip.row];
    if (row.type == LCRowButton) {
        LCFeedbackTap();
        if (row.action) row.action();
    } else if (row.type == LCRowColor) {
        self.pickingRow = row;
        UIColorPickerViewController *p = [[UIColorPickerViewController alloc] init];
        p.supportsAlpha = NO;
        p.selectedColor = row.getColor ? row.getColor() : [UIColor grayColor];
        p.delegate = self;
        [self presentViewController:p animated:YES completion:nil];
    }
}

#pragma mark control actions

- (void)onSwitch:(UISwitch *)s {
    LCRow *r = objc_getAssociatedObject(s, &kRowKey);
    LCSet(r.key, @(s.isOn));
    LCFeedbackTap();
    [[LCEngine shared] refresh];
}

- (void)onSegment:(UISegmentedControl *)s {
    LCRow *r = objc_getAssociatedObject(s, &kRowKey);
    if (r.indexSetter) r.indexSetter(s.selectedSegmentIndex);
    LCFeedbackTap();
    [[LCEngine shared] refresh];
}

- (void)onSlider:(UISlider *)s {
    LCRow *r = objc_getAssociatedObject(s, &kRowKey);
    UILabel *vl = objc_getAssociatedObject(s, &kValKey);
    LCSet(r.key, @(s.value));
    vl.text = LCSliderText(r, s.value);
    if (r.light) [[LCEngine shared] refreshLight]; else [[LCEngine shared] refresh];
}

- (void)onSliderEnd:(UISlider *)s {
    LCFeedbackTap();
    [[LCEngine shared] refresh];
}

- (void)styleSwatch:(UIButton *)b selected:(BOOL)sel {
    b.layer.borderWidth = sel ? 3.5 : 1.0;
    b.layer.borderColor = sel ? [UIColor labelColor].CGColor : [UIColor separatorColor].CGColor;
}

- (void)onSwatch:(UIButton *)b {
    NSArray *pal = LCAccentPalette();
    NSString *hex = pal[b.tag][@"h"];
    LCSet(LCK_Accent, hex);
    LCFeedbackTap();
    for (UIView *v in b.superview.subviews) {
        if ([v isKindOfClass:[UIButton class]]) [self styleSwatch:(UIButton *)v selected:(v == b)];
    }
    [[LCEngine shared] refresh];
}

- (void)onTheme:(UIButton *)card {
    NSDictionary *th = objc_getAssociatedObject(card, &kThemeKey);
    [[LCEngine shared] applyThemeDict:th];
    LCFeedbackSuccess();
    [[LCEngine shared] toast:[NSString stringWithFormat:@"Applied %@", LCString(th[@"name"]) ?: @"theme"]];
    [self.tableView reloadData];
}

#pragma mark themes

- (void)promptSaveTheme {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Save theme" message:@"Give this look a name." preferredStyle:UIAlertControllerStyleAlert];
    [a addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.placeholder = @"My theme";
        tf.autocapitalizationType = UITextAutocapitalizationTypeWords;
    }];
    __weak UIAlertController *wa = a;
    __weak typeof(self) ws = self;
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
        NSString *n = [wa.textFields.firstObject.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (n.length == 0) n = @"My theme";
        NSMutableDictionary *d = [[[LCEngine shared] currentThemeDict] mutableCopy];
        d[@"name"] = n;
        NSMutableArray *arr = [([LCD arrayForKey:LCK_Themes] ?: @[]) mutableCopy];
        [arr addObject:d];
        while (arr.count > 20) [arr removeObjectAtIndex:0];
        LCSet(LCK_Themes, arr);
        LCFeedbackSuccess();
        [ws.tableView reloadData];
    }]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)copyThemeCode {
    NSData *data = [NSJSONSerialization dataWithJSONObject:[[LCEngine shared] currentThemeDict] options:0 error:nil];
    NSString *s = data ? [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] : nil;
    if (!s) { [self alert:@"Couldn't build a theme code."]; return; }
    [UIPasteboard generalPasteboard].string = s;
    LCFeedbackSuccess();
    [[LCEngine shared] toast:@"Theme code copied"];
}

- (void)pasteThemeCode {
    NSString *s = [UIPasteboard generalPasteboard].string;
    NSData *data = [s dataUsingEncoding:NSUTF8StringEncoding];
    id obj = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    if (![obj isKindOfClass:[NSDictionary class]]) {
        [self alert:@"The clipboard doesn't contain a theme code. Copy one first, then try again."];
        return;
    }
    [[LCEngine shared] applyThemeDict:obj];
    LCFeedbackSuccess();
    [[LCEngine shared] toast:@"Theme applied"];
    [self.tableView reloadData];
}

- (void)confirmReset {
    __weak typeof(self) ws = self;
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Reset all theme settings?" message:@"Your saved themes are kept." preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Reset" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) {
        [[LCEngine shared] resetAll];
        LCFeedbackSuccess();
        [ws.tableView reloadData];
    }]];
    [self presentViewController:a animated:YES completion:nil];
}

#pragma mark wallpaper

- (void)pickPhoto {
    PHPickerConfiguration *cfg = [[PHPickerConfiguration alloc] init];
    cfg.filter = [PHPickerFilter imagesFilter];
    cfg.selectionLimit = 1;
    PHPickerViewController *p = [[PHPickerViewController alloc] initWithConfiguration:cfg];
    p.delegate = self;
    [self presentViewController:p animated:YES completion:nil];
}

- (void)picker:(PHPickerViewController *)picker didFinishPicking:(NSArray<PHPickerResult *> *)results {
    [picker dismissViewControllerAnimated:YES completion:nil];
    PHPickerResult *r = results.firstObject;
    if (!r) return;
    NSItemProvider *prov = r.itemProvider;
    __weak typeof(self) ws = self;
    if (![prov canLoadObjectOfClass:[UIImage class]]) {
        [self alert:@"That item isn't a supported image."];
        return;
    }
    [prov loadObjectOfClass:[UIImage class] completionHandler:^(id<NSItemProviderReading> obj, NSError *err) {
        UIImage *img = [obj isKindOfClass:[UIImage class]] ? (UIImage *)obj : nil;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!img) {
                [ws alert:[NSString stringWithFormat:@"Couldn't load that photo.%@", err ? [@" " stringByAppendingString:err.localizedDescription] : @""]];
                return;
            }
            [ws useWallpaperImage:img];
        });
    }];
}

- (void)pasteImage {
    UIImage *img = [UIPasteboard generalPasteboard].image;
    if (!img) {
        [self alert:@"There's no image on the clipboard. Copy a photo first, then try again."];
        return;
    }
    [self useWallpaperImage:img];
}

- (void)useWallpaperImage:(UIImage *)img {
    __weak typeof(self) ws = self;
    [[LCEngine shared] setWallpaperImage:img completion:^(NSString *error) {
        if (error) [ws alert:error]; else LCFeedbackSuccess();
        [ws.tableView reloadData];
    }];
}

#pragma mark colour picker

- (void)colorPickerViewController:(UIColorPickerViewController *)vc didSelectColor:(UIColor *)color continuously:(BOOL)continuously {
    if (self.pickingRow.setColor) self.pickingRow.setColor(color);
    [[LCEngine shared] refresh];
    if (!continuously) LCFeedbackTap();
}

- (void)colorPickerViewControllerDidFinish:(UIColorPickerViewController *)vc {
    [self.tableView reloadData];
}

@end

#pragma mark - Entry point

__attribute__((constructor))
static void LCThemeInit(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[LCEngine shared] start];
    });
}
