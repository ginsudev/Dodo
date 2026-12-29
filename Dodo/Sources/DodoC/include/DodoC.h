//
//  DodoC.h
//  Dodo
//
//  Created by Noah Little on 8/8/2026.
//

#import <UIKit/UIKit.h>
#import <AVKit/AVKit.h>
#import <CoreLocation/CoreLocation.h>
#include "MediaRemote.h"

#pragma mark - Location / Weather

@interface CLLocationManager (Private)
- (instancetype)initWithEffectiveBundleIdentifier:(NSString *)bundleIdentifier;
@end

@interface WFTemperatureUnitProvider : NSObject
@property (readonly) int userTemperatureUnit;
@end

@interface WeatherService : NSObject
@property (retain, nonatomic) WFTemperatureUnitProvider *temperatureUnitProvider;
+ (instancetype)sharedService;
@end

#pragma mark - Icon stuff

@interface SBHIconManager : NSObject
@end

@interface SBApplication : NSObject
@property (nonatomic,readonly) NSString * bundleIdentifier;
@property (nonatomic,readonly) NSString * displayName;
@end

@interface SBApplicationController : NSObject
+ (instancetype)sharedInstance;
- (SBApplication *)applicationWithBundleIdentifier:(NSString *)identifier;
@end

#pragma mark - Lock screen views
@interface CSCombinedListViewController : UIViewController
- (void) _updateListViewContentInset;
@end

@interface CSQuickActionsView : UIView
@end

@interface CSTeachableMomentsContainerView : UIView
@end

@interface SBDashBoardLockScreenEnvironment : NSObject
@end

@interface SBLockScreenViewControllerBase : NSObject
@end

@interface CSAdjunctItemView : UIView
@end

@interface NCNotificationStructuredListViewController : UIViewController
@property (nonatomic,readonly) CGSize effectiveContentSize;
@end

@interface NCNotificationListView : UIScrollView
@property (nonatomic,weak,readonly) id dataSource;
@end

// iOS 18+
__attribute__((weak_import))
@interface NCNotificationListSupplementaryViewsSection : NSObject
@property (nonatomic,weak,readonly) id delegate;
@property (nonatomic,readonly) NCNotificationListView *listView;
@end

// iOS 18+
__attribute__((weak_import))
@interface NCNotificationRootModernList : NSObject
@property (nonatomic,readonly) NSArray *notificationListSections;
@property (nonatomic,readonly) UIView *rootListView;
@end

@interface NCListAnimationSettings : NSObject
@property (nonatomic) CGFloat viewSpacing;
@end

@interface NCUNUIKitPrototypeSettings : NSObject
@property (nonatomic,readonly) NCListAnimationSettings *listAnimationSettings;
@end

__attribute__((weak_import))
@interface NCUNUIKitPrototypeDomain : NSObject
+ (NCUNUIKitPrototypeSettings *)rootSettings;
@end

@interface SBFLockScreenDateView : UIView
@end

@interface SBFLockScreenDateViewController : UIViewController
@end

@interface SBUIProudLockIconView : UIView
@end

@interface SBUICallToActionLabel : UIView
@end

@interface CSHomeAffordanceView : UIView
@end

@interface CSPageControl : UIView
@end

@interface CSCoverSheetViewController : UIViewController
@end

@interface SBSBackgroundContentDefinition : NSObject
@property (readonly, nonatomic) NSString *clientBundleIdentifier;
@end

@interface SBSLockScreenContentAction : NSObject
@property (nonatomic, strong, readwrite) SBSBackgroundContentDefinition *configurationObject;
@end

#pragma mark - Fetching media data

@interface CSListItem: NSObject
@property (readonly, nonatomic) NSString *groupingIdentifier;
@end

@interface CSAdjunctListItem : NSObject
@property (readonly, nonatomic) NSString *identifier;
@end

@interface CSAdjunctListModel: NSObject
@end

@interface MRArtwork : NSObject
@property (copy, nonatomic) NSData *imageData;
@end

@interface MRContentItemMetadata : NSObject
@property (nonatomic,copy) NSString * title;
@property (nonatomic,copy) NSString * trackArtistName;
@end

