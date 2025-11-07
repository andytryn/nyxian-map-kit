//
// GeocodingService.h
// Map Kit
//
// Created by Anonym on 06.11.25.
//

#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import <MapKit/MapKit.h>

#ifndef GEOCODINGSERVICE_H
#define GEOCODINGSERVICE_H

@protocol GeocodingServiceDelegate <NSObject>

@optional
- (void)geocodingServiceDidFindLocation:(CLLocation *)location forAddress:(NSString *)address;
- (void)geocodingServiceDidFindAddress:(NSString *)address forLocation:(CLLocation *)location;
- (void)geocodingServiceDidFailWithError:(NSError *)error;

@end

@interface GeocodingService : NSObject

@property (weak, nonatomic) id<GeocodingServiceDelegate> delegate;

+ (instancetype)sharedService;

// Forward Geocoding: Alamat -> Koordinat
- (void)geocodeAddressString:(NSString *)addressString completionHandler:(void (^)(NSArray<CLPlacemark *> *placemarks, NSError *error))completionHandler;

// Reverse Geocoding: Koordinat -> Alamat
- (void)reverseGeocodeLocation:(CLLocation *)location completionHandler:(void (^)(NSArray<CLPlacemark *> *placemarks, NSError *error))completionHandler;

@end

#endif /* GEOCODINGSERVICE_H */

