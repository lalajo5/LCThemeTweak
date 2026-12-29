#import <UIKit/UIKit.h>
#import <CoreText/CoreText.h>
#import <objc/runtime.h>

@interface LCThemeStudioVC : UIViewController <UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@property (nonatomic, copy) void (^onUpdate)(void);
@end

@interface LCThemeController : NSObject
@property (nonatomic, strong) UIButton *themeButton;
@property (nonatomic, strong) UIImageView *bgImageView;
@property (nonatomic, strong) CAGradientLayer *gradientLayer;
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UIView *dimView;
+ (instancetype)shared;
- (void)setup;
- (void)applyAll;
- (NSArray<NSDictionary *> *)accentPresets;
- (NSArray<NSDictionary *> *)gradientPresets;
- (NSArray<NSString *> *)fontPresets;
- (NSString *)savedBgPath;
- (UIColor *)currentAccentColor;
@end

static NSString *gSelectedFontStyle = @"Default";

@implementation UIView (LCThemeTransparency)
+ (void)load {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        Method orig = class_getInstanceMethod(self, @selector(didMoveToWindow));
        Method swiz = class_getInstanceMethod(self, @selector(lc_didMoveToWindow));
        if (orig && swiz) method_exchangeImplementations(orig, swiz);
    });
}
- (void)lc_didMoveToWindow {
    [self lc_didMoveToWindow];
    if (!self.window) return;
    NSString *cls = NSStringFromClass([self class]);
    BOOL hasBG = ([[NSFileManager defaultManager] fileExistsAtPath:[[LCThemeController shared] savedBgPath]] || [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeGradientIndex"] > 0);
    if (hasBG && ([cls containsString:@"Hosting"] || [cls containsString:@"Transition"] || [cls containsString:@"DropShadow"] || [cls isEqualToString:@"UIView"] || [self isKindOfClass:[UICollectionView class]] || [self isKindOfClass:[UITableView class]])) {
        UIViewController *presented = self.window.rootViewController.presentedViewController;
        if (!presented || ![self isDescendantOfView:presented.view]) {
            self.backgroundColor = [UIColor clearColor];
        }
    }
    if ([self isKindOfClass:[UILabel class]] && ![gSelectedFontStyle isEqualToString:@"Default"]) {
        UILabel *lbl = (UILabel *)self;
        CGFloat sz = lbl.font.pointSize ?: 15.0;
        BOOL bold = (lbl.font.fontDescriptor.symbolicTraits & UIFontDescriptorTraitBold) != 0;
        UIFont *newFont = nil;
        if ([gSelectedFontStyle isEqualToString:@"Monospace"]) newFont = [UIFont monospacedSystemFontOfSize:sz weight:bold ? UIFontWeightBold : UIFontWeightRegular];
        else if ([gSelectedFontStyle isEqualToString:@"Serif"]) {
            UIFontDescriptor *d = [[UIFont systemFontOfSize:sz weight:bold ? UIFontWeightBold : UIFontWeightRegular].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignSerif];
            if (d) newFont = [UIFont fontWithDescriptor:d size:sz];
        } else if ([gSelectedFontStyle isEqualToString:@"Rounded"]) {
            UIFontDescriptor *d = [[UIFont systemFontOfSize:sz weight:bold ? UIFontWeightBold : UIFontWeightRegular].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
            if (d) newFont = [UIFont fontWithDescriptor:d size:sz];
        } else if ([gSelectedFontStyle isEqualToString:@"Avenir"]) {
            newFont = [UIFont fontWithName:(bold ? @"AvenirNext-DemiBold" : @"AvenirNext-Regular") size:sz];
        }
        if (newFont) lbl.font = newFont;
    }
}
@end

@implementation LCThemeController
+ (instancetype)shared {
    static LCThemeController *inst = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        inst = [[LCThemeController alloc] init];
        gSelectedFontStyle = [[NSUserDefaults standardUserDefaults] stringForKey:@"LCThemeFontStyle"] ?: @"Default";
    });
    return inst;
}
- (NSArray<NSDictionary *> *)accentPresets {
    return @[
        @{@"name": @"Default Blue", @"color": [UIColor systemBlueColor]},
        @{@"name": @"Cyber Purple", @"color": [UIColor systemPurpleColor]},
        @{@"name": @"Crimson Red", @"color": [UIColor systemRedColor]},
        @{@"name": @"Neon Green", @"color": [UIColor systemGreenColor]},
        @{@"name": @"Royal Gold", @"color": [UIColor systemOrangeColor]},
        @{@"name": @"Electric Cyan", @"color": [UIColor systemTealColor]},
        @{@"name": @"Hot Pink", @"color": [UIColor systemPinkColor]},
        @{@"name": @"Indigo Night", @"color": [UIColor systemIndigoColor]},
        @{@"name": @"Mint Fresh", @"color": [UIColor systemMintColor]},
        @{@"name": @"Solar Yellow", @"color": [UIColor systemYellowColor]}
    ];
}
- (NSArray<NSDictionary *> *)gradientPresets {
    return @[
        @{@"name": @"None", @"colors": @[]},
        @{@"name": @"Cyberpunk Neon", @"colors": @[(id)[UIColor colorWithRed:0.12 green:0.04 blue:0.28 alpha:1].CGColor, (id)[UIColor colorWithRed:0.45 green:0.06 blue:0.42 alpha:1].CGColor, (id)[UIColor colorWithRed:0.05 green:0.25 blue:0.45 alpha:1].CGColor]},
        @{@"name": @"Midnight Ocean", @"colors": @[(id)[UIColor colorWithRed:0.02 green:0.07 blue:0.18 alpha:1].CGColor, (id)[UIColor colorWithRed:0.05 green:0.22 blue:0.38 alpha:1].CGColor]},
        @{@"name": @"Sunset Vaporwave", @"colors": @[(id)[UIColor colorWithRed:0.28 green:0.06 blue:0.24 alpha:1].CGColor, (id)[UIColor colorWithRed:0.65 green:0.18 blue:0.22 alpha:1].CGColor, (id)[UIColor colorWithRed:0.15 green:0.08 blue:0.25 alpha:1].CGColor]},
        @{@"name": @"Emerald Matrix", @"colors": @[(id)[UIColor colorWithRed:0.02 green:0.12 blue:0.06 alpha:1].CGColor, (id)[UIColor colorWithRed:0.04 green:0.28 blue:0.14 alpha:1].CGColor]},
        @{@"name": @"Obsidian Gold", @"colors": @[(id)[UIColor colorWithRed:0.08 green:0.08 blue:0.09 alpha:1].CGColor, (id)[UIColor colorWithRed:0.28 green:0.21 blue:0.06 alpha:1].CGColor]}
    ];
}
- (NSArray<NSString *> *)fontPresets { return @[@"Default", @"Rounded", @"Monospace", @"Serif", @"Avenir"]; }
- (UIColor *)colorFromHex:(NSString *)hex {
    NSString *c = [[hex stringByReplacingOccurrencesOfString:@"#" withString:@""] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (c.length != 6) return nil;
    unsigned int rgb = 0;
    [[NSScanner scannerWithString:c] scanHexInt:&rgb];
    return [UIColor colorWithRed:((rgb >> 16) & 0xFF)/255.0 green:((rgb >> 8) & 0xFF)/255.0 blue:(rgb & 0xFF)/255.0 alpha:1.0];
}
- (UIColor *)currentAccentColor {
    NSString *hex = [[NSUserDefaults standardUserDefaults] stringForKey:@"LCThemeCustomHex"];
    if (hex.length > 0) { UIColor *c = [self colorFromHex:hex]; if (c) return c; }
    NSInteger idx = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeIndex"];
    NSArray *p = [self accentPresets];
    return p[(idx >= 0 && idx < p.count) ? idx : 0][@"color"];
}
- (UIWindow *)activeWindow {
    for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
        if ([s isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *ws = (UIWindowScene *)s;
            for (UIWindow *w in ws.windows) if (w.isKeyWindow) return w;
            if (ws.windows.firstObject) return ws.windows.firstObject;
        }
    }
    return nil;
}
- (NSString *)savedBgPath {
    return [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"LCThemeCustomBG.jpg"];
}
- (void)setup {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *n) { [self applyAll]; }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self applyAll]; });
}
- (void)clearTree:(UIView *)v {
    if (!v || v == self.bgImageView || v == self.blurView || v == self.dimView || v == self.themeButton) return;
    NSString *cls = NSStringFromClass([v class]);
    if ([cls containsString:@"Hosting"] || [cls containsString:@"Transition"] || [cls containsString:@"DropShadow"] || [cls isEqualToString:@"UIView"] || [v isKindOfClass:[UICollectionView class]] || [v isKindOfClass:[UITableView class]]) {
        v.backgroundColor = [UIColor clearColor];
    }
    if ([v isKindOfClass:[UILabel class]] && ![gSelectedFontStyle isEqualToString:@"Default"]) {
        UILabel *lbl = (UILabel *)v;
        CGFloat sz = lbl.font.pointSize ?: 15.0;
        BOOL bold = (lbl.font.fontDescriptor.symbolicTraits & UIFontDescriptorTraitBold) != 0;
        UIFont *nf = nil;
        if ([gSelectedFontStyle isEqualToString:@"Monospace"]) nf = [UIFont monospacedSystemFontOfSize:sz weight:bold ? UIFontWeightBold : UIFontWeightRegular];
        else if ([gSelectedFontStyle isEqualToString:@"Serif"]) {
            UIFontDescriptor *d = [[UIFont systemFontOfSize:sz weight:bold ? UIFontWeightBold : UIFontWeightRegular].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignSerif];
            if (d) nf = [UIFont fontWithDescriptor:d size:sz];
        } else if ([gSelectedFontStyle isEqualToString:@"Rounded"]) {
            UIFontDescriptor *d = [[UIFont systemFontOfSize:sz weight:bold ? UIFontWeightBold : UIFontWeightRegular].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
            if (d) nf = [UIFont fontWithDescriptor:d size:sz];
        } else if ([gSelectedFontStyle isEqualToString:@"Avenir"]) {
            nf = [UIFont fontWithName:(bold ? @"AvenirNext-DemiBold" : @"AvenirNext-Regular") size:sz];
        }
        if (nf) lbl.font = nf;
    }
    for (UIView *sub in v.subviews) [self clearTree:sub];
}
- (void)applyAll {
    gSelectedFontStyle = [[NSUserDefaults standardUserDefaults] stringForKey:@"LCThemeFontStyle"] ?: @"Default";
    UIWindow *win = [self activeWindow];
    if (!win) return;
    NSInteger mode = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeAppearance"];
win.overrideUserInterfaceStyle = (mode == 1) ? UIUserInterfaceStyleDark : ((mode == 2) ? UIUserInterfaceStyleLight : UIUserInterfaceStyleUnspecified);
NSData *imgData = [NSData dataWithContentsOfFile:[self savedBgPath]];
NSInteger gIdx = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeGradientIndex"];
NSArray *grads = [self gradientPresets];
if (gIdx < 0 || gIdx >= grads.count) gIdx = 0;
if (imgData != nil || gIdx > 0) {
if (!self.bgImageView) {
self.bgImageView = [[UIImageView alloc] initWithFrame:win.bounds];
self.bgImageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
self.bgImageView.contentMode = UIViewContentModeScaleAspectFill;
self.bgImageView.clipsToBounds = YES;
[win insertSubview:self.bgImageView atIndex:0];
self.gradientLayer = [CAGradientLayer layer];
self.gradientLayer.startPoint = CGPointMake(0, 0);
self.gradientLayer.endPoint = CGPointMake(1, 1);
[self.bgImageView.layer addSublayer:self.gradientLayer];
self.blurView = [[UIVisualEffectView alloc] initWithFrame:self.bgImageView.bounds];
self.blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
[self.bgImageView addSubview:self.blurView];
self.dimView = [[UIView alloc] initWithFrame:self.bgImageView.bounds];
self.dimView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
[self.bgImageView addSubview:self.dimView];
}
self.bgImageView.frame = win.bounds;
self.gradientLayer.frame = self.bgImageView.bounds;
if (imgData) { self.bgImageView.image = [UIImage imageWithData:imgData]; self.gradientLayer.hidden = YES; }
else { self.bgImageView.image = nil; self.gradientLayer.hidden = NO; self.gradientLayer.colors = grads[gIdx][@"colors"]; }
NSInteger blur = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeBlurMode"];
self.blurView.effect = (blur == 1) ? [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark] : ((blur == 2) ? [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterialLight] : ((blur == 3) ? [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial] : nil));
self.dimView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:[[NSUserDefaults standardUserDefaults] floatForKey:@"LCThemeDimAlpha"]];
[win sendSubviewToBack:self.bgImageView];
win.backgroundColor = [UIColor clearColor];
if (win.rootViewController.view) [self clearTree:win.rootViewController.view];
} else {
[self.bgImageView removeFromSuperview];
self.bgImageView = nil;
if (win.rootViewController.view) [self clearTree:win.rootViewController.view];
}
UIColor *chosen = [self currentAccentColor];
[UIView appearance].tintColor = chosen;
[UINavigationBar appearance].tintColor = chosen;
[UITabBar appearance].tintColor = chosen;
[UISwitch appearance].onTintColor = chosen;
win.tintColor = chosen;
if (!self.themeButton) {
UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
btn.frame = CGRectMake(win.bounds.size.width - 58, 120, 44, 44);
btn.layer.cornerRadius = 22;
btn.clipsToBounds = YES;
btn.titleLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
btn.layer.borderWidth = 1.5;
btn.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.8].CGColor;
[btn addTarget:self action:@selector(openStudio) forControlEvents:UIControlEventTouchUpInside];
[btn addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleDrag:)]];
[win addSubview:btn];
self.themeButton = btn;
}
NSArray *icons = @[@"🎨", @"✨", @"🌙", @"•"];
NSInteger iIdx = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeButtonIcon"];
[self.themeButton setTitle:icons[(iIdx >= 0 && iIdx < icons.count) ? iIdx : 0] forState:UIControlStateNormal];
self.themeButton.backgroundColor = [chosen colorWithAlphaComponent:0.92];
[win bringSubviewToFront:self.themeButton];
}
- (void)handleDrag:(UIPanGestureRecognizer *)pan {
CGPoint t = [pan translationInView:pan.view.superview];pan.view.center = CGPointMake(pan.view.center.x + t.x, pan.view.center.y + t.y);
[pan setTranslation:CGPointZero inView:pan.view.superview];
}
- (void)openStudio {
UIViewController *root = [self activeWindow].rootViewController;
while (root.presentedViewController) root = root.presentedViewController;
LCThemeStudioVC *st = [[LCThemeStudioVC alloc] init];
st.onUpdate = ^{ [self applyAll]; };
UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:st];
nav.modalPresentationStyle = UIModalPresentationPageSheet;
[root presentViewController:nav animated:YES completion:nil];
}
@end
@implementation LCThemeStudioVC
- (void)viewDidLoad {
[super viewDidLoad];
self.title = @"🎨 Theme Studio";
self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(closeStudio)];
UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
[self.view addSubview:scroll];
UIStackView *stack = [[UIStackView alloc] init];
stack.axis = UILayoutConstraintAxisVertical;
stack.spacing = 16;
stack.translatesAutoresizingMaskIntoConstraints = NO;
[scroll addSubview:stack];
[NSLayoutConstraint activateConstraints:@[
[stack.topAnchor constraintEqualToAnchor:scroll.topAnchor constant:16],
[stack.leadingAnchor constraintEqualToAnchor:scroll.leadingAnchor constant:16],
[stack.trailingAnchor constraintEqualToAnchor:scroll.trailingAnchor constant:-16],
[stack.bottomAnchor constraintEqualToAnchor:scroll.bottomAnchor constant:-30],
[stack.widthAnchor constraintEqualToAnchor:scroll.widthAnchor constant:-32]
]];
[stack addArrangedSubview:[self sec:@"ACCENT COLOR PRESETS"]];
UIScrollView *cScroll = [[UIScrollView alloc] init];
cScroll.showsHorizontalScrollIndicator = NO;
[cScroll.heightAnchor constraintEqualToConstant:52].active = YES;
UIStackView *cRow = [[UIStackView alloc] init];
cRow.axis = UILayoutConstraintAxisHorizontal;
cRow.spacing = 12;
cRow.translatesAutoresizingMaskIntoConstraints = NO;
[cScroll addSubview:cRow];
[NSLayoutConstraint activateConstraints:@[[cRow.topAnchor constraintEqualToAnchor:cScroll.topAnchor constant:4], [cRow.leadingAnchor constraintEqualToAnchor:cScroll.leadingAnchor], [cRow.trailingAnchor constraintEqualToAnchor:cScroll.trailingAnchor], [cRow.bottomAnchor constraintEqualToAnchor:cScroll.bottomAnchor constant:-4]]];
NSArray *accents = [[LCThemeController shared] accentPresets];
for (NSInteger i = 0; i < accents.count; i++) {
UIButton *sw = [UIButton buttonWithType:UIButtonTypeCustom];
sw.tag = i; sw.backgroundColor = accents[i][@"color"]; sw.layer.cornerRadius = 22; sw.layer.borderWidth = 2; sw.layer.borderColor = [UIColor whiteColor].CGColor;
[sw.widthAnchor constraintEqualToConstant:44].active = YES; [sw.heightAnchor constraintEqualToConstant:44].active = YES;
[sw addTarget:self action:@selector(pickAccent:) forControlEvents:UIControlEventTouchUpInside];
[cRow addArrangedSubview:sw];
}
[stack addArrangedSubview:cScroll];
UIButton *hexBtn = [self btn:@"#️⃣ Enter Custom Hex Color" bg:[UIColor secondarySystemGroupedBackgroundColor] fg:[UIColor labelColor]];
[hexBtn addTarget:self action:@selector(promptHexColor) forControlEvents:UIControlEventTouchUpInside];
[stack addArrangedSubview:hexBtn];
[stack addArrangedSubview:[self sec:@"FONT STYLE"]];
NSArray *fonts = [[LCThemeController shared] fontPresets];
UISegmentedControl *fontSeg = [[UISegmentedControl alloc] initWithItems:fonts];
NSInteger fIdx = [fonts indexOfObject:([[NSUserDefaults standardUserDefaults] stringForKey:@"LCThemeFontStyle"] ?: @"Default")];
fontSeg.selectedSegmentIndex = (fIdx == NSNotFound) ? 0 : fIdx;
[fontSeg addTarget:self action:@selector(fontChanged:) forControlEvents:UIControlEventValueChanged];
[stack addArrangedSubview:fontSeg];
[stack addArrangedSubview:[self sec:@"WALLPAPER & GRADIENTS"]];
UIButton *photoBtn = [self btn:@"🖼️ Choose Wallpaper from Photos" bg:[[LCThemeController shared] currentAccentColor] fg:[UIColor whiteColor]];
[photoBtn addTarget:self action:@selector(pickPhoto) forControlEvents:UIControlEventTouchUpInside];
[stack addArrangedSubview:photoBtn];
NSArray *grads = [[LCThemeController shared] gradientPresets];
for (NSInteger i = 1; i < grads.count; i++) {
UIButton *gBtn = [self btn:[NSString stringWithFormat:@"🌈 Gradient: %@", grads[i][@"name"]] bg:[UIColor secondarySystemGroupedBackgroundColor] fg:[UIColor labelColor]];
gBtn.tag = i;
[gBtn addTarget:self action:@selector(pickGradient:) forControlEvents:UIControlEventTouchUpInside];
[stack addArrangedSubview:gBtn];
}
UIButton *clearBgBtn = [self btn:@"🗑️ Clear Wallpaper / Gradient" bg:[UIColor secondarySystemGroupedBackgroundColor] fg:[UIColor systemRedColor]];
[clearBgBtn addTarget:self action:@selector(clearBackground) forControlEvents:UIControlEventTouchUpInside];
[stack addArrangedSubview:clearBgBtn];
[stack addArrangedSubview:[self sec:@"WALLPAPER BLUR & DARKNESS"]];
UISegmentedControl *blurSeg = [[UISegmentedControl alloc] initWithItems:@[@"No Blur", @"Dark Glass", @"Light Glass", @"Frosted"]];
blurSeg.selectedSegmentIndex = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeBlurMode"];
[blurSeg addTarget:self action:@selector(blurChanged:) forControlEvents:UIControlEventValueChanged];
[stack addArrangedSubview:blurSeg];
UISlider *dimSlider = [[UISlider alloc] init];
dimSlider.minimumValue = 0.0; dimSlider.maximumValue = 0.85;
dimSlider.value = [[NSUserDefaults standardUserDefaults] floatForKey:@"LCThemeDimAlpha"];
[dimSlider addTarget:self action:@selector(dimChanged:) forControlEvents:UIControlEventValueChanged];
[stack addArrangedSubview:dimSlider];
[stack addArrangedSubview:[self sec:@"INTERFACE MODE & BUTTON ICON"]];
UISegmentedControl *modeSeg = [[UISegmentedControl alloc] initWithItems:@[@"System", @"Force Dark", @"Force Light"]];
modeSeg.selectedSegmentIndex = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeAppearance"];
[modeSeg addTarget:self action:@selector(modeChanged:) forControlEvents:UIControlEventValueChanged];
[stack addArrangedSubview:modeSeg];
UISegmentedControl *iconSeg = [[UISegmentedControl alloc] initWithItems:@[@"🎨 Palette", @"✨ Sparkles", @"🌙 Moon", @"• Dot"]];
iconSeg.selectedSegmentIndex = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeButtonIcon"];
[iconSeg addTarget:self action:@selector(iconChanged:) forControlEvents:UIControlEventValueChanged];
[stack addArrangedSubview:iconSeg];
UIButton *resetBtn = [self btn:@"⚠️ Reset All Theme Settings" bg:[UIColor systemRedColor] fg:[UIColor whiteColor]];
[resetBtn addTarget:self action:@selector(resetAll) forControlEvents:UIControlEventTouchUpInside];
[stack addArrangedSubview:resetBtn];
}
- (UILabel *)sec:(NSString *)t { UILabel *l = [[UILabel alloc] init]; l.text = t; l.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]; l.textColor = [UIColor secondaryLabelColor]; return l; }
- (UIButton *)btn:(NSString *)t bg:(UIColor *)bg fg:(UIColor *)fg { UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem]; [b setTitle:t forState:UIControlStateNormal]; [b setTitleColor:fg forState:UIControlStateNormal]; b.backgroundColor = bg; b.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold]; b.layer.cornerRadius = 12; [b.heightAnchor constraintEqualToConstant:44].active = YES; return b; }
- (void)upd { if (self.onUpdate) self.onUpdate(); }
- (void)pickAccent:(UIButton *)s { [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"LCThemeCustomHex"]; [[NSUserDefaults standardUserDefaults] setInteger:s.tag forKey:@"LCThemeIndex"]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; }
- (void)promptHexColor {
UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Custom Hex Color" message:@"Enter 6-digit hex (e.g. #FF007F):" preferredStyle:UIAlertControllerStyleAlert];
[a addTextFieldWithConfigurationHandler:^(UITextField *tf) { tf.placeholder = @"#FF007F"; }];
[a addAction:[UIAlertAction actionWithTitle:@"Apply" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) { NSString *v = a.textFields.firstObject.text; if (v.length >= 6) { [[NSUserDefaults standardUserDefaults] setObject:v forKey:@"LCThemeCustomHex"]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; } }]];
[a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
[self presentViewController:a animated:YES completion:nil];
}
- (void)fontChanged:(UISegmentedControl *)s { NSString *c = [[LCThemeController shared] fontPresets][s.selectedSegmentIndex]; [[NSUserDefaults standardUserDefaults] setObject:c forKey:@"LCThemeFontStyle"]; [[NSUserDefaults standardUserDefaults] synchronize]; gSelectedFontStyle = c; [self upd]; }
- (void)pickPhoto { UIImagePickerController *p = [[UIImagePickerController alloc] init]; p.sourceType = UIImagePickerControllerSourceTypePhotoLibrary; p.delegate = self; [self presentViewController:p animated:YES completion:nil]; }
- (void)imagePickerController:(UIImagePickerController *)p didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info { UIImage *img = info[UIImagePickerControllerOriginalImage]; if (img) { [UIImageJPEGRepresentation(img, 0.85) writeToFile:[[LCThemeController shared] savedBgPath] atomically:YES]; [[NSUserDefaults standardUserDefaults] setInteger:0 forKey:@"LCThemeGradientIndex"]; [[NSUserDefaults standardUserDefaults] synchronize]; } [p dismissViewControllerAnimated:YES completion:^{ [self upd]; }]; }
- (void)pickGradient:(UIButton *)s { [[NSFileManager defaultManager] removeItemAtPath:[[LCThemeController shared] savedBgPath] error:nil]; [[NSUserDefaults standardUserDefaults] setInteger:s.tag forKey:@"LCThemeGradientIndex"]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; }
- (void)clearBackground { [[NSFileManager defaultManager] removeItemAtPath:[[LCThemeController shared] savedBgPath] error:nil]; [[NSUserDefaults standardUserDefaults] setInteger:0 forKey:@"LCThemeGradientIndex"]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; }
- (void)blurChanged:(UISegmentedControl *)s { [[NSUserDefaults standardUserDefaults] setInteger:s.selectedSegmentIndex forKey:@"LCThemeBlurMode"]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; }
- (void)dimChanged:(UISlider *)s { [[NSUserDefaults standardUserDefaults] setFloat:s.value forKey:@"LCThemeDimAlpha"]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; }
- (void)modeChanged:(UISegmentedControl *)s { [[NSUserDefaults standardUserDefaults] setInteger:s.selectedSegmentIndex forKey:@"LCThemeAppearance"]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; }
- (void)iconChanged:(UISegmentedControl *)s { [[NSUserDefaults standardUserDefaults] setInteger:s.selectedSegmentIndex forKey:@"LCThemeButtonIcon"]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; }
- (void)resetAll { for (NSString *k in @[@"LCThemeIndex", @"LCThemeCustomHex", @"LCThemeFontStyle", @"LCThemeGradientIndex", @"LCThemeBlurMode", @"LCThemeDimAlpha", @"LCThemeAppearance", @"LCThemeButtonIcon"]) [[NSUserDefaults standardUserDefaults] removeObjectForKey:k]; [[NSFileManager defaultManager] removeItemAtPath:[[LCThemeController shared] savedBgPath] error:nil]; [[NSUserDefaults standardUserDefaults] synchronize]; [self upd]; [self dismissViewControllerAnimated:YES completion:nil]; }
- (void)closeStudio { [self dismissViewControllerAnimated:YES completion:nil]; }
@end
__attribute__((constructor))
static void initThemeTweak(void) { [[LCThemeController shared] setup]; }