@interface MRContentItem : NSObject
@property (retain, nonatomic) MRArtwork *artwork;
@property (nonatomic,copy) MRContentItemMetadata * metadata;
- (instancetype)initWithNowPlayingInfo:(NSDictionary *)nowPlayingInfo;
@end

@interface SpringBoard : UIApplication
@end

@interface SBMediaController : NSObject
+ (instancetype)sharedInstance;
- (SBApplication *)nowPlayingApplication;
- (BOOL)isPlaying;
- (NSString *)nameOfPickedRoute;
- (BOOL)changeTrack:(long long)track eventSource:(long long)source; // `track` is an `int` before iOS 27
- (BOOL)togglePlayPauseForEventSource:(long long)arg1;
- (void)setNowPlayingInfo:(id)arg1;
@end

@interface AVRoutePickerView (Private)
- (void)_routePickerButtonTapped:(id)arg1;
@end

// MARK: - Alarm
@interface MTAlarm : NSObject
@property (nonatomic,readonly) NSUUID * alarmID;
@property (nonatomic,readonly) NSURL * alarmURL;
@property (nonatomic,readonly) NSDate * nextFireDate;
@property (nonatomic,readonly) NSString * displayTitle;
@property (assign,getter=isEnabled,nonatomic) BOOL enabled;
@end

@interface MTAlarmCache : NSObject
@property (nonatomic,retain) NSMutableArray<MTAlarm *> * orderedAlarms;
@property (nonatomic,retain) NSMutableArray * sleepAlarms;
@property (nonatomic,retain) MTAlarm * nextAlarm;
@end

@interface MTAlarmManager : NSObject
@property (nonatomic,retain) MTAlarmCache * cache;
@end

@interface SBScheduledAlarmObserver : NSObject
+ (instancetype)sharedInstance;
@end

// MARK: - Timer
@interface MTMetrics : NSObject
+ (instancetype)_sharedPublicMetrics;
@end

@interface MTTimer : NSObject
@property (readonly, nonatomic) NSUUID *timerID;
@property (readonly, nonatomic) NSDate *fireDate;
@property (readonly, nonatomic) CGFloat remainingTime;
@property (readonly, nonatomic) NSURL *timerURL;
@property (readonly, nonatomic) NSUInteger state;
@end

@interface MTTimerCache : NSObject
@property (retain, nonatomic) MTTimer *nextTimer;
@end

@interface MTTimerManager : NSObject
@property (retain, nonatomic) MTTimerCache *cache;
- (instancetype)initWithMetrics:(MTMetrics *)metrics;
@end

// MARK: - DND
@interface DNDState : NSObject
@property (getter=isActive,nonatomic,readonly) BOOL active;
@end

@interface DNDStateUpdate : NSObject
@property (nonatomic,copy,readonly) DNDState * state;
@end

@interface DNDNotificationsService : NSObject
@end

// MARK: - Flashlight
@interface AVFlashlight : NSObject
+ (BOOL)hasFlashlight;
@end

@interface SBUIFlashlightController : NSObject
+ (instancetype)sharedInstance;
- (void)turnFlashlightOnForReason:(id)arg1;
- (void)turnFlashlightOffForReason:(id)arg1;
- (void)warmUp;
@end

#pragma mark - Private
@interface UIView (Private)
- (UIViewController *)_viewControllerForAncestor;
@end

@interface BLSAlwaysOnFrameSpecifier : NSObject
@property (nonatomic, readonly) NSDateInterval *presentationInterval;
@end

@interface UIViewController (Private)
- (BOOL)_canShowWhileLocked;
// Always-On display updates. The frame specifier is nil when the screen wakes.
- (NSArray *)_timelinesForDateInterval:(NSDateInterval *)dateInterval;
- (void)_updateWithFrameSpecifier:(BLSAlwaysOnFrameSpecifier *)frameSpecifier;
- (void)_updateWithFrameSpecifier:(BLSAlwaysOnFrameSpecifier *)frameSpecifier completion:(void (^)(void))completion;
@end

@interface UIDevice (Private)
+ (BOOL)_hasHomeButton;
@end

@interface HostingScrollView : UIScrollView

@end
