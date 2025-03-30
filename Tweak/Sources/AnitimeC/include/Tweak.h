#import <UIKit/UIKit.h>
#if DEBUG
#import <RemoteLog.h>
#endif

@interface SBBacklightController : NSObject
@end

@interface SBLockScreenManager : NSObject
@end

@interface SBFLockScreenDateViewController : UIViewController
- (UIView *)dateView;
@end

