#import <UIKit/UIKit.h>
#import "JB27Installer.h"

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@interface RootVC : UIViewController
@property (nonatomic, strong) UITextView *logView;
@end

@implementation RootVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Bootstrap27";
    self.view.backgroundColor = UIColor.systemBackgroundColor;

    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"Install Bootstrap" forState:UIControlStateNormal];
    btn.translatesAutoresizingMaskIntoConstraints = NO;
    [btn addTarget:self action:@selector(install) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];

    self.logView = [UITextView new];
    self.logView.editable = NO;
    self.logView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.logView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.logView];

    UILayoutGuide *s = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [btn.topAnchor constraintEqualToAnchor:s.topAnchor constant:16],
        [btn.centerXAnchor constraintEqualToAnchor:s.centerXAnchor],
        [self.logView.topAnchor constraintEqualToAnchor:btn.bottomAnchor constant:12],
        [self.logView.leadingAnchor constraintEqualToAnchor:s.leadingAnchor],
        [self.logView.trailingAnchor constraintEqualToAnchor:s.trailingAnchor],
        [self.logView.bottomAnchor constraintEqualToAnchor:s.bottomAnchor],
    ]];

    self.logView.text =
        @"Bootstrap27 — rootless prefix installer\n"
        "Needs live KRW session + sandbox escape in-process for /var/jb.\n"
        "Without that, installs under /var/mobile/jb.\n"
        "Optional: Documents/bootstrap.tar (Procursus rootless ustar)\n";
}

- (void)install {
    NSString *err = nil;
    BOOL ok = JB27Install(nil, nil, &err);
    self.logView.text = [self.logView.text stringByAppendingFormat:
        @"\n[%@] %@\nPREFIX=%@\n",
        ok ? @"OK" : @"FAIL", err ?: @"", JB27Prefix() ?: @"(nil)"];
}
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController =
        [[UINavigationController alloc] initWithRootViewController:[RootVC new]];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
