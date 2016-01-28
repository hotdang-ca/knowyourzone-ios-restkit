//
//  MapPickerViewController.m
//
//  Created by James Perih on 2015-08-04.
//  Copyright (c) 2015 HotDang Interactive. All rights reserved.
//

#import "MapPickerViewController.h"
#import <MapKit/MapKit.h>
#import "SnowZone.h"
#import <GoogleMaps/GoogleMaps.h>

#define kZoneViewControllerServerZoneUrl @"https://cis.hotdang.ca/cisproxy_getter.php?lat=%f&lon=%f&uid=%@"

@interface MapPickerViewController () <GMSAutocompleteViewControllerDelegate> {
    SnowZone *lastSnowZone;
    CLLocationCoordinate2D lastCoordinates;
    CLLocationCoordinate2D _lastCenter;
}

@property (weak, nonatomic) IBOutlet MKMapView *mapView;
@property (weak, nonatomic) IBOutlet UIButton *useThisAddressButton;
@property (weak, nonatomic) IBOutlet UIView *containerView;
@property (weak, nonatomic) IBOutlet UIButton *locateMeButton;
@property (weak, nonatomic) IBOutlet UIButton *enterAddressButton;

@property (nonatomic) CLGeocoder *geocoder;

@end

@implementation MapPickerViewController
static BOOL mapChangedFromUserInteraction = NO;

- (void)viewDidLoad {
    [super viewDidLoad];
    [GMSServices provideAPIKey:@"AIzaSyB_e0V2CMKE9IbuHxEIhPU-b0v6jBoxlL0"];
    // Do any additional setup after loading the view, typically from a nib.
    [self makeDropShadowWithView:self.useThisAddressButton];
    [self makeDropShadowWithView:self.containerView];
    [self makeDropShadowWithView:self.locateMeButton];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(mapViewWillClose:) name:@"MapViewClosing" object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self localize];
    [self setupMap];
}

- (void)localize {
    [_useThisAddressButton setTitle:NSLocalizedString(@"Use This Address!", nil) forState:UIControlStateNormal];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)makeDropShadowWithView:(UIView *)view {
    view.layer.masksToBounds = NO;
    view.layer.shadowColor = [UIColor blackColor].CGColor;
    view.layer.shadowOffset = CGSizeMake(0.1f, 0.1f);
    view.layer.shadowRadius = 2.0f;
    view.layer.shadowOpacity = 0.9f;
}

-(void)setupMap {
    [self.mapView setDelegate:self];
    
    BOOL isValidCoordinates = CLLocationCoordinate2DIsValid(_initialCoordinates);
    
    if (_initialCoordinates.latitude == 0 || _initialCoordinates.longitude == 0) {
        isValidCoordinates = NO;
    }
    
    if (isValidCoordinates) {
        // showing them in the mapView
        NSLog(@"Valid coordinates passed in. Going to that location.");
        // does this call RegionDidChange?
        [_mapView setRegion:MKCoordinateRegionMakeWithDistance(_initialCoordinates, 250, 250) animated:YES];
        mapChangedFromUserInteraction = YES;
        [self mapView:_mapView regionDidChangeAnimated:YES];
    } else if (_initialAddress) {
        // TODO: if we have an initial address (or a typed address) find it's location and go to it.
        
    } else {
        // setting region to winnipeg
        NSLog(@"Start in WINNIPEG!");
        [_mapView setRegion:MKCoordinateRegionMakeWithDistance(CLLocationCoordinate2DMake(49.8994, -97.1392), 2000, 2000)];
        mapChangedFromUserInteraction = YES;
        [self mapView:_mapView regionDidChangeAnimated:YES];
    }
    
    [self.mapView setShowsPointsOfInterest:YES];
}

#pragma mark MapViewDelegate Methods
-(void)mapView:(MKMapView *)mapView didUpdateUserLocation:(MKUserLocation *)userLocation {
    NSLog(@"DID UPDATE USER LOCATION.");
}

