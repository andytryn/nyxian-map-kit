//
// LocationManager.h
// Map Kit
//
// Created by Anonym on 06.11.25.
//

#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>

#ifndef LOCATIONMANAGER_H
#define LOCATIONMANAGER_H

@protocol LocationManagerDelegate <NSObject>

@optional
- (void)locationManagerDidUpdateLocation:(CLLocation *)location;
- (void)locationManagerDidFailWithError:(NSError *)error;
- (void)locationManagerDidChangeAuthorizationStatus:(CLAuthorizationStatus)status;

@end

@interface LocationManager : NSObject <CLLocationManagerDelegate>

@property (weak, nonatomic) id<LocationManagerDelegate> delegate;
@property (readonly, nonatomic) CLLocation *currentLocation;
@property (readonly, nonatomic) CLAuthorizationStatus authorizationStatus;

+ (instancetype)sharedManager;

- (void)requestLocationPermission;
- (void)startUpdatingLocation;
- (void)stopUpdatingLocation;
- (BOOL)isLocationServicesEnabled;

@end

#endif /* LOCATIONMANAGER_H */

