//
// MapViewController.m
// Map Kit
//
// Created by Anonym on 06.11.25.
//

#import "MapViewController.h"
#import "../../Services/Location/LocationManager.h"
#import "../../Services/Geocoding/GeocodingService.h"
#import <CoreLocation/CoreLocation.h>

@interface MapViewController () <MKMapViewDelegate, LocationManagerDelegate, GeocodingServiceDelegate, UISearchBarDelegate>

@property (strong, nonatomic) MKMapView *mapView;
@property (strong, nonatomic) UIButton *currentLocationButton;
@property (strong, nonatomic) UIButton *mapTypeButton;
@property (strong, nonatomic) UIButton *clearAnnotationsButton;
@property (strong, nonatomic) UIButton *searchButton;
@property (strong, nonatomic) UILabel *statusLabel;
@property (strong, nonatomic) UISearchBar *searchBar;
@property (strong, nonatomic) LocationManager *locationManager;
@property (strong, nonatomic) GeocodingService *geocodingService;
@property (strong, nonatomic) MKUserLocation *userLocation;
@property (strong, nonatomic) NSMutableArray<id<MKAnnotation>> *annotations;
@property (strong, nonatomic) MKPointAnnotation *selectedAnnotation;
@property (nonatomic) MKMapType currentMapType;
@property (nonatomic) BOOL isSearchBarVisible;
@property (nonatomic) BOOL shouldAutoCenterOnLocation;

@end

@implementation MapViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    self.title = @"Map";
    
    self.currentMapType = MKMapTypeStandard;
    self.locationManager = [LocationManager sharedManager];
    self.locationManager.delegate = self;
    self.geocodingService = [GeocodingService sharedService];
    self.geocodingService.delegate = self;
    self.annotations = [[NSMutableArray alloc] init];
    self.isSearchBarVisible = NO;
    self.shouldAutoCenterOnLocation = YES; // Auto-center hanya saat pertama kali
    
    [self setupMapView];
    [self setupControls];
    [self setupConstraints];
    [self setupGestures];
    
    // Request permission dengan delay kecil untuk memastikan view sudah fully loaded
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.locationManager requestLocationPermission];
    });
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    // Pastikan permission request dipanggil setelah view fully appeared
    CLAuthorizationStatus status = self.locationManager.authorizationStatus;
    if (status == kCLAuthorizationStatusNotDetermined) {
        [self.locationManager requestLocationPermission];
    } else if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) {
        [self.locationManager startUpdatingLocation];
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.locationManager stopUpdatingLocation];
}

#pragma mark - Setup

