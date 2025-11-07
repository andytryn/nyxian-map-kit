# Map Kit - iOS MapKit Implementation

A native iOS application that demonstrates complete MapKit functionality including interactive maps, location services, geocoding, and map annotations. Built with Objective-C and UIKit, deployed using the Nyxian toolchain.

## Overview

This app provides a comprehensive MapKit implementation that handles interactive maps, user location tracking, geocoding services, and map annotations. Users can search for locations, add custom pins on the map, switch between different map types, and view detailed location information.

The map system includes:

- **Interactive Maps** - Display maps with multiple map types (Standard, Satellite, Hybrid)
- **Location Services** - Request and handle location permissions, track user location
- **Geocoding** - Convert addresses to coordinates (forward geocoding) and coordinates to addresses (reverse geocoding)
- **Map Annotations** - Add custom pins on the map with tap gestures
- **Location Search** - Search for locations by address and display on map

## Requirements

- iOS 17.0 or later
- Apple Developer Account (free or paid)
- Nyxian IDE installed on your iOS device
- Certificate for signing the app
- Location services enabled on device
- Network connection for geocoding services

## Features

- Display interactive maps with multiple map types (Standard, Satellite, Hybrid)
- Request location permissions with user-friendly permission dialog
- Track and display user's current location on map
- Search for locations by address using search bar
- Add custom pins on map by tapping anywhere on the map
- View detailed location information with coordinates and address
- Switch between map types with smooth transitions
- Auto-center to user location on first launch
- Custom annotation views with callout support
- Clear all annotations with single button
- Real-time location updates
- Auto Layout constraints for responsive design
- Safe area handling for all iOS device sizes
- Light and dark mode support using system colors

## Project Structure

```
.
├── AppDelegate.h                        # Application delegate header (UIApplicationDelegate)
├── AppDelegate.m                        # Application delegate implementation (window setup, navigation controller)
├── Main.m                               # Application entry point
├── Config/
│   ├── Project.plist                    # Project configuration (bundle ID, version, frameworks, linker flags, location permissions)
│   └── Editor.plist                     # Editor settings
├── Controllers/
│   └── Map/
│       ├── MapViewController.h          # Map view controller header
│       └── MapViewController.m          # Map view controller implementation (map UI, annotations, search)
├── Services/
│   ├── Location/
│   │   ├── LocationManager.h            # Location manager header (singleton)
│   │   └── LocationManager.m            # Location manager implementation (permission, location tracking)
│   └── Geocoding/
│       ├── GeocodingService.h           # Geocoding service header (singleton)
│       └── GeocodingService.m            # Geocoding service implementation (forward/reverse geocoding)
├── Info.plist                           # App configuration (location permission descriptions)
└── Resources/                            # App resources (currently empty)
```

## Frameworks

- **Foundation** - Basic Objective-C classes and utilities (NSString, NSArray, NSDictionary, NSDate)
- **UIKit** - User interface components (UIViewController, UIButton, UILabel, UISearchBar, UINavigationController)
- **MapKit** - Map framework (MKMapView, MKAnnotation, MKPointAnnotation, MKPinAnnotationView, MKUserLocation, MKCoordinateRegion, MKMapType)
- **CoreLocation** - Location services framework (CLLocationManager, CLLocation, CLGeocoder, CLPlacemark, CLAuthorizationStatus)

## Deployment

