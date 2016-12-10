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
#import <Crashlytics/Crashlytics.h>

#define kZoneViewControllerServerZoneUrl @"https://cis.hotdang.ca/cisproxy_getter.php?lat=%f&lon=%f&uid=%@"

@interface MapPickerViewController () <GMSAutocompleteViewControllerDelegate,UIWebViewDelegate> {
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

@property (strong, nonatomic) UIActivityIndicatorView *loadingView;
@property (strong, nonatomic) UIWebView *loadDataWebView;
@end

@implementation MapPickerViewController
static BOOL mapChangedFromUserInteraction = NO;

- (void)viewDidLoad {
    [super viewDidLoad];
    
    _loadDataWebView = [[UIWebView alloc] init];
    [_loadDataWebView setDelegate:self];
    
    [GMSServices provideAPIKey:@"AIzaSyB_e0V2CMKE9IbuHxEIhPU-b0v6jBoxlL0"];
    // Do any additional setup after loading the view, typically from a nib.
    [self makeDropShadowWithView:self.useThisAddressButton];
    [self makeDropShadowWithView:self.containerView];
    [self makeDropShadowWithView:self.locateMeButton];
    [self setupMap];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(mapViewWillClose:) name:@"MapViewClosing" object:nil];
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

-(void)downloadPolygonsForSeason:(kSeason)season {
    // summer? load insect. winter? load snowzones. Here are snow zones.
    
    NSURL *url = season == kSeasonWinter
    ?[NSURL URLWithString:@"https://data.winnipeg.ca/api/views/39ur-higg/rows.json?accessType=DOWNLOAD"]
    :[NSURL URLWithString:@"https://data.winnipeg.ca/api/views/yfpu-qu2t/rows.json?accessType=DOWNLOAD"];
    
    NSURLSession *session = [NSURLSession sharedSession];
    
    [[session dataTaskWithURL:url
            completionHandler:^(NSData *data,
                                NSURLResponse *response,
                                NSError *error) {
                
                NSString *jsonData = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
                NSMutableDictionary *returnedDict = [NSJSONSerialization JSONObjectWithData:[jsonData dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingAllowFragments error:&error];
                
                NSArray *zonePolys = returnedDict[@"data"];
                NSMutableArray *arrayStrings = [[NSMutableArray alloc] init];
                
                for (NSArray *zones in zonePolys) {
                    // always 9
                    NSInteger index = -1;
                    
                    // search for it... then count up from there.
                    for (NSString *string in zones) {
                        index++;
                        if (string != nil && [string isKindOfClass:NSString.class]) {
                            if ([string containsString:@"MULTIPOLYGON"]) {
                                break;
                            }
                        }
                    }
                    
                    NSString *zonePolyString = zones[index];
                    
                    NSString *zoneName = season == kSeasonWinter
                    ? zones[(index + 2 < zones.count ? index+2 : 0)]
                    : zones[index-1];
                    
                    [arrayStrings addObject:[NSString stringWithFormat:@"%@|%@", zoneName, zonePolyString]];
                }
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self drawSnowZoneWithArray:[NSArray arrayWithArray:arrayStrings]];
                });
            }] resume];
}