- (void)setupMapView {
    self.mapView = [[MKMapView alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    self.mapView.translatesAutoresizingMaskIntoConstraints = NO;
    self.mapView.delegate = self;
    self.mapView.mapType = MKMapTypeStandard;
    self.mapView.showsUserLocation = YES;
    self.mapView.userTrackingMode = MKUserTrackingModeNone;
    
    [self.view addSubview:self.mapView];
}

- (void)setupGestures {
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(mapViewTapped:)];
    [self.mapView addGestureRecognizer:tapGesture];
}

- (void)setupControls {
    // Current Location Button
    self.currentLocationButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.currentLocationButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.currentLocationButton setImage:[UIImage systemImageNamed:@"location.fill"] forState:UIControlStateNormal];
    self.currentLocationButton.backgroundColor = [UIColor systemBackgroundColor];
    self.currentLocationButton.layer.cornerRadius = 25.0;
    self.currentLocationButton.layer.shadowColor = [UIColor blackColor].CGColor;
    self.currentLocationButton.layer.shadowOffset = CGSizeMake(0, 2);
    self.currentLocationButton.layer.shadowOpacity = 0.3;
    self.currentLocationButton.layer.shadowRadius = 4.0;
    [self.currentLocationButton addTarget:self action:@selector(currentLocationButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.currentLocationButton];
    
    // Map Type Button
    self.mapTypeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.mapTypeButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.mapTypeButton setImage:[UIImage systemImageNamed:@"map"] forState:UIControlStateNormal];
    self.mapTypeButton.backgroundColor = [UIColor systemBackgroundColor];
    self.mapTypeButton.layer.cornerRadius = 25.0;
    self.mapTypeButton.layer.shadowColor = [UIColor blackColor].CGColor;
    self.mapTypeButton.layer.shadowOffset = CGSizeMake(0, 2);
    self.mapTypeButton.layer.shadowOpacity = 0.3;
    self.mapTypeButton.layer.shadowRadius = 4.0;
    [self.mapTypeButton addTarget:self action:@selector(mapTypeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.mapTypeButton];
    
    // Search Button
    self.searchButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.searchButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.searchButton setImage:[UIImage systemImageNamed:@"magnifyingglass"] forState:UIControlStateNormal];
    self.searchButton.backgroundColor = [UIColor systemBackgroundColor];
    self.searchButton.layer.cornerRadius = 25.0;
    self.searchButton.layer.shadowColor = [UIColor blackColor].CGColor;
    self.searchButton.layer.shadowOffset = CGSizeMake(0, 2);
    self.searchButton.layer.shadowOpacity = 0.3;
    self.searchButton.layer.shadowRadius = 4.0;
    [self.searchButton addTarget:self action:@selector(searchButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.searchButton];
    
    // Clear Annotations Button
    self.clearAnnotationsButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.clearAnnotationsButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.clearAnnotationsButton setImage:[UIImage systemImageNamed:@"trash"] forState:UIControlStateNormal];
    self.clearAnnotationsButton.backgroundColor = [UIColor systemBackgroundColor];
    self.clearAnnotationsButton.layer.cornerRadius = 25.0;
    self.clearAnnotationsButton.layer.shadowColor = [UIColor blackColor].CGColor;
    self.clearAnnotationsButton.layer.shadowOffset = CGSizeMake(0, 2);
    self.clearAnnotationsButton.layer.shadowOpacity = 0.3;
    self.clearAnnotationsButton.layer.shadowRadius = 4.0;
    self.clearAnnotationsButton.alpha = 0.0;
    [self.clearAnnotationsButton addTarget:self action:@selector(clearAnnotationsButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.clearAnnotationsButton];
    
    // Search Bar
    self.searchBar = [[UISearchBar alloc] init];
    self.searchBar.translatesAutoresizingMaskIntoConstraints = NO;
    self.searchBar.delegate = self;
    self.searchBar.placeholder = @"Cari lokasi...";
    self.searchBar.searchBarStyle = UISearchBarStyleProminent;
    self.searchBar.showsCancelButton = YES;
    self.searchBar.backgroundColor = [UIColor systemBackgroundColor];
    self.searchBar.barTintColor = [UIColor systemBackgroundColor];
    // Set background untuk visibility yang lebih baik
    if (@available(iOS 13.0, *)) {
        self.searchBar.searchTextField.backgroundColor = [UIColor secondarySystemBackgroundColor];
    } else {
        // Fallback untuk iOS versi lama
        self.searchBar.backgroundImage = [[UIImage alloc] init];
        self.searchBar.backgroundColor = [UIColor colorWithWhite:0.95 alpha:1.0];
    }
    self.searchBar.alpha = 0.0;
    self.searchBar.hidden = YES;
    [self.view addSubview:self.searchBar];
    
    // Status Label
    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.text = @"Memuat lokasi...";
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.textColor = [UIColor secondaryLabelColor];
    self.statusLabel.font = [UIFont systemFontOfSize:14];
    self.statusLabel.backgroundColor = [UIColor systemBackgroundColor];
    self.statusLabel.layer.cornerRadius = 8.0;
    self.statusLabel.layer.masksToBounds = YES;
    self.statusLabel.alpha = 0.0;
    [self.view addSubview:self.statusLabel];
}

- (void)setupConstraints {
    UILayoutGuide *safeArea = self.view.safeAreaLayoutGuide;
    
    [NSLayoutConstraint activateConstraints:@[
        // Map View
        [self.mapView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.mapView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.mapView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.mapView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        
        // Current Location Button
        [self.currentLocationButton.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-20],
        [self.currentLocationButton.bottomAnchor constraintEqualToAnchor:safeArea.bottomAnchor constant:-100],
        [self.currentLocationButton.widthAnchor constraintEqualToConstant:50],
        [self.currentLocationButton.heightAnchor constraintEqualToConstant:50],
        
        // Map Type Button
        [self.mapTypeButton.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-20],
        [self.mapTypeButton.bottomAnchor constraintEqualToAnchor:self.currentLocationButton.topAnchor constant:-15],
        [self.mapTypeButton.widthAnchor constraintEqualToConstant:50],
        [self.mapTypeButton.heightAnchor constraintEqualToConstant:50],
        
        // Search Button
        [self.searchButton.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-20],
        [self.searchButton.bottomAnchor constraintEqualToAnchor:self.mapTypeButton.topAnchor constant:-15],
        [self.searchButton.widthAnchor constraintEqualToConstant:50],
        [self.searchButton.heightAnchor constraintEqualToConstant:50],
        
        // Clear Annotations Button
        [self.clearAnnotationsButton.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-20],
        [self.clearAnnotationsButton.bottomAnchor constraintEqualToAnchor:self.searchButton.topAnchor constant:-15],
        [self.clearAnnotationsButton.widthAnchor constraintEqualToConstant:50],
        [self.clearAnnotationsButton.heightAnchor constraintEqualToConstant:50],
        
        // Search Bar
        [self.searchBar.topAnchor constraintEqualToAnchor:safeArea.topAnchor constant:10],
        [self.searchBar.leadingAnchor constraintEqualToAnchor:safeArea.leadingAnchor constant:10],
        [self.searchBar.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-10],
        [self.searchBar.heightAnchor constraintEqualToConstant:44],
        
        // Status Label
        [self.statusLabel.topAnchor constraintEqualToAnchor:safeArea.topAnchor constant:20],
        [self.statusLabel.centerXAnchor constraintEqualToAnchor:safeArea.centerXAnchor],
        [self.statusLabel.widthAnchor constraintGreaterThanOrEqualToConstant:200],
        [self.statusLabel.heightAnchor constraintEqualToConstant:40]
    ]];
}

#pragma mark - Actions

- (void)currentLocationButtonTapped:(UIButton *)sender {
    if (self.userLocation) {
        // Aktifkan kembali auto-center saat user secara eksplisit meminta current location
        self.shouldAutoCenterOnLocation = YES;
        
        MKCoordinateRegion region = MKCoordinateRegionMakeWithDistance(
            self.userLocation.coordinate,
            1000,
            1000
        );
        [self.mapView setRegion:region animated:YES];
        [self showStatusMessage:@"Menampilkan lokasi saat ini" duration:2.0];
    } else {
        [self.locationManager startUpdatingLocation];
        [self showStatusMessage:@"Mencari lokasi..." duration:2.0];
    }
}

- (void)mapTypeButtonTapped:(UIButton *)sender {
    switch (self.currentMapType) {
        case MKMapTypeStandard:
            self.currentMapType = MKMapTypeSatellite;
            self.mapView.mapType = MKMapTypeSatellite;
            [self.mapTypeButton setImage:[UIImage systemImageNamed:@"globe"] forState:UIControlStateNormal];
            [self showStatusMessage:@"Mode: Satelit" duration:1.5];
            break;
        case MKMapTypeSatellite:
            self.currentMapType = MKMapTypeHybrid;
            self.mapView.mapType = MKMapTypeHybrid;
            [self.mapTypeButton setImage:[UIImage systemImageNamed:@"map.fill"] forState:UIControlStateNormal];
            [self showStatusMessage:@"Mode: Hybrid" duration:1.5];
            break;
        case MKMapTypeHybrid:
            self.currentMapType = MKMapTypeStandard;
            self.mapView.mapType = MKMapTypeStandard;
            [self.mapTypeButton setImage:[UIImage systemImageNamed:@"map"] forState:UIControlStateNormal];
            [self showStatusMessage:@"Mode: Standar" duration:1.5];
            break;
        default:
            self.currentMapType = MKMapTypeStandard;
            self.mapView.mapType = MKMapTypeStandard;
            break;
    }
}

- (void)searchButtonTapped:(UIButton *)sender {
    self.isSearchBarVisible = !self.isSearchBarVisible;
    
    if (self.isSearchBarVisible) {
        self.searchBar.hidden = NO;
        [UIView animateWithDuration:0.3 animations:^{
            self.searchBar.alpha = 1.0;
        }];
        [self.searchBar becomeFirstResponder];
    } else {
        [self.searchBar resignFirstResponder];
        [UIView animateWithDuration:0.3 animations:^{
            self.searchBar.alpha = 0.0;
        } completion:^(BOOL finished) {
            self.searchBar.hidden = YES;
        }];
    }
}

- (void)clearAnnotationsButtonTapped:(UIButton *)sender {
    [self.mapView removeAnnotations:self.annotations];
    [self.annotations removeAllObjects];
    
    [UIView animateWithDuration:0.3 animations:^{
        self.clearAnnotationsButton.alpha = 0.0;
    }];
    
    [self showStatusMessage:@"Semua pin dihapus" duration:2.0];
}

- (void)mapViewTapped:(UITapGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateEnded) {
        CGPoint touchPoint = [gesture locationInView:self.mapView];
        CLLocationCoordinate2D coordinate = [self.mapView convertPoint:touchPoint toCoordinateFromView:self.mapView];
        
        // Tambahkan annotation pada titik yang di-tap
        [self addAnnotationAtCoordinate:coordinate];
        
        // Reverse geocode untuk mendapatkan alamat
        CLLocation *location = [[CLLocation alloc] initWithLatitude:coordinate.latitude longitude:coordinate.longitude];
        [self.geocodingService reverseGeocodeLocation:location completionHandler:^(NSArray<CLPlacemark *> *placemarks, NSError *error) {
            if (!error && placemarks.count > 0) {
                CLPlacemark *placemark = placemarks.firstObject;
                NSString *address = [self formatAddressFromPlacemark:placemark];
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (self.selectedAnnotation) {
                        self.selectedAnnotation.title = address;
                        self.selectedAnnotation.subtitle = [NSString stringWithFormat:@"%.6f, %.6f", coordinate.latitude, coordinate.longitude];
                    }
                });
            }
        }];
    }
}