This project uses [Nyxian](https://github.com/ProjectNyxian/Nyxian) for deployment. Nyxian is an iOS IDE that allows you to develop, compile, and run native iOS apps directly on unjailbroken iOS devices.

### Setup Instructions

1. Sign Nyxian using your Apple Developer certificate
2. Install Nyxian on your iOS device
3. Import the same certificate used for signing Nyxian
4. Open this project in Nyxian
5. Build and run the app

### Location Permission Setup

Location permission descriptions are already configured in Project.plist LDEBundleInfo dictionary:

- `NSLocationWhenInUseUsageDescription` - Description for when-in-use location permission
- `NSLocationAlwaysAndWhenInUseUsageDescription` - Description for always location permission

The app will automatically request location permissions when first launched.

## Usage

1. Launch the app to see the interactive map interface
2. Grant location permission when prompted to enable location services
3. Tap the location button (bottom right) to center map on your current location
4. Tap the map type button to switch between Standard, Satellite, and Hybrid map types
5. Tap the search button to open search bar and search for locations by address
6. Tap anywhere on the map to add a pin annotation at that location
7. Tap on a pin to view callout with location information
8. Tap the info button in callout to see detailed location information
9. Tap the clear button to remove all annotations from the map

## Technical Details

- **Language**: Objective-C
- **Memory Management**: ARC (Automatic Reference Counting)
- **Architecture**: MVC (Model-View-Controller)
- **Location System**: CLLocationManager with CLLocationManagerDelegate
- **Geocoding System**: CLGeocoder for forward and reverse geocoding
- **Map System**: MKMapView with MKMapViewDelegate
- **Bundle Identifier**: `com.example.mapkit`
- **Minimum iOS Version**: 17.0
- **Map Types**: Standard, Satellite, Hybrid
- **Location Accuracy**: Best accuracy with 10 meter distance filter

## Map Features

### Interactive Maps

- Multiple map types: Standard (road map), Satellite (satellite imagery), Hybrid (satellite with road labels)
- Smooth map type switching with visual feedback
- Zoom and pan gestures for map navigation
- Auto-center to user location on first launch
- Manual center to location with button tap

### Location Services

- Automatic location permission request on app launch
- Real-time location tracking with best accuracy
- User location display on map with blue dot
- Location update handling with delegate pattern
- Authorization status monitoring and handling

### Geocoding Services

- Forward geocoding: Convert address strings to coordinates
- Reverse geocoding: Convert coordinates to address strings
- Detailed placemark information (thoroughfare, locality, administrative area, country)
- Error handling for geocoding failures
- Network-based geocoding using CLGeocoder

### Map Annotations

- Custom pin annotations with red color and drop animation
- Tap gesture to add annotations anywhere on map
- Callout support with title and subtitle
- Detail button in callout for additional information
- Multiple annotation support with management
- Clear all annotations functionality

### Location Search

- Search bar interface for location search
- Address-based location search with geocoding
- Automatic pin placement on search results
- Map centering on found locations
- Search result display with address information

## Location Manager

The `LocationManager` singleton provides:

- `sharedManager` - Get shared location manager instance
- `requestLocationPermission` - Request location permissions from user
- `startUpdatingLocation` - Start receiving location updates
- `stopUpdatingLocation` - Stop receiving location updates
- `isLocationServicesEnabled` - Check if location services are enabled
- `authorizationStatus` - Get current location authorization status
- `currentLocation` - Get last known location

## Geocoding Service

The `GeocodingService` singleton provides:

- `sharedService` - Get shared geocoding service instance
- `geocodeAddressString:completionHandler:` - Convert address to coordinates (forward geocoding)
- `reverseGeocodeLocation:completionHandler:` - Convert coordinates to address (reverse geocoding)

## MapViewController Features

The `MapViewController` implements:

- `MKMapViewDelegate` - Handle map events and annotation interactions
- `LocationManagerDelegate` - Handle location updates and permission changes
- `GeocodingServiceDelegate` - Handle geocoding results
- `UISearchBarDelegate` - Handle search bar interactions
- Map type switching with visual feedback
- Annotation management with tap gestures
- Auto-center control to prevent unwanted map movements
- Status message display for user feedback

## Notes

- Location permission descriptions must be added to Project.plist LDEBundleInfo dictionary for permission dialog to appear
- MapKit and CoreLocation frameworks must be linked in Project.plist LDELinkerFlags
- Location services require network connection for initial location fix
- Geocoding services require network connection and may have rate limits
- Map auto-centers to user location only on first launch, then respects user interactions
- Search bar uses UISearchBarStyleProminent for better visibility
- All annotations are cleared when clear button is tapped
- Custom annotation views use MKPinAnnotationView with red color and drop animation
- Map respects safe area insets for notch and status bar compatibility
- The app supports both light and dark mode using system dynamic colors
