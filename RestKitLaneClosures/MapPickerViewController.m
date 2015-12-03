//
//  MapPickerViewController.m
//
//  Created by James Perih on 2015-08-04.
//  Copyright (c) 2015 HotDang Interactive. All rights reserved.
//

#import "MapPickerViewController.h"
#import <MapKit/MapKit.h>
#import <CoreLocation/CoreLocation.h>
#import "SnowZone.h"

#define kZoneViewControllerServerZoneUrl @"http://direct.hotdang.ca/comps/cis/cisproxy_getter.php?lat=%f&lon=%f&uid=%@"

@interface MapPickerViewController () {
    SnowZone *lastSnowZone;
    CLLocationCoordinate2D lastCoordinates;
}

@property (weak, nonatomic) IBOutlet MKMapView *mapView;
@property (weak, nonatomic) IBOutlet UIButton *useThisAddressButton;
@property (weak, nonatomic) IBOutlet UIView *containerView;
@property (weak, nonatomic) IBOutlet UIButton *locateMeButton;
@property (nonatomic) CLLocationManager *locationManager;
@property (nonatomic) CLGeocoder *geocoder;

@end

@implementation MapPickerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self makeDropShadowWithView:self.useThisAddressButton];
    [self makeDropShadowWithView:self.containerView];
    [self makeDropShadowWithView:self.locateMeButton];
    
    [self setupMap];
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
    
    if (isValidCoordinates) {
        // showing them in the mapView
        [_mapView setRegion:MKCoordinateRegionMakeWithDistance(_initialCoordinates, 250, 250) animated:YES];
    } else if (_initialAddress) {

    } else {
        // setting region to winnipeg
        NSLog(@"Start in WINNIPEG!");
        [_mapView setRegion:MKCoordinateRegionMakeWithDistance(CLLocationCoordinate2DMake(49.8994, -97.1392), 250, 250)];
    }
    
    [self requestLocation];
    [self.mapView setShowsPointsOfInterest:YES];
}

- (void)requestLocation {
    self.locationManager = [[CLLocationManager alloc] init];
    self.locationManager.delegate = self;
    [self.locationManager requestWhenInUseAuthorization];
}

-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (status == kCLAuthorizationStatusAuthorizedWhenInUse) {
        self.locationManager.desiredAccuracy = kCLLocationAccuracyBest;
        self.locationManager.distanceFilter = kCLLocationAccuracyKilometer;;
        
        // getting user coordinates
        CLLocation *location = [_locationManager location];
        CLLocationCoordinate2D  coordinate = [location coordinate];
        
        // showing them in the mapView
        _mapView.region = MKCoordinateRegionMakeWithDistance(coordinate, 250, 250);
        
        [self.locationManager startUpdatingLocation];
    }
}

-(void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations {
    [self.locationManager stopUpdatingLocation];
}

#pragma mark MapViewDelegate Methods
-(void)mapView:(MKMapView *)mapView didUpdateUserLocation:(MKUserLocation *)userLocation {
    
//    [self.mapView setRegion:mapRegion animated:YES];
}

- (BOOL)mapViewRegionDidChangeFromUserInteraction
{
    UIView *view = self.mapView.subviews.firstObject;
    //  Look through gesture recognizers to determine whether this region change is from user interaction
    for(UIGestureRecognizer *recognizer in view.gestureRecognizers) {
        if(recognizer.state == UIGestureRecognizerStateBegan || recognizer.state == UIGestureRecognizerStateEnded) {
            return YES;
        }
    }
    
    return NO;
}

static BOOL mapChangedFromUserInteraction = NO;

- (void)mapView:(MKMapView *)mapView regionWillChangeAnimated:(BOOL)animated
{
    mapChangedFromUserInteraction = [self mapViewRegionDidChangeFromUserInteraction];
    
    if (mapChangedFromUserInteraction) {
        // user changed map region
        NSLog(@"Region will change.");
        [[NSNotificationCenter defaultCenter] postNotificationName:@"RegionWillChange" object:nil];
    }
}

- (void)mapView:(MKMapView *)mapView regionDidChangeAnimated:(BOOL)animated
{
    if (mapChangedFromUserInteraction) {
        // user changed map region
        NSLog(@"Region did change.");
        
        if (! self.geocoder) {
            self.geocoder = [[CLGeocoder alloc] init];
        }
        CLLocation *droppedPinLocation = [[CLLocation alloc] initWithLatitude:mapView.region.center.latitude longitude:mapView.region.center.longitude];

        lastCoordinates = droppedPinLocation.coordinate;
        
        [self getSnapshot];
        
        [self.geocoder reverseGeocodeLocation:droppedPinLocation completionHandler:^(NSArray *placemarks, NSError *error) {
            if ([placemarks count] > 0) {
                
                NSString *urlToUse = [[NSString alloc] initWithFormat:kZoneViewControllerServerZoneUrl, droppedPinLocation.coordinate.latitude, droppedPinLocation.coordinate.longitude, [[NSUserDefaults standardUserDefaults] objectForKey:@"uid"]];
                
                NSURLSession *session = [NSURLSession sharedSession];
                
                [[session dataTaskWithURL:[NSURL URLWithString:urlToUse]
                        completionHandler:^(NSData *data,
                                            NSURLResponse *response,
                                            NSError *error) {
                            
                            NSString *jsonData = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
                            
                            NSLog(@"JSON Data: %@", jsonData);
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

                                NSDictionary *addressDictionary = [placemarks[0] addressDictionary];
                                NSString *firstLine = [addressDictionary[@"FormattedAddressLines"] objectAtIndex:0];

                                [[NSNotificationCenter defaultCenter] postNotificationName:@"RegionDidChange" object:nil userInfo:@{@"newAddress": firstLine, @"snowZone": snowZone.snowZone}];
                            });
                        }] resume];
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
    
    span.latitudeDelta=0.1;
    span.longitudeDelta=0.1;

    CLLocationCoordinate2D location = _mapView.userLocation.coordinate;

    region.span = span;
    region.center = location;
    
    [_mapView setRegion:region animated:TRUE];
    [_mapView regionThatFits:region];
}

@end