-(void)drawSnowZoneWithArray:(NSArray *)polygonArray {
    
    for (NSString *polygon_set in polygonArray) {
        NSArray *parts = [polygon_set componentsSeparatedByString:@"|"];
        
        // one of these parts has the polygons, one of these has the zone letter/number.
        // up to us to figure out which one.
        
        NSString *zoneLetter = nil;
        NSArray *coordinateArray = nil;
        
        NSString *testForPolyString = [parts firstObject];
        
        if ([testForPolyString rangeOfString:@"MULTIPOLYGON"].location != NSNotFound) {
            // if 0 has the polyons
            zoneLetter = [parts lastObject];
            coordinateArray = [[[parts[0] stringByReplacingOccurrencesOfString:@"MULTIPOLYGON (((" withString:@""] stringByReplacingOccurrencesOfString:@")))" withString:@""] componentsSeparatedByString:@", "];
        } else if ([[parts lastObject] rangeOfString:@"MULTIPOLYGON"].location != NSNotFound) {
            zoneLetter = [parts firstObject];
            coordinateArray = [[[parts[1] stringByReplacingOccurrencesOfString:@"MULTIPOLYGON (((" withString:@""] stringByReplacingOccurrencesOfString:@")))" withString:@""] componentsSeparatedByString:@", "];
        } else {
            continue;
            // neither had it.. for now, lets just not draw the map.
        }
        
        NSInteger pointCount = coordinateArray.count;
        
        CLLocationCoordinate2D pointsCoOrds[pointCount];
        
        for(int i = 0; i < pointCount; i++) {
            NSString *set = [coordinateArray objectAtIndex:i];
            NSArray *latLngArray = [set componentsSeparatedByString:@" "];
            NSString *lat = latLngArray[1];
            NSString *lng = latLngArray[0];
            
            pointsCoOrds[i] = CLLocationCoordinate2DMake([lat doubleValue], [lng doubleValue]);
        }
        
        MKPolygon *zonePolygon = [MKPolygon polygonWithCoordinates:pointsCoOrds count:pointCount];
        [zonePolygon setTitle:zoneLetter];
        [self.mapView addOverlay:zonePolygon];
    }
    
}
-(void)setupMap {
    [self.mapView setDelegate:self];
    [self downloadPolygonsForSeason:self.season];
    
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

-(MKOverlayRenderer *)mapView:(MKMapView *)mapView rendererForOverlay:(id<MKOverlay>)overlay {
    
    if ([overlay isKindOfClass:MKPolygon.class]) {
        MKPolygonRenderer *renderer = [[MKPolygonRenderer alloc] initWithOverlay:overlay];
        renderer.lineWidth = 4.0;
        renderer.strokeColor = self.season == kSeasonWinter
        ? [UIColor blueColor]
        : [UIColor colorWithRed:0 green:102 blue:0 alpha:1.0];
        renderer.fillColor = renderer.strokeColor;
        
        renderer.alpha = 0.2;

        return renderer;
    }
    return nil;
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
    
    CGFloat lat = lastCoordinates.latitude;
    CGFloat lng = lastCoordinates.longitude;
    
    NSString *urlToUse = [NSString stringWithFormat:@"https://cms00asa1.winnipeg.ca/AddressInfo.jsp?js=y&lat=%@&lon=%@", @(lat), @(lng)];
    
    if (!_loadingView) {
        _loadingView = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhite];
    }
    
    [_useThisAddressButton addSubview:_loadingView];
    
    CGRect loadingRect = CGRectMake(_useThisAddressButton.frame.size.width - 22 - 8, (_useThisAddressButton.frame.size.height / 2) - 11 , 22, 22);
    _loadingView.frame = loadingRect;
    
    [_loadingView startAnimating];
    [_loadingView setHidesWhenStopped:YES];
    
    [_loadDataWebView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:urlToUse]]];
    
    // TODO: show activity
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
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)enterAddressPressed:(id)sender {
    [Answers logCustomEventWithName:@"AddressSearchPressed" customAttributes:nil];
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

- (void)viewController:(GMSAutocompleteViewController *)viewController didFailAutocompleteWithError:(NSError *)error {
    [Answers logCustomEventWithName:@"AutoCompleteFailed" customAttributes:error.localizedDescription];
}

-(void)webViewDidFinishLoad:(UIWebView *)webView {
    
    NSString *html = [NSString stringWithFormat:@"<html><body>%@</body></html>", [webView stringByEvaluatingJavaScriptFromString:
                                                                                  @"document.body.innerHTML"]];
    if (html) {
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"https://cis.hotdang.ca/cisproxy_getter.dev.php"]];
        
        NSDictionary *params = @{@"prefetched_data": html};
        [request setValue:@"application/x-www-form-urlencoded" forHTTPHeaderField:@"Content-Type"];
        [request setHTTPMethod:@"POST"];
        
        [request setHTTPBody:[self httpBodyForParamsDictionary:params]];
        [[session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            
            NSString *jsonData = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
            
            NSMutableDictionary *returnedDict = [NSJSONSerialization JSONObjectWithData:[jsonData dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingAllowFragments error:&error];

            SnowZone *snowZone = [[SnowZone alloc] initWithJsonDictionary:returnedDict[@"zone"][0]];
            
            CLLocation *lastLocation = [[CLLocation alloc] initWithLatitude:lastCoordinates.latitude longitude:lastCoordinates.longitude];
            
            if (snowZone) {
                [self.delegate mapPickerDidPickZone:[snowZone copy] andLocation:lastLocation];
            } else {
                [self.delegate mapPickerDidPickZone:nil andLocation:lastLocation];
            }
            
            dispatch_async(dispatch_get_main_queue(), ^{
                if (_loadingView) {
                    [_loadingView startAnimating];
                }
                [self dismissViewControllerAnimated:YES completion:nil];
            });
            
        }] resume];
    }
}

// TODO: move this to a provider of some sort
- (NSData *)httpBodyForParamsDictionary:(NSDictionary *)paramDictionary {
    NSMutableArray *parameterArray = [NSMutableArray array];
    
    [paramDictionary enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSString *obj, BOOL *stop) {
        NSString *param = [NSString stringWithFormat:@"%@=%@", key, [self percentEscapeString:obj]];
        [parameterArray addObject:param];
    }];
    
    NSString *string = [parameterArray componentsJoinedByString:@"&"];
    
    return [string dataUsingEncoding:NSUTF8StringEncoding];
}

- (NSString *)percentEscapeString:(NSString *)string {
    NSString *result = CFBridgingRelease(CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
                                                                                 (CFStringRef)string,
                                                                                 (CFStringRef)@" ",
                                                                                 (CFStringRef)@":/?@!$&'()*+,;=",
                                                                                 kCFStringEncodingUTF8));
    return [result stringByReplacingOccurrencesOfString:@" " withString:@"+"];
}
@end
