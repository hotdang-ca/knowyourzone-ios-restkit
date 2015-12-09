//
//  ViewController.m
//  KnowYourZone
//
//  Created by James Perih on 2015-02-19.
//  Copyright (c) 2015 Hot Dang Interactive. All rights reserved.
//

#import "LocationController.h"
#import "ZoneViewController.h"
#import <Answers.h>
#import "SnowZone.h"

#define kZoneViewControllerServerBanUrl @"http://direct.hotdang.ca/comps/cis/snowzone_in_effect.php"
#define kZoneViewControllerServerZoneUrl @"http://direct.hotdang.ca/comps/cis/cisproxy_getter.php?lat=%4.8f&lon=%4.8f&uid=%@"

#define kZoneViewControllerShareText @"I found my Winnipeg Snow Zone Letter: %@.\nI used the KnowYourZone App. \nFor More info, visit http://cis.hotdang.ca/"

#define kZoneViewControllerNoZoneDetectedText @"You cannot share your zone, because you haven't successfully detected one yet. Try hitting 'refresh' or 'refine'.\nNote: Snow Zones are only allocated to residential addresses in Winnipeg, Manitoba."


@interface ZoneViewController () {
    CLLocationCoordinate2D _lastCoordinates;
    BOOL nextZoneIsLocationBased;
}
@property (weak, nonatomic) IBOutlet UIButton *detectNowButton;
@property (weak, nonatomic) IBOutlet UIButton *pickFromMapButton;

@property (weak, nonatomic) IBOutlet UIView *containingView;
@property BOOL displayingFront;
@property (weak, nonatomic) IBOutlet UIView *frontPanelView;
@property (weak, nonatomic) IBOutlet UIScrollView *rearPanelScrollView;

/// Near Address
@property (weak, nonatomic) IBOutlet UILabel *nearAddressLabel;
@property (weak, nonatomic) IBOutlet UILabel *electoralWardLabel;
@property (weak, nonatomic) IBOutlet UILabel *snowZoneLabel;
@property (weak, nonatomic) IBOutlet UILabel *garbageDayLabel;
@property (weak, nonatomic) IBOutlet UILabel *pickupLocationLabel;
@property (weak, nonatomic) IBOutlet UILabel *councellorNameLabel;
@property (weak, nonatomic) IBOutlet UIButton *councellorPhoneButton;
@property (weak, nonatomic) IBOutlet UIButton *councellorUrlButton;

@property (weak, nonatomic) IBOutlet UILabel *electoralWardListLabel;
@property (weak, nonatomic) IBOutlet UILabel *zoningCodeLabel;
@property (weak, nonatomic) IBOutlet UILabel *parkingZoneLabel;

@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *loadingRemoteDataIndicator;

@property (weak, nonatomic) IBOutlet UIButton *detailsButton;
@property (weak, nonatomic) IBOutlet UIButton *refineButton;

@property (weak, nonatomic) IBOutlet UILabel *currentBanLabel;

@end

@implementation ZoneViewController

NSString * const kZoneViewControllerDisclaimerText = @"The detected \"Snow Zone\" is based on geographic location data provided by your cellular device, and is only as accurate as that data provides. To properly determine your zone, you may need to Detect again, or confirm your address.";

- (UIStatusBarStyle) preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}


#pragma mark - Application Lifecycle
- (void)viewDidLoad {
    [super viewDidLoad];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(postLocation:) name:@"LOCATION_FOUND" object:nil];
    
    _lastCoordinates = [self restoreCoordinatesFromPrefs];
    [_refineButton setHidden:YES];
    [_detailsButton setHidden:YES];

    self.displayingFront = YES;
    
    [self findMyZonefromDisk:YES];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [Answers logCustomEventWithName:@"ZoneScreenAppeared" customAttributes:nil];
    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"MapPickerSegue"]) {
        MapPickerViewController *mapPicker = (MapPickerViewController *)segue.destinationViewController;
        
        mapPicker.initialCoordinates = _lastCoordinates;
        
        mapPicker.delegate = self;
    }
}

