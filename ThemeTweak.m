#import <UIKit/UIKit.h>
#import <objc/runtime.h>

@interface LCThemeController : NSObject
@property (nonatomic, strong) UIButton *themeButton;
+ (instancetype)shared;
- (void)setup;
- (void)applySavedTheme;
@end

@implementation LCThemeController

+ (instancetype)shared {
    static LCThemeController *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[LCThemeController alloc] init];
    });
    return instance;
}

- (NSArray<NSDictionary *> *)themes {
    return @[
        @{@"name": @"Default Blue", @"color": [UIColor systemBlueColor]},
        @{@"name": @"Cyber Purple", @"color": [UIColor systemPurpleColor]},
        @{@"name": @"Crimson Red", @"color": [UIColor systemRedColor]},
        @{@"name": @"Neon Green", @"color": [UIColor systemGreenColor]},
        @{@"name": @"Royal Gold", @"color": [UIColor systemOrangeColor]},
        @{@"name": @"Electric Cyan", @"color": [UIColor systemTealColor]},
        @{@"name": @"Hot Pink", @"color": [UIColor systemPinkColor]}
    ];
}

- (void)setup {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self applySavedTheme];
        [self addFloatingButton];
    });
}

- (void)applySavedTheme {
    NSInteger idx = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCThemeIndex"];
    NSArray *themes = [self themes];
    if (idx < 0 || idx >= themes.count) idx = 0;
    UIColor *chosen = themes[idx][@"color"];

    [UIView appearance].tintColor = chosen;
    [UINavigationBar appearance].tintColor = chosen;
    [UITabBar appearance].tintColor = chosen;
    [UISwitch appearance].onTintColor = chosen;

    for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *window in scene.windows) {
                window.tintColor = chosen;
            }
        }
    }
    if (self.themeButton) {
        self.themeButton.backgroundColor = [chosen colorWithAlphaComponent:0.9];
    }
}

- (void)addFloatingButton {
    UIWindow *keyWindow = nil;
    for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *w in scene.windows) {
                if (w.isKeyWindow) { keyWindow = w; break; }
            }
        }
    }
    if (!keyWindow || self.themeButton) return;

    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(keyWindow.bounds.size.width - 56, 110, 42, 42);
    btn.layer.cornerRadius = 21;
    btn.clipsToBounds = YES;
    [btn setTitle:@"🎨" forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:20];
    btn.layer.shadowColor = [UIColor blackColor].CGColor;
    btn.layer.shadowOpacity = 0.3;
    btn.layer.shadowRadius = 4;

    [btn addTarget:self action:@selector(showThemeMenu) forControlEvents:UIControlEventTouchUpInside];
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleDrag:)];
    [btn addGestureRecognizer:pan];

    [keyWindow addSubview:btn];
    self.themeButton = btn;
    [self applySavedTheme];
}

- (void)handleDrag:(UIPanGestureRecognizer *)pan {
    UIView *view = pan.view;
    CGPoint translation = [pan translationInView:view.superview];
    view.center = CGPointMake(view.center.x + translation.x, view.center.y + translation.y);
    [pan setTranslation:CGPointZero inView:view.superview];
}

- (void)showThemeMenu {
    UIWindow *keyWindow = self.themeButton.window;
    UIViewController *rootVC = keyWindow.rootViewController;
    while (rootVC.presentedViewController) {
        rootVC = rootVC.presentedViewController;
    }

    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"LiveContainer Theme"
                                                                   message:@"Pick an accent color (drag the 🎨 button anywhere to move it):"
                                                            preferredStyle:UIAlertControllerStyleActionSheet];

    NSArray *themes = [self themes];
    for (NSInteger i = 0; i < themes.count; i++) {
        NSString *name = themes[i][@"name"];
        [sheet addAction:[UIAlertAction actionWithTitle:name style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [[NSUserDefaults standardUserDefaults] setInteger:i forKey:@"LCThemeIndex"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            [self applySavedTheme];
        }]];
    }

    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [rootVC presentViewController:sheet animated:YES completion:nil];
}

@end

__attribute__((constructor))
static void initThemeTweak(void) {
    [[LCThemeController shared] setup];
}
