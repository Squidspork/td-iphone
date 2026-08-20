#import <UIKit/UIKit.h>
#import <objc/runtime.h>

#include <stdio.h>
#include <stdlib.h>

#import "SDL_uikitappdelegate.h"

@interface VanillaTDIOSDelegate : SDLUIKitDelegate
@end

@interface SDLUIKitDelegate (VanillaTDPrivate)
- (void)postFinishLaunch;
@end

static NSString *VanillaTDGetAppDelegateClassName(id self, SEL selector)
{
	(void)self;
	(void)selector;
	return @"VanillaTDIOSDelegate";
}

@implementation VanillaTDIOSDelegate

+ (void)load
{
	Class meta_class = object_getClass([SDLUIKitDelegate class]);
	Method method = class_getClassMethod([SDLUIKitDelegate class], @selector(getAppDelegateClassName));
	char const *types = method ? method_getTypeEncoding(method) : "@@:";
	class_replaceMethod(meta_class, @selector(getAppDelegateClassName), (IMP)VanillaTDGetAppDelegateClassName, types);
}

- (void)vanillatd_requestLandscapeGeometry
{
	if (@available(iOS 16.0, *)) {
		UIWindowScene *window_scene = nil;
		UIWindow *window = [self window];
		if ([window respondsToSelector:@selector(windowScene)]) {
			window_scene = window.windowScene;
		}
		if (!window_scene) {
			for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
				if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState != UISceneActivationStateUnattached) {
					window_scene = (UIWindowScene *)scene;
					break;
				}
			}
		}
		if (!window_scene) {
			return;
		}

		UIWindowSceneGeometryPreferencesIOS *preferences =
			[[UIWindowSceneGeometryPreferencesIOS alloc] initWithInterfaceOrientations:UIInterfaceOrientationMaskLandscape];
		[window_scene requestGeometryUpdateWithPreferences:preferences errorHandler:^(NSError *error) {
			NSLog(@"VanillaTD iOS: landscape geometry request failed: %@", error);
		}];
#if !__has_feature(objc_arc)
		[preferences release];
#endif

		for (UIWindow *scene_window in window_scene.windows) {
			[scene_window.rootViewController setNeedsUpdateOfSupportedInterfaceOrientations];
		}
	} else {
		[UIViewController attemptRotationToDeviceOrientation];
	}
}

- (UIInterfaceOrientationMask)application:(UIApplication *)application supportedInterfaceOrientationsForWindow:(UIWindow *)window
{
	(void)application;
	(void)window;
	return UIInterfaceOrientationMaskLandscape;
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
	BOOL launched = [super application:application didFinishLaunchingWithOptions:launchOptions];
	[self vanillatd_requestLandscapeGeometry];
	return launched;
}

- (void)applicationDidBecomeActive:(UIApplication *)application
{
	[super applicationDidBecomeActive:application];
	[self vanillatd_requestLandscapeGeometry];
}

- (void)postFinishLaunch
{
	[self vanillatd_requestLandscapeGeometry];
	[super postFinishLaunch];
}

@end