- (void)addAnnotationAtCoordinate:(CLLocationCoordinate2D)coordinate {
    // Hapus annotation sebelumnya jika ada
    if (self.selectedAnnotation) {
        [self.mapView removeAnnotation:self.selectedAnnotation];
        [self.annotations removeObject:self.selectedAnnotation];
    }
    
    // Buat annotation baru
    MKPointAnnotation *annotation = [[MKPointAnnotation alloc] init];
    annotation.coordinate = coordinate;
    annotation.title = @"Lokasi dipilih";
    annotation.subtitle = [NSString stringWithFormat:@"%.6f, %.6f", coordinate.latitude, coordinate.longitude];
    
    self.selectedAnnotation = annotation;
    [self.annotations addObject:annotation];
    [self.mapView addAnnotation:annotation];
    
    // Tampilkan clear button jika ada annotations
    if (self.annotations.count > 0) {
        [UIView animateWithDuration:0.3 animations:^{
            self.clearAnnotationsButton.alpha = 1.0;
        }];
    }
    
    // Matikan auto-center setelah user melakukan interaksi
    self.shouldAutoCenterOnLocation = NO;
    
    // Center map pada annotation
    MKCoordinateRegion region = MKCoordinateRegionMakeWithDistance(coordinate, 500, 500);
    [self.mapView setRegion:region animated:YES];
}

