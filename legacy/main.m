#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
@interface VC : UIViewController <WKUIDelegate>
@end
@implementation VC
- (void)viewDidLoad {
  [super viewDidLoad];
  WKWebViewConfiguration *c = [WKWebViewConfiguration new];
  c.allowsInlineMediaPlayback = YES;
  WKWebView *w = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:c];
  w.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  w.UIDelegate = self;
  [self.view addSubview:w];
  NSURL *u = [NSBundle.mainBundle URLForResource:@"index" withExtension:@"html"];
  [w loadFileURL:u allowingReadAccessToURL:u.URLByDeletingLastPathComponent];
}
- (void)webView:(WKWebView *)w runJavaScriptAlertPanelWithMessage:(NSString *)m initiatedByFrame:(WKFrameInfo *)f completionHandler:(void (^)(void))done {
  UIAlertController *a = [UIAlertController alertControllerWithTitle:nil message:m preferredStyle:UIAlertControllerStyleAlert];
  [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x){ done(); }]];
  [self presentViewController:a animated:YES completion:nil];
}
- (WKWebView *)webView:(WKWebView *)w createWebViewWithConfiguration:(WKWebViewConfiguration *)c forNavigationAction:(WKNavigationAction *)n windowFeatures:(WKWindowFeatures *)f {
  [UIApplication.sharedApplication openURL:n.request.URL options:@{} completionHandler:nil];
  return nil;
}
@end
@interface App : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end
@implementation App
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o {
  self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
  self.window.rootViewController = [VC new];
  [self.window makeKeyAndVisible];
  return YES;
}
@end
int main(int argc, char *argv[]) {
  @autoreleasepool { return UIApplicationMain(argc, argv, nil, NSStringFromClass(App.class)); }
}
