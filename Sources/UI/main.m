#import <UIKit/UIKit.h>
#import "LB27Installer.h"

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@interface RootVC : UIViewController
@property (nonatomic, strong) UITextView *log;
@end

@implementation RootVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"LaraBootstrap27";
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    self.log = [UITextView new];
    self.log.editable = NO;
    self.log.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
    self.log.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.log];
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:@"Install / Seed Bootstrap" forState:UIControlStateNormal];
    b.translatesAutoresizingMaskIntoConstraints = NO;
    [b addTarget:self action:@selector(go) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:b];
    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [b.topAnchor constraintEqualToAnchor:g.topAnchor constant:12],
        [b.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:16],
        [self.log.topAnchor constraintEqualToAnchor:b.bottomAnchor constant:8],
        [self.log.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
        [self.log.trailingAnchor constraintEqualToAnchor:g.trailingAnchor],
        [self.log.bottomAnchor constraintEqualToAnchor:g.bottomAnchor],
    ]];
    self.log.text = @"Standalone shell stages bootstrap under Documents/LaraJB.\n"
                     "Full /var/jb path requires in-process Lara (see docs/HOOK_LARA.md).\n";
}
- (void)go {
    NSString *err = nil;
    BOOL ok = LB27InstallBootstrap(nil, YES, &err);
    self.log.text = [self.log.text stringByAppendingFormat:@"\n%@ %@\nprefix=%@\n",
                     ok ? @"OK" : @"FAIL", err ?: @"", LB27ActivePrefix() ?: @"(nil)"];
}
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:[RootVC new]];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