- (BOOL)mapViewRegionDidChangeFromUserInteraction {
    UIView *view = self.mapView.subviews.firstObject;
    //  Look through gesture recognizers to determine whether this region change is from user interaction
    for(UIGestureRecognizer *recognizer in view.gestureRecognizers) {
        if(recognizer.state == UIGestureRecognizerStateBegan || recognizer.state == UIGestureRecognizerStateEnded) {
            return YES;
        }
    }
    
    return NO;
}

- (void)mapView:(MKMapView *)mapView regionWillChangeAnimated:(BOOL)animated {
    mapChangedFromUserInteraction = [self mapViewRegionDidChangeFromUserInteraction];
    
    if (mapChangedFromUserInteraction) {
        // user changed map region
        NSLog(@"Region will change.");
        [[NSNotificationCenter defaultCenter] postNotificationName:@"RegionWillChange" object:nil];
    }
}

- (void)geocodedLocationWithPlacemarks:(NSArray *)placemarks {
    if ([placemarks count] > 0) {
        CLPlacemark *placemark = [placemarks firstObject];

        // put the real address on the display first...
        NSDictionary *addressDictionary = placemark.addressDictionary;
        NSString *firstLine = [addressDictionary[@"FormattedAddressLines"] objectAtIndex:0];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"RegionDidChange" object:nil userInfo:@{@"newAddress": firstLine}];
        
        NSString *urlToUse = [[NSString alloc] initWithFormat:kZoneViewControllerServerZoneUrl, placemark.location.coordinate.latitude, placemark.location.coordinate.longitude, [[NSUserDefaults standardUserDefaults] objectForKey:@"uid"]];
        
        NSURLSession *session = [NSURLSession sharedSession];
        
        [[session dataTaskWithURL:[NSURL URLWithString:urlToUse] completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            
                    
            NSString *jsonData = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
            
            NSMutableDictionary *returnedDict = [NSJSONSerialization JSONObjectWithData:[jsonData dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingAllowFragments error:&error];
            
            NSArray *zones = [returnedDict objectForKey:@"zone"];
            
            if ([zones count] == 0 || [[zones firstObject]count] == 0) {
                lastSnowZone = nil;
                // empty
                // return
                return;
            }
            
            NSDictionary *zoneDictionary = [[returnedDict objectForKey:@"zone"] firstObject];
            
            SnowZone *snowZone = [[SnowZone alloc] initWithJsonDictionary:zoneDictionary];
            
            if (!lastSnowZone) {
                lastSnowZone = [[SnowZone alloc] init];
            }
            
            lastSnowZone = snowZone;
            
            dispatch_async(dispatch_get_main_queue(), ^{
                
                NSDictionary *addressDictionary = placemark.addressDictionary;
                
                NSString *firstLine = [addressDictionary[@"FormattedAddressLines"] objectAtIndex:0];
                
                [[NSNotificationCenter defaultCenter] postNotificationName:@"RegionDidChange" object:nil userInfo:@{@"newAddress": firstLine, @"snowZone": snowZone.snowZone}];
            });
        }] resume];
    }
}

- (void)mapView:(MKMapView *)mapView regionDidChangeAnimated:(BOOL)animated {
    if (mapChangedFromUserInteraction) {
        // user changed map region
        if (mapView.region.center.latitude == _lastCenter.latitude && mapView.region.center.longitude == _lastCenter.longitude) {
            return;
        }
        
        _lastCenter = mapView.region.center;
        NSLog(@"Region did change.");
        
        if (! self.geocoder) {
            self.geocoder = [[CLGeocoder alloc] init];
        }
        
        CLLocation *droppedPinLocation = [[CLLocation alloc] initWithLatitude:mapView.region.center.latitude longitude:mapView.region.center.longitude];

        lastCoordinates = droppedPinLocation.coordinate;
        
        [self getSnapshot];
        
        [self.geocoder reverseGeocodeLocation:droppedPinLocation completionHandler:^(NSArray *placemarks, NSError *error) {
            // TODO: handle error
            if (!error) {
                [self geocodedLocationWithPlacemarks:placemarks];
            }
        }];
    }
}