#pragma mark - Helper Methods

- (void)showStatusMessage:(NSString *)message duration:(NSTimeInterval)duration {
    self.statusLabel.text = message;
    
    [UIView animateWithDuration:0.3 animations:^{
        self.statusLabel.alpha = 1.0;
    } completion:^(BOOL finished) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(duration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [UIView animateWithDuration:0.3 animations:^{
                self.statusLabel.alpha = 0.0;
            }];
        });
    }];
}

- (void)centerMapOnLocation:(CLLocation *)location {
    if (location) {
        MKCoordinateRegion region = MKCoordinateRegionMakeWithDistance(
            location.coordinate,
            1000,
            1000
        );
        [self.mapView setRegion:region animated:YES];
    }
}

#pragma mark - LocationManagerDelegate

- (void)locationManagerDidUpdateLocation:(CLLocation *)location {
    dispatch_async(dispatch_get_main_queue(), ^{
        // Hanya center jika auto-center masih enabled (belum ada interaksi user)
        if (self.shouldAutoCenterOnLocation) {
            [self centerMapOnLocation:location];
            [self showStatusMessage:@"Lokasi diperbarui" duration:2.0];
        }
    });
}

- (void)locationManagerDidFailWithError:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSString *errorMessage = @"Gagal mendapatkan lokasi";
        if (error.localizedDescription) {
            errorMessage = [NSString stringWithFormat:@"%@: %@", errorMessage, error.localizedDescription];
        }
        [self showStatusMessage:errorMessage duration:3.0];
    });
}