#pragma mark - Data Save/Load
- (void) saveCoordinatesToPrefs:(CLLocationCoordinate2D) coordinates {
    if (CLLocationCoordinate2DIsValid(coordinates)) {
        [[NSUserDefaults standardUserDefaults] setDouble:coordinates.latitude forKey:@"lastLat"];
        [[NSUserDefaults standardUserDefaults] setDouble:coordinates.longitude forKey:@"lastLng"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (CLLocationCoordinate2D) restoreCoordinatesFromPrefs {
    double lat = [[NSUserDefaults standardUserDefaults] doubleForKey:@"lastLat"];
    double lng = [[NSUserDefaults standardUserDefaults] doubleForKey:@"lastLng"];
    
    if (lat == 0 || lng == 0) {
        _detectNowButton.hidden = NO;
        _pickFromMapButton.hidden = NO;
        [self showDisclaimer];
    } else {
        _detectNowButton.hidden = YES;
        _pickFromMapButton.hidden = YES;
    }
    
    CLLocationCoordinate2D coordinates = CLLocationCoordinate2DMake(lat, lng);
    return coordinates;
}

- (void)findMyZonefromDisk:(BOOL)fromDisk {
    // do some cool animation
    [UIView animateWithDuration:1.0
                          delay:0.0
                        options:UIViewAnimationOptionTransitionCrossDissolve
                     animations:^{
                         _loadingRemoteDataIndicator.hidden = NO;
                         [_loadingRemoteDataIndicator startAnimating];
                     } completion:^(BOOL finished) {
                     }];
    
    SnowZone *snowZone;
    if (fromDisk) {
        snowZone = [SnowZone retrieve];
    }
    // i can probably also just manually get ban text
    
    if (!snowZone) {
        [[LocationController sharedManager] invokeLocationServices];
    } else {
        [self setLabelsWithSnowZone:snowZone];
    }
}

- (void)makeSnowZoneFromJsonDictionary:(NSDictionary *)jsonDictionary {
    // reset loading UI
    // set button titles.
    if (jsonDictionary.count < 1) {
        [self setNoZoneFound];
        return;
    }
    
    SnowZone *snowZone = [[SnowZone alloc] initWithJsonDictionary:jsonDictionary];
    snowZone.isLocationBased = nextZoneIsLocationBased;
    
    [self addSnowZoneToCollection:snowZone];
    [snowZone persistCollection:@[snowZone]];
    [self setLabelsWithSnowZone:snowZone];
    
    nextZoneIsLocationBased = NO;
}

-(void)addSnowZoneToCollection:(SnowZone *)zone {
    if (!_snowZones) {
        _snowZones = [[NSMutableArray alloc] initWithArray:@[]];
    }

    // TODO: add a segment for the number of zones we have.
    // BUT... we only add the zone if it's non-location-based.
    // If it is based on location, replace the location zone.
    // We SHOULD always have the location zone at position 0,
    // but that's not a hard-fast rule.
    NSLog(@"%@ zones in storage.", @(_snowZones.count));
    
    SnowZone *lastSnowZone = _snowZones.lastObject;
    if ([zone.snowZone isEqualToString:lastSnowZone.snowZone] &&
        [zone.nearAddress isEqualToString:lastSnowZone.nearAddress]) {
        NSLog(@"Already has this one.");
        return;
    }
    
    [_snowZones addObject:zone];
    NSLog(@"%@ zones now in collection.", @(_snowZones.count));
    
}

#pragma mark - User Interface Actions
- (IBAction)findMyZoneAgain:(id)sender {
    [Answers logCustomEventWithName:@"TriedAgainTapped" customAttributes:nil];
    
    // hide what needs to be hidden, show what needs to be shown, and act as though the main button was hidden.
    [self findMyZonefromDisk:NO];
}

- (IBAction)councellorPhonePressed:(id)sender {
    // phone
    [Answers logCustomEventWithName:@"councellorPhonePressed" customAttributes:nil];
    
    UIButton *pressed = (UIButton *)sender;
    
    NSString *listingPhoneNumber = [pressed.titleLabel.text stringByReplacingOccurrencesOfString:@"-" withString:@""];
    
    NSString *phoneCallNum = [NSString stringWithFormat:@"tel://+1%@",listingPhoneNumber];
    
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:phoneCallNum]];
}

- (IBAction)councellorUrlPressed:(id)sender {
    // url
    [Answers logCustomEventWithName:@"CouncellorUrlPressed" customAttributes:nil];
    
    UIButton *pressed = (UIButton *)sender;
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:pressed.titleLabel.text]];
}
- (IBAction)infoButtonPressed:(id)sender {
    [Answers logCustomEventWithName:@"InfoButtonPressed" customAttributes:nil];
    [self showDisclaimer];
}

- (IBAction)mapPickerPressed:(id)sender {
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
    MapPickerViewController *mapPicker = [storyboard instantiateViewControllerWithIdentifier:@"MapPickerViewController"];
    mapPicker.delegate = self;
    [self.tabBarController presentViewController:mapPicker animated:YES completion:nil];
}

- (IBAction)backButtonPressed:(id)sender {
    [self flip];
}

