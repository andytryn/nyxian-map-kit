//
// LocationManager.m
// Map Kit
//
// Created by Anonym on 06.11.25.
//

#import "LocationManager.h"

@interface LocationManager ()

@property (strong, nonatomic) CLLocationManager *locationManager;
@property (strong, nonatomic) CLLocation *currentLocation;

@end

@implementation LocationManager

+ (instancetype)sharedManager {
    static LocationManager *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[LocationManager alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _locationManager = [[CLLocationManager alloc] init];
        _locationManager.delegate = self;
        _locationManager.desiredAccuracy = kCLLocationAccuracyBest;
        _locationManager.distanceFilter = 10.0;
    }
    return self;
}

- (CLAuthorizationStatus)authorizationStatus {
    return _locationManager.authorizationStatus;
}

- (void)requestLocationPermission {
    CLAuthorizationStatus status = _locationManager.authorizationStatus;
    
    if (status == kCLAuthorizationStatusNotDetermined) {
        // Pastikan dipanggil di main thread
        if ([NSThread isMainThread]) {
            [_locationManager requestWhenInUseAuthorization];
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self->_locationManager requestWhenInUseAuthorization];
            });
        }
    } else if (status == kCLAuthorizationStatusDenied || status == kCLAuthorizationStatusRestricted) {
        if ([self.delegate respondsToSelector:@selector(locationManagerDidChangeAuthorizationStatus:)]) {
            [self.delegate locationManagerDidChangeAuthorizationStatus:status];
        }
    } else if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) {
        // Permission sudah diberikan, langsung start updating
        [self startUpdatingLocation];
    }
}

- (void)startUpdatingLocation {
    CLAuthorizationStatus status = _locationManager.authorizationStatus;
    
    if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) {
        if ([CLLocationManager locationServicesEnabled]) {
            [_locationManager startUpdatingLocation];
        }
    } else {
        [self requestLocationPermission];
    }
}

- (void)stopUpdatingLocation {
    [_locationManager stopUpdatingLocation];
}

- (BOOL)isLocationServicesEnabled {
    return [CLLocationManager locationServicesEnabled];
}

#pragma mark - CLLocationManagerDelegate

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    CLLocation *location = [locations lastObject];
    self.currentLocation = location;
    
    if ([self.delegate respondsToSelector:@selector(locationManagerDidUpdateLocation:)]) {
        [self.delegate locationManagerDidUpdateLocation:location];
    }
}

- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error {
    if ([self.delegate respondsToSelector:@selector(locationManagerDidFailWithError:)]) {
        [self.delegate locationManagerDidFailWithError:error];
    }
}

- (void)locationManagerDidChangeAuthorization:(CLLocationManager *)manager {
    CLAuthorizationStatus status = manager.authorizationStatus;
    
    if ([self.delegate respondsToSelector:@selector(locationManagerDidChangeAuthorizationStatus:)]) {
        [self.delegate locationManagerDidChangeAuthorizationStatus:status];
    }
    
    if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) {
        [self startUpdatingLocation];
    }
}

@end