- (void)getSnapshot {
    return;
    // TODO: this is a nifty map snapshot thinger. We don't need this yet.
    
    MKCoordinateRegion mapRegion;
    mapRegion.center = self.mapView.userLocation.coordinate;
    mapRegion.span.latitudeDelta = 0.002;
    mapRegion.span.longitudeDelta = 0.002;
    
    MKMapSnapshotOptions *options = [[MKMapSnapshotOptions alloc] init];
    options.region = self.mapView.region;
    options.size = CGSizeMake(self.mapView.frame.size.width, 250.0f);
    options.scale = [[UIScreen mainScreen] scale];
    
    MKMapSnapshotter *snapshotter = [[MKMapSnapshotter alloc] initWithOptions:options];
    [snapshotter startWithCompletionHandler:^(MKMapSnapshot *snapshot, NSError *error) {
        if (error) {
            NSLog(@"[Error] %@", error);
            return;
        }
        UIImage *image = snapshot.image;
        // need to put in a PIN...
        UIGraphicsBeginImageContextWithOptions(image.size, NO, 0.0f);

        [image drawInRect:CGRectMake(0
                                     , 0
                                     , image.size.width
                                     , image.size.height)];
        
        UIImage *pin = [UIImage imageNamed:@"number_1"];
        [pin drawInRect:CGRectMake((image.size.width / 2) - (pin.size.width / 2)
                                   , (image.size.height / 2) - (pin.size.height / 2)
                                   , pin.size.width
                                   , pin.size.height)];
        
        UIImage *resultImage = UIGraphicsGetImageFromCurrentImageContext();
        image = nil;
        pin = nil;
        UIGraphicsEndImageContext();
    }];
}

- (IBAction)useAddressPressed:(id)sender {
    CLLocation *lastLocation = [[CLLocation alloc] initWithLatitude:lastCoordinates.latitude longitude:lastCoordinates.longitude];
    
    if (lastSnowZone) {

        [self.delegate mapPickerDidPickZone:[lastSnowZone copy] andLocation:lastLocation];
    } else {
        [self.delegate mapPickerDidPickZone:nil andLocation:lastLocation];
    }
    
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)locateMePressed:(id)sender {
    MKCoordinateRegion region;
    MKCoordinateSpan span;
    
    span.latitudeDelta = 0.1;
    span.longitudeDelta = 0.1;

    CLLocationCoordinate2D location = _mapView.userLocation.coordinate;

    region.span = span;
    region.center = location;
    
    [_mapView setRegion:region animated:TRUE];
    [_mapView regionThatFits:region];

    mapChangedFromUserInteraction = YES;
    [self mapView:_mapView regionDidChangeAnimated:YES];
}

-(void)mapViewWillClose:(NSNotification *)notification {
    [self dismissViewControllerAnimated:YES completion:^{
        //
    }];
}

- (IBAction)enterAddressPressed:(id)sender {
    GMSAutocompleteViewController *acViewController = [[GMSAutocompleteViewController alloc] init];
    acViewController.delegate = self;
    GMSCoordinateBounds *bounds = [[GMSCoordinateBounds alloc] initWithCoordinate:CLLocationCoordinate2DMake(49.990084, -97.319641) coordinate:CLLocationCoordinate2DMake(49.781264, -96.940613)];
    acViewController.autocompleteBounds = bounds;
    
    [self presentViewController:acViewController animated:YES completion:nil];
}

#pragma mark - Google Places Autocomplete Delegate methods
- (void)viewController:(GMSAutocompleteViewController *)viewController didAutocompleteWithPlace:(GMSPlace *)place {
    [self dismissViewControllerAnimated:YES completion:nil];
    
    // Do something with the selected place.
    double latitude = place.coordinate.latitude;
    double longitude = place.coordinate.longitude;

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.75 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        
    [_mapView setRegion:MKCoordinateRegionMakeWithDistance(CLLocationCoordinate2DMake(latitude, longitude), 250, 250) animated:YES];
        mapChangedFromUserInteraction = YES;
        [self mapView:_mapView regionDidChangeAnimated:YES];
    });
}

- (void)viewController:(GMSAutocompleteViewController *)viewController didAutocompleteWithError:(NSError *)error {
    [self dismissViewControllerAnimated:YES completion:nil];
    // TODO: handle the error.
    NSLog(@"Error: %@", [error description]);
}

// User canceled the operation.
- (void)wasCancelled:(GMSAutocompleteViewController *)viewController {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