- (IBAction)shareButtonPressed:(id)sender {
    NSString *stringResource = [NSString stringWithFormat:kZoneViewControllerShareText, _snowZoneLabel.text];
    
    if (_snowZoneLabel.text.length > 0 && ![_snowZoneLabel.text isEqualToString:@"N/A"]) {
        UIActivityViewController *activityViewController =
        [[UIActivityViewController alloc] initWithActivityItems:@[stringResource]applicationActivities:nil];
        
        [self presentViewController:activityViewController animated:YES completion:^{}];
    } else {
        [self showNoZoneCannotShareMessage];
    }
    
}

- (IBAction)refineButtonPressed:(id)sender {
    // already has a segue
}

- (IBAction)detailsButtonPressed:(id)sender {
    [self flip];
}

- (IBAction)refreshPressed:(id)sender {
    [self findMyZoneAgain:sender];
}



#pragma mark - Displaying things
- (void)setLabelsWithSnowZone:(SnowZone *)snowZone {
    [_loadingRemoteDataIndicator stopAnimating];
    
    // hide all of them after the first time we try to set a snow zone
    if (! snowZone.electoralWard) {
        [_detailsButton setHidden:YES];
        
    } else {
        [_detailsButton setHidden:NO];
        [_refineButton setHidden:NO];
    }
    
    if (snowZone.councillorName) {
        _detectNowButton.hidden = YES;
        _pickFromMapButton.hidden = YES;
    } else {
        _detectNowButton.hidden = NO;
        _pickFromMapButton.hidden = NO;
    }
    
    
    _snowZoneLabel.text = snowZone.snowZone;
    CGFloat fontSize = snowZone.snowZone.length > 10 ? 14.0f : 120.0f;
    [_snowZoneLabel setFont:[UIFont fontWithName:_snowZoneLabel.font.fontName size:fontSize]];
    
    if (snowZone.nearAddress.length == 0) {
        _nearAddressLabel.text = @" ";
    } else {
        _nearAddressLabel.text = snowZone.nearAddress;
    }
    
    _electoralWardLabel.text = snowZone.electoralWard;
    _garbageDayLabel.text = snowZone.wasteCollectionDay;
    _pickupLocationLabel.text = snowZone.wasteCollectionLocation;
    _councellorNameLabel.text = snowZone.councillorName;
    
    [_councellorPhoneButton setTitle:snowZone.councillorPhone forState:UIControlStateNormal];
    [_councellorUrlButton setTitle:snowZone.councillorUrl forState:UIControlStateNormal];
    
    _electoralWardListLabel.text = snowZone.electoralWard;
    
    // sometimes this doesn't work.
    if (snowZone.zoningCode && snowZone.zoningDesc) {
        _zoningCodeLabel.text = [NSString stringWithFormat:@"%@\n%@", snowZone.zoningCode, snowZone.zoningDesc];
        _zoningCodeLabel.hidden = NO;
    } else {
        _zoningCodeLabel.text = @"Unspecified";
        _zoningCodeLabel.hidden = YES;
    }
    
    _parkingZoneLabel.text = snowZone.parkingZone;
    
    [self getBansWithUrl:kZoneViewControllerServerBanUrl];
}

- (void)setCurrentBanText:(NSString *)banText {
    if (! banText) {
        self.currentBanLabel.text = @"No current bans reported at this time.";
    }
    
    NSMutableParagraphStyle *style =  [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
    style.alignment = NSTextAlignmentCenter;
    style.firstLineHeadIndent = 6.0f;
    style.headIndent = 6.0f;
    style.tailIndent = -6.0f;
    
    NSAttributedString *attrText = [[NSAttributedString alloc] initWithString:banText attributes:@{ NSParagraphStyleAttributeName : style}];
    
    self.currentBanLabel.attributedText = attrText;
}

- (void) setNoZoneFound {
    _snowZoneLabel.text = @"N/A";
    _nearAddressLabel.text = @"Unknown";
    _electoralWardLabel.text = @"You don't seem to be anywhere where a snowzone exists";
    
    CGFloat fontSize = 120.0f;
    [_snowZoneLabel setFont:[UIFont fontWithName:_snowZoneLabel.font.fontName size:fontSize]];
    
    _detectNowButton.hidden = YES;
    _pickFromMapButton.hidden = YES;
    
    [_loadingRemoteDataIndicator stopAnimating];
    [_refineButton setHidden:NO];
    [_detailsButton setHidden:YES];
}

#pragma mark - View Actions
- (void)flip {
    [UIView transitionWithView:self.containingView
                      duration:0.75
                       options:(_displayingFront ? UIViewAnimationOptionTransitionFlipFromRight :
                                UIViewAnimationOptionTransitionFlipFromLeft)
                    animations: ^{
                        if(_displayingFront) {
                            self.frontPanelView.hidden = true;
                            self.rearPanelScrollView.hidden = false;
                        }
                        else {
                            self.frontPanelView.hidden = false;
                            self.rearPanelScrollView.hidden = true;
                        }
                    }
     
                    completion:^(BOOL finished) {
                        if (finished) {
                            _displayingFront = !_displayingFront;
                        }
                    }];
}

#pragma mark - Networking
- (void)postData:(NSString*)url {
    [Answers logCustomEventWithName:@"SentLocationToServer" customAttributes:@{@"url": url}];
    
    NSURLSession *session = [NSURLSession sharedSession];
    
    [[session dataTaskWithURL:[NSURL URLWithString:url]
            completionHandler:^(NSData *data,
                                NSURLResponse *response,
                                NSError *error) {
                
                NSString *jsonData = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
                
                NSMutableDictionary *returnedDict = [NSJSONSerialization JSONObjectWithData:[jsonData dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingAllowFragments error:&error];
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self makeSnowZoneFromJsonDictionary:[[returnedDict objectForKey:@"zone"] firstObject]];
                });
            }] resume];
}

