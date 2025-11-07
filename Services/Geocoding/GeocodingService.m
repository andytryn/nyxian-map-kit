//
// GeocodingService.m
// Map Kit
//
// Created by Anonym on 06.11.25.
//

#import "GeocodingService.h"

@interface GeocodingService ()

@property (strong, nonatomic) CLGeocoder *geocoder;

@end

@implementation GeocodingService

+ (instancetype)sharedService {
    static GeocodingService *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[GeocodingService alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _geocoder = [[CLGeocoder alloc] init];
    }
    return self;
}

- (void)geocodeAddressString:(NSString *)addressString completionHandler:(void (^)(NSArray<CLPlacemark *> *placemarks, NSError *error))completionHandler {
    if (!addressString || addressString.length == 0) {
        if (completionHandler) {
            NSError *error = [NSError errorWithDomain:@"GeocodingService" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Alamat tidak boleh kosong"}];
            completionHandler(nil, error);
        }
        return;
    }
    
    [self.geocoder geocodeAddressString:addressString completionHandler:^(NSArray<CLPlacemark *> *placemarks, NSError *error) {
        if (completionHandler) {
            completionHandler(placemarks, error);
        }
        
        if (error) {
            if ([self.delegate respondsToSelector:@selector(geocodingServiceDidFailWithError:)]) {
                [self.delegate geocodingServiceDidFailWithError:error];
            }
        } else if (placemarks.count > 0) {
            CLPlacemark *placemark = placemarks.firstObject;
            if (placemark.location && [self.delegate respondsToSelector:@selector(geocodingServiceDidFindLocation:forAddress:)]) {
                [self.delegate geocodingServiceDidFindLocation:placemark.location forAddress:addressString];
            }
        }
    }];
}

- (void)reverseGeocodeLocation:(CLLocation *)location completionHandler:(void (^)(NSArray<CLPlacemark *> *placemarks, NSError *error))completionHandler {
    if (!location) {
        if (completionHandler) {
            NSError *error = [NSError errorWithDomain:@"GeocodingService" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Lokasi tidak valid"}];
            completionHandler(nil, error);
        }
        return;
    }
    
    [self.geocoder reverseGeocodeLocation:location completionHandler:^(NSArray<CLPlacemark *> *placemarks, NSError *error) {
        if (completionHandler) {
            completionHandler(placemarks, error);
        }
        
        if (error) {
            if ([self.delegate respondsToSelector:@selector(geocodingServiceDidFailWithError:)]) {
                [self.delegate geocodingServiceDidFailWithError:error];
            }
        } else if (placemarks.count > 0) {
            CLPlacemark *placemark = placemarks.firstObject;
            NSMutableString *addressString = [[NSMutableString alloc] init];
            
            if (placemark.thoroughfare) {
                [addressString appendString:placemark.thoroughfare];
            }
            if (placemark.subThoroughfare) {
                [addressString appendString:[NSString stringWithFormat:@" %@", placemark.subThoroughfare]];
            }
            if (placemark.locality && addressString.length > 0) {
                [addressString appendString:[NSString stringWithFormat:@", %@", placemark.locality]];
            } else if (placemark.locality) {
                [addressString appendString:placemark.locality];
            }
            if (placemark.administrativeArea && addressString.length > 0) {
                [addressString appendString:[NSString stringWithFormat:@", %@", placemark.administrativeArea]];
            } else if (placemark.administrativeArea) {
                [addressString appendString:placemark.administrativeArea];
            }
            
            NSString *finalAddress = addressString.length > 0 ? addressString : @"Alamat tidak ditemukan";
            
            if ([self.delegate respondsToSelector:@selector(geocodingServiceDidFindAddress:forLocation:)]) {
                [self.delegate geocodingServiceDidFindAddress:finalAddress forLocation:location];
            }
        }
    }];
}

@end