- (void)locationManagerDidChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    dispatch_async(dispatch_get_main_queue(), ^{
        switch (status) {
            case kCLAuthorizationStatusNotDetermined:
                [self showStatusMessage:@"Meminta izin lokasi..." duration:2.0];
                break;
            case kCLAuthorizationStatusDenied:
            case kCLAuthorizationStatusRestricted:
                [self showStatusMessage:@"Izin lokasi ditolak. Aktifkan di Pengaturan" duration:4.0];
                break;
            case kCLAuthorizationStatusAuthorizedWhenInUse:
            case kCLAuthorizationStatusAuthorizedAlways:
                [self.locationManager startUpdatingLocation];
                [self showStatusMessage:@"Izin lokasi diberikan" duration:2.0];
                break;
            default:
                break;
        }
    });
}

#pragma mark - MKMapViewDelegate

- (void)mapView:(MKMapView *)mapView didUpdateUserLocation:(MKUserLocation *)userLocation {
    self.userLocation = userLocation;
    
    // Hanya auto-center jika flag enabled dan user location belum terlihat
    // Jangan auto-center jika user sudah melakukan interaksi (pin, search, dll)
    if (self.shouldAutoCenterOnLocation && !self.mapView.userLocationVisible) {
        [self centerMapOnLocation:userLocation.location];
    }
}

- (void)mapView:(MKMapView *)mapView didFailToLocateUserWithError:(NSError *)error {
    [self showStatusMessage:@"Gagal menemukan lokasi pengguna" duration:3.0];
}

- (void)mapView:(MKMapView *)mapView regionDidChangeAnimated:(BOOL)animated {
    // Optional: Handle region changes
}

- (MKAnnotationView *)mapView:(MKMapView *)mapView viewForAnnotation:(id<MKAnnotation>)annotation {
    // Jangan custom user location annotation
    if ([annotation isKindOfClass:[MKUserLocation class]]) {
        return nil;
    }
    
    static NSString *identifier = @"CustomAnnotation";
    MKPinAnnotationView *pinView = (MKPinAnnotationView *)[mapView dequeueReusableAnnotationViewWithIdentifier:identifier];
    
    if (!pinView) {
        pinView = [[MKPinAnnotationView alloc] initWithAnnotation:annotation reuseIdentifier:identifier];
        pinView.canShowCallout = YES;
        pinView.animatesDrop = YES;
        pinView.pinTintColor = [UIColor systemRedColor];
        
        // Tambahkan button di callout
        UIButton *rightButton = [UIButton buttonWithType:UIButtonTypeDetailDisclosure];
        pinView.rightCalloutAccessoryView = rightButton;
    } else {
        pinView.annotation = annotation;
    }
    
    return pinView;
}

