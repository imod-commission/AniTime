#import <UIKit/UIKit.h>
#include <RemoteLog.h>

@interface SBBacklightController : NSObject
@end

@interface SBLockScreenManager : NSObject
@end

@interface SBFLockScreenDateViewController : UIViewController
- (UIView *)dateView;
@end

@interface SBFLockScreenDateView : UIView
@end

@interface CSProminentTimeView: UIView
@end

@interface BSUIVibrancyEffectView : UIView
@end

@interface CSProminentDisplayView: UIView
@property (nonatomic, retain) BSUIVibrancyEffectView *vibrancyEffectView;
@property (nonatomic, retain) CSProminentTimeView *timeView;
@end

@interface CSProminentDisplayViewController: UIViewController
@end