- (void)getBansWithUrl:(NSString *)url {
    NSURLSession *session = [NSURLSession sharedSession];
    
    [[session dataTaskWithURL:[NSURL URLWithString:url]
            completionHandler:^(NSData *data,
                                NSURLResponse *response,
                                NSError *error) {
                
                NSString *jsonData = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
                
                NSMutableDictionary *returnedDict = [NSJSONSerialization JSONObjectWithData:[jsonData dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingAllowFragments error:&error];
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self setCurrentBanText:[returnedDict objectForKey:@"currentBan"]];
                });
            }] resume];
}

- (void)postLocation:(NSNotification *)notification {
    // type
    NSDictionary *userInfo = notification.userInfo;
    double lat = [userInfo[@"lat"] doubleValue];
    double lng = [userInfo[@"lng"] doubleValue];
    
    _lastCoordinates = CLLocationCoordinate2DMake(lat, lng);
    [self saveCoordinatesToPrefs:_lastCoordinates];
    
    NSString *urlToUse = [[NSString alloc] initWithFormat:kZoneViewControllerServerZoneUrl, _lastCoordinates.latitude, _lastCoordinates.longitude, [[NSUserDefaults standardUserDefaults] objectForKey:@"uid"]];
    nextZoneIsLocationBased = YES;
    [self postData:urlToUse];
}

#pragma mark - MapPickerDelegate
-(void)mapPickerDidPickZone:(SnowZone *)zone andLocation:(CLLocation *)location {
    
    _lastCoordinates = location.coordinate;
    [self saveCoordinatesToPrefs:_lastCoordinates];
    
    if (!zone) {
        [self setNoZoneFound];
        return;
    }
    
    zone.isLocationBased = NO;
    [self addSnowZoneToCollection:zone];
    
    [zone persistCollection:@[zone]];
    [self setLabelsWithSnowZone:zone];
}

#pragma mark - Alerts
- (void)showNoZoneCannotShareMessage {
    if ([UIAlertController class]) {
        UIAlertController *disclaimerAlert = [UIAlertController alertControllerWithTitle:@"No Zone Detected" message:kZoneViewControllerNoZoneDetectedText preferredStyle:UIAlertControllerStyleAlert];
        [disclaimerAlert addAction:[UIAlertAction actionWithTitle:@"Got it!" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [disclaimerAlert dismissViewControllerAnimated:YES completion:nil];
        }]];
        [self presentViewController:disclaimerAlert animated:YES completion:nil];
    } else {
        UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"No Zone Detected" message:kZoneViewControllerNoZoneDetectedText delegate:self cancelButtonTitle:@"Got it!" otherButtonTitles: nil];
        [alertView show];
    }
}
- (void)showDisclaimer {
    if ([UIAlertController class]) {
        UIAlertController *disclaimerAlert = [UIAlertController alertControllerWithTitle:@"Disclaimer" message:kZoneViewControllerDisclaimerText preferredStyle:UIAlertControllerStyleAlert];
        [disclaimerAlert addAction:[UIAlertAction actionWithTitle:@"Got it!" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [disclaimerAlert dismissViewControllerAnimated:YES completion:nil];
        }]];
        [self presentViewController:disclaimerAlert animated:YES completion:nil];
    } else {
        UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Disclaimer" message:kZoneViewControllerDisclaimerText delegate:self cancelButtonTitle:@"Got it!" otherButtonTitles: nil];
        [alertView show];
    }
}
@end