- (void)mapView:(MKMapView *)mapView annotationView:(MKAnnotationView *)view calloutAccessoryControlTapped:(UIControl *)control {
    if ([view.annotation isKindOfClass:[MKPointAnnotation class]]) {
        MKPointAnnotation *annotation = (MKPointAnnotation *)view.annotation;
        NSString *message = [NSString stringWithFormat:@"Koordinat: %@\n%@", annotation.subtitle, annotation.title];
        
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Informasi Lokasi"
                                                                         message:message
                                                                  preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil];
        [alert addAction:okAction];
        
        [self presentViewController:alert animated:YES completion:nil];
    }
}

#pragma mark - UISearchBarDelegate

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    NSString *searchText = searchBar.text;
    if (searchText.length > 0) {
        [searchBar resignFirstResponder];
        [self showStatusMessage:@"Mencari lokasi..." duration:2.0];
        
        [self.geocodingService geocodeAddressString:searchText completionHandler:^(NSArray<CLPlacemark *> *placemarks, NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (error) {
                    [self showStatusMessage:@"Lokasi tidak ditemukan" duration:2.0];
                } else if (placemarks.count > 0) {
                    CLPlacemark *placemark = placemarks.firstObject;
                    CLLocation *location = placemark.location;
                    
                    if (location) {
                        // Matikan auto-center setelah user melakukan search
                        self.shouldAutoCenterOnLocation = NO;
                        
                        // Tambahkan annotation pada lokasi yang ditemukan
                        [self addAnnotationAtCoordinate:location.coordinate];
                        
                        // Update annotation dengan informasi lengkap
                        if (self.selectedAnnotation) {
                            NSString *address = [self formatAddressFromPlacemark:placemark];
                            self.selectedAnnotation.title = address;
                            self.selectedAnnotation.subtitle = searchText;
                        }
                        
                        // Center map pada lokasi
                        [self centerMapOnLocation:location];
                        [self showStatusMessage:@"Lokasi ditemukan" duration:2.0];
                    }
                }
            });
        }];
    }
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
    self.isSearchBarVisible = NO;
    [UIView animateWithDuration:0.3 animations:^{
        self.searchBar.alpha = 0.0;
    } completion:^(BOOL finished) {
        self.searchBar.hidden = YES;
    }];
}

#pragma mark - GeocodingServiceDelegate

- (void)geocodingServiceDidFindLocation:(CLLocation *)location forAddress:(NSString *)address {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self addAnnotationAtCoordinate:location.coordinate];
        [self centerMapOnLocation:location];
    });
}

- (void)geocodingServiceDidFindAddress:(NSString *)address forLocation:(CLLocation *)location {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.selectedAnnotation) {
            self.selectedAnnotation.title = address;
        }
    });
}

- (void)geocodingServiceDidFailWithError:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showStatusMessage:@"Gagal mendapatkan informasi lokasi" duration:3.0];
    });
}

#pragma mark - Helper Methods

- (NSString *)formatAddressFromPlacemark:(CLPlacemark *)placemark {
    NSMutableString *address = [[NSMutableString alloc] init];
    
    if (placemark.thoroughfare) {
        [address appendString:placemark.thoroughfare];
    }
    if (placemark.subThoroughfare) {
        [address appendString:[NSString stringWithFormat:@" %@", placemark.subThoroughfare]];
    }
    if (placemark.locality) {
        if (address.length > 0) {
            [address appendString:[NSString stringWithFormat:@", %@", placemark.locality]];
        } else {
            [address appendString:placemark.locality];
        }
    }
    if (placemark.administrativeArea) {
        if (address.length > 0) {
            [address appendString:[NSString stringWithFormat:@", %@", placemark.administrativeArea]];
        } else {
            [address appendString:placemark.administrativeArea];
        }
    }
    if (placemark.country) {
        if (address.length > 0) {
            [address appendString:[NSString stringWithFormat:@", %@", placemark.country]];
        } else {
            [address appendString:placemark.country];
        }
    }
    
    return address.length > 0 ? address : @"Alamat tidak tersedia";
}

@end

