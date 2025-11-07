//
// AppDelegate.m
// Map Kit
//
// Created by Anonym on 06.11.25.
//

#import "AppDelegate.h"
#import "Controllers/Map/MapViewController.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
	self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];

	MapViewController *mapVC = [[MapViewController alloc] init];
	UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:mapVC];
	self.window.rootViewController = navController;
	[self.window makeKeyAndVisible];

	return YES;
}


@end
