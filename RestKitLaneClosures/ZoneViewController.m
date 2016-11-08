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
#import "FavoritesDataSource.h"

#define kZoneViewControllerServerBanUrl @"https://cis.hotdang.ca/snowzone_in_effect.php"
#define kZoneViewControllerServerZoneUrl @"https://cis.hotdang.ca/cisproxy_getter.php?lat=%4.8f&lon=%4.8f&uid=%@"

#define kZoneViewControllerShareText @"I found my Winnipeg %@ Zone Letter: %@.\nI used the KnowYourZone App. \nFor More info, visit https://cis.hotdang.ca/"

#define kZoneViewControllerNoZoneDetectedText @"You cannot share your zone, because you haven't successfully detected one yet. Try hitting 'refresh' or 'refine'.\nNote: Zones are only allocated to addresses in Winnipeg, Manitoba."

@interface ZoneViewController () <UIWebViewDelegate> {
    CLLocationCoordinate2D _lastCoordinates;
    kSeason currentSeason;
}

@property (weak, nonatomic) IBOutlet UIButton *detectNowButton;
@property (weak, nonatomic) IBOutlet UIButton *pickFromMapButton;
@property (weak, nonatomic) IBOutlet UIButton *plowScheduleButton;
@property (strong, nonatomic) NSString *plowScheduleAlertText;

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

@property (weak, nonatomic) IBOutlet UITextView *currentBanTextView;
@property (weak, nonatomic) IBOutlet UILabel *currentBanLabel;

@property (weak, nonatomic) IBOutlet UIImageView *winterImageView;
@property (weak, nonatomic) IBOutlet UIImageView *summerImageView;
@property (weak, nonatomic) IBOutlet UIImageView *backgroundImageView;
@property (weak, nonatomic) IBOutlet UILabel *yourZoneIsPrompt;

@property (strong, nonatomic) UIWebView *cityWebView;
@end

@implementation ZoneViewController


NSString * const kZoneViewControllerDisclaimerText = @"The detected \"Zone\" is based on geographic location data provided by your cellular device, and is only as accurate as that data provides. To properly determine your zone, you may need to Detect again, or confirm your address.";

- (UIStatusBarStyle) preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // get season from prefs
    _cityWebView = [[UIWebView alloc] init];
    
    currentSeason = [[NSUserDefaults standardUserDefaults] integerForKey:@"season"];
    
    _lastCoordinates = [self restoreCoordinatesFromPrefs];

    [_refineButton setHidden:YES];
    [_detailsButton setHidden:YES];
    _currentBanTextView.userInteractionEnabled = YES;
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(postLocation:) name:@"LOCATION_FOUND" object:nil];
    self.displayingFront = YES;
    
    [self findMyZonefromDisk:YES];
    
    UITapGestureRecognizer *summerTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(switchToSummerTapped:)];
    [_summerImageView addGestureRecognizer:summerTapGesture];
    
    UITapGestureRecognizer *winterTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(switchToWinterTapped:)];
    [_winterImageView addGestureRecognizer:winterTapGesture];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    if (currentSeason == kSeasonWinter) {
        [self switchToWinterAnimated:NO];
    } else {
        [self switchToSummerAnimated:NO];
    }
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        [self checkForPreferredSeason];
    });
}

- (void)checkForPreferredSeason {
    // find the current date; snow routes in effect dec 1 - mar 1; during that time, we should prefer winter; otherwise prefer summer.
    // if we are in the opposite season, ask to change.
    // let's also just do this once per cold session
    if (floor(NSFoundationVersionNumber) < NSFoundationVersionNumber_iOS_8_0) {
        return;
    }
    
    NSDate *today = [NSDate date];
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSInteger monthInteger = [calendar component:NSCalendarUnitMonth fromDate:today];
    BOOL isWinter = (monthInteger >= 12 || monthInteger <= 2);
    
    if (isWinter && currentSeason == kSeasonSummer) {
        // offer to switch to winter.. or maybe we just will :p
        [self switchToWinterTapped:self];
    } else if (!isWinter && currentSeason == kSeasonWinter) {
        // offer to switch to summer
        [self switchToSummerTapped:self];
    } else {
        return; // and do nothing
    }
    
    [[[UIAlertView alloc] initWithTitle:@"Season Switched" message:[NSString stringWithFormat:@"Hey, the current season is %@, so we just thought to switch you to the right view.\nYou can switch between seasons with the top-left and top-right buttons", currentSeason == kSeasonWinter ? @"winter" : @"summer" ] delegate:nil cancelButtonTitle:@"Alright" otherButtonTitles:nil] show];
    
}

- (void)switchToSummerAnimated:(BOOL)animated {
    
    [[NSUserDefaults standardUserDefaults] setInteger:currentSeason forKey:@"season"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    if (!animated) {
        _yourZoneIsPrompt.textColor = [UIColor blackColor];
        _snowZoneLabel.textColor = [UIColor blackColor];
        _nearAddressLabel.textColor = [UIColor blackColor];
        _electoralWardLabel.textColor = [UIColor blackColor];
        
        [self findMyZonefromDisk:YES];
        
        _backgroundImageView.image = [UIImage imageNamed:@"green"];
        return;
    }
    
    [UIView animateWithDuration:1.0 delay:0.0 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        _backgroundImageView.alpha = 0.0;
    } completion:^(BOOL finished) {
        if (finished) {
            [self findMyZonefromDisk:YES];
            
            _yourZoneIsPrompt.textColor = [UIColor blackColor];
            _snowZoneLabel.textColor = [UIColor blackColor];
            _nearAddressLabel.textColor = [UIColor blackColor];
            _electoralWardLabel.textColor = [UIColor blackColor];
            

            _backgroundImageView.image = [UIImage imageNamed:@"green"];
            [UIView animateWithDuration:1.0 delay:0.0 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
                _backgroundImageView.alpha = 1.0;
            } completion:^(BOOL finished) {
                //
            }];
        }
    }];
}

- (void)switchToWinterAnimated:(BOOL)animated {
    
    [[NSUserDefaults standardUserDefaults] setInteger:currentSeason forKey:@"season"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    if (!animated) {
        
        _yourZoneIsPrompt.textColor = [UIColor whiteColor];
        _snowZoneLabel.textColor = [UIColor whiteColor];
        _nearAddressLabel.textColor = [UIColor whiteColor];
        _electoralWardLabel.textColor = [UIColor whiteColor];
        
        [self findMyZonefromDisk:YES];
        _backgroundImageView.image = [UIImage imageNamed:@"bg"];
        
        return;
    }
    
    [UIView animateWithDuration:1.0 delay:0.0 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        _backgroundImageView.alpha = 0.0;
    } completion:^(BOOL finished) {
        if (finished) {
            
            [self findMyZonefromDisk:YES];
            _backgroundImageView.image = [UIImage imageNamed:@"bg"];
            
            _yourZoneIsPrompt.textColor = [UIColor whiteColor];
            _snowZoneLabel.textColor = [UIColor whiteColor];
            _nearAddressLabel.textColor = [UIColor whiteColor];
            _electoralWardLabel.textColor = [UIColor whiteColor];
            
            [UIView animateWithDuration:1.0 delay:0.0 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
                _backgroundImageView.alpha = 1.0;
            } completion:^(BOOL finished) {
                //
            }];
        }
    }];
}
- (void)switchToSummerTapped:(id)sender {
    [Answers logCustomEventWithName:@"SwitchToSummerTapped" customAttributes:nil];
    currentSeason = kSeasonSummer;
    
    [[NSUserDefaults standardUserDefaults] setInteger:currentSeason forKey:@"season"];
    [self switchToSummerAnimated:YES];
}

- (void)switchToWinterTapped:(id)sender {
    [Answers logCustomEventWithName:@"SwitchToWinterTapped" customAttributes:nil];
    NSLog(@"WINTER!");
    currentSeason = kSeasonWinter;
    [[NSUserDefaults standardUserDefaults] setInteger:currentSeason forKey:@"season"];
    [self switchToWinterAnimated:YES];
}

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

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [Answers logCustomEventWithName:@"ZoneScreenAppeared" customAttributes:nil];

}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)findMyZoneAgain:(id)sender {
    [Answers logCustomEventWithName:@"TriedAgainTapped" customAttributes:nil];

    // hide what needs to be hidden, show what needs to be shown, and act as though the main button was hidden.
    [self findMyZonefromDisk:NO];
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

- (void)getBansWithUrl:(NSString *)url {
    NSURLSession *session = [NSURLSession sharedSession];
    
    [[session dataTaskWithURL:[NSURL URLWithString:url]
            completionHandler:^(NSData *data,
                                NSURLResponse *response,
                                NSError *error) {
                
                NSString *jsonData = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
                
                NSLog(@"JSON Data: %@", jsonData);
                NSMutableDictionary *returnedDict = [NSJSONSerialization JSONObjectWithData:[jsonData dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingAllowFragments error:&error];
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self setCurrentBanText:[returnedDict objectForKey:@"currentBan"]];
                });
            }] resume];
}

- (void)setCurrentBanText:(NSString *)banText {
    if (! banText) {
        banText = @"No current bans reported at this time.";
    }
//
//    NSMutableParagraphStyle *style =  [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
//    style.alignment = NSTextAlignmentCenter;
//    style.firstLineHeadIndent = 6.0f;
//    style.headIndent = 6.0f;
//    style.tailIndent = -6.0f;
//    
//    NSAttributedString *attrText = [[NSAttributedString alloc] initWithString:banText attributes:@{ NSParagraphStyleAttributeName : style}];
//    
    self.currentBanTextView.text = banText;
}

- (void)postPrefetchedZoneDataWithHtml:(NSString *)html {
    // we have html data, let's send to the server for rendering
    NSURLSession *session = [NSURLSession sharedSession];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"https://cis.hotdang.ca/cisproxy_getter.dev.php?lat=%@&lon=%@&uid=%@", [[NSUserDefaults standardUserDefaults] objectForKey:@"uid"], @(_lastCoordinates.latitude), @(_lastCoordinates.longitude)]]];
    
    NSDictionary *params = @{@"prefetched_data": html};
    [request setValue:@"application/x-www-form-urlencoded" forHTTPHeaderField:@"Content-Type"];
    [request setHTTPMethod:@"POST"];
    [request setHTTPBody:[self httpBodyForParamsDictionary:params]];
    
    [[session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {

        NSString *jsonData = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
        
        NSMutableDictionary *returnedDict = [NSJSONSerialization JSONObjectWithData:[jsonData dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingAllowFragments error:&error];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [self makeSnowZoneFromJsonDictionary:[[returnedDict objectForKey:@"zone"] firstObject]];
        });
    }] resume];
}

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

- (void)postLocation:(NSNotification *)notification {
    // type
    NSDictionary *userInfo = notification.userInfo;
    double lat = [userInfo[@"lat"] doubleValue];
    double lng = [userInfo[@"lng"] doubleValue];
    _lastCoordinates = CLLocationCoordinate2DMake(lat, lng);
    [self saveCoordinatesToPrefs:_lastCoordinates];
    
    // we have coordinates... we want to fetch data from the city, then
    
    NSString *urlToUse = [NSString stringWithFormat:@"https://cms00asa1.winnipeg.ca/AddressInfo.jsp?js=y&lat=%@&lon=%@", @(lat), @(lng)];
    // load the url in the webview... then get the webview's contents and pass to the server
    [_cityWebView setDelegate:self];
    [_cityWebView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:urlToUse]]];
    
    
}

- (void)makeSnowZoneFromJsonDictionary:(NSDictionary *)jsonDictionary {
    // reset loading UI
    [Answers logCustomEventWithName:@"ReceivedData" customAttributes:nil];
    
    // set button titles.
    if (!jsonDictionary && jsonDictionary.count < 2) {
        
        [[[UIAlertView alloc] initWithTitle:@"Whoops" message:@"There was no snow zone returned that time. Try a different location, or wait a bit for the City's data service to permit your request again." delegate:nil cancelButtonTitle:@"Okay" otherButtonTitles:nil] show];

        SnowZone *oldSnowZone = [SnowZone retrieve];
        if (oldSnowZone) {
            [self setLabelsWithSnowZone:oldSnowZone];
        } else {
            [self setNoZoneFound];
        }

        return;
    }
    
    SnowZone *snowZone = [[SnowZone alloc] initWithJsonDictionary:jsonDictionary];
    snowZone.latitude = _lastCoordinates.latitude;
    snowZone.longitude = _lastCoordinates.longitude;
    
    [snowZone persistCollection:@[snowZone]];

    [self setLabelsWithSnowZone:snowZone];
}

- (void)setLabelsWithSnowZone:(SnowZone *)snowZone {
    [_loadingRemoteDataIndicator stopAnimating];
    
    
    // set button titles.
    if (!snowZone) {
        
        [[[UIAlertView alloc] initWithTitle:@"Whoops" message:@"There was no snow zone returned that time. Try a different location, or wait a bit for the City's data service to permit your request again." delegate:nil cancelButtonTitle:@"Okay" otherButtonTitles:nil] show];
        
        SnowZone *oldSnowZone = [SnowZone retrieve];
        if (oldSnowZone) {
            [self setLabelsWithSnowZone:oldSnowZone];
        } else {
            [self setNoZoneFound];
        }
        
        return;
    }
    
    if (snowZone.plowSchedule) {
        self.plowScheduleButton.hidden = NO;
        self.plowScheduleAlertText = snowZone.plowSchedule;
        [self plowScheduleButtonPressed:nil];
        
    } else {
        self.plowScheduleAlertText = @"";
        self.plowScheduleButton.hidden = YES;
    }
    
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

    _snowZoneLabel.text = currentSeason ==kSeasonWinter ? snowZone.snowZone : [[snowZone.insectMgmtZone componentsSeparatedByString:@" "] firstObject];
    _yourZoneIsPrompt.text = currentSeason == kSeasonWinter ? @"Your snow zone is..." : @"Your Insect Management Zone is...";
    
    NSString *string = currentSeason == kSeasonWinter ?snowZone.snowZone : [[snowZone.insectMgmtZone componentsSeparatedByString:@" "] firstObject];
    
    CGFloat fontSize = string.length > 10 ? 14.0f : 120.0f;
    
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

- (IBAction)councellorPhonePressed:(id)sender {
    // phone
    [Answers logCustomEventWithName:@"CouncellorPhonePressed" customAttributes:nil];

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
    [Answers logCustomEventWithName:@"MapPickerPressed" customAttributes:nil];
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
    MapPickerViewController *mapPicker = [storyboard instantiateViewControllerWithIdentifier:@"MapPickerViewController"];
    mapPicker.delegate = self;
    [self.tabBarController presentViewController:mapPicker animated:YES completion:nil];
}

-(void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"MapPickerSegue"]) {
        MapPickerViewController *mapPicker = (MapPickerViewController *)segue.destinationViewController;
        
        mapPicker.initialCoordinates = _lastCoordinates;
        mapPicker.season = currentSeason;
        
        mapPicker.delegate = self;
    }
}

- (IBAction)backButtonPressed:(id)sender {
    [self flip];
}

- (IBAction)shareButtonPressed:(id)sender {
    [Answers logCustomEventWithName:@"ShareButtonPressed" customAttributes:nil];
    NSString *stringResource = [NSString stringWithFormat:kZoneViewControllerShareText, currentSeason == kSeasonWinter ? @"Snow" : @"Insect Management",  _snowZoneLabel.text];
    
    if (_snowZoneLabel.text.length > 0 && ![_snowZoneLabel.text isEqualToString:@"N/A"]) {
        UIActivityViewController *activityViewController =
        [[UIActivityViewController alloc] initWithActivityItems:@[stringResource]applicationActivities:nil];
        
        [self presentViewController:activityViewController animated:YES completion:^{
            [Answers logCustomEventWithName:@"ShareCompleted" customAttributes:nil];
        }];
    } else {
        [self showNoZoneCannotShareMessage];
    }

}

- (IBAction)refineButtonPressed:(id)sender {
    // already has a segue
}

- (IBAction)detailsButtonPressed:(id)sender {
    [Answers logCustomEventWithName:@"DetailsButtonPressed" customAttributes:nil];
    [self flip];
}

- (IBAction)refreshPressed:(id)sender {
    [Answers logCustomEventWithName:@"RefreshButtonPressed" customAttributes:nil];
    [self findMyZoneAgain:sender];
}

- (void) setNoZoneFound {
    [Answers logCustomEventWithName:@"NoSnowZoneFound" customAttributes:nil];
    _snowZoneLabel.text = @"N/A";
    _nearAddressLabel.text = @"Unknown";
    _electoralWardLabel.text = [NSString stringWithFormat:@"You don't seem to be anywhere where a %@ exists", currentSeason == kSeasonWinter ? @"snow zone" : @"insect management zone"];

    CGFloat fontSize = 120.0f;
    [_snowZoneLabel setFont:[UIFont fontWithName:_snowZoneLabel.font.fontName size:fontSize]];

    _detectNowButton.hidden = YES;
    _pickFromMapButton.hidden = YES;

    [_loadingRemoteDataIndicator stopAnimating];
    [_refineButton setHidden:NO];
    [_detailsButton setHidden:YES];
}

#pragma mark - MapPickerDelegate
-(void)mapPickerDidPickZone:(SnowZone *)zone andLocation:(CLLocation *)location {
    
    _lastCoordinates = location.coordinate;
    [self saveCoordinatesToPrefs:_lastCoordinates];
    
    if (!zone || !zone.snowZone) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [[[UIAlertView alloc] initWithTitle:@"Whoops" message:@"There was no snow zone returned that time. Try a different location, or wait a bit for the City's data service to permit your request again." delegate:nil cancelButtonTitle:@"Okay" otherButtonTitles:nil] show];            
        });
        
        SnowZone *oldSnowZone = [SnowZone retrieve];
        if (oldSnowZone) {
            [self setLabelsWithSnowZone:oldSnowZone];
        } else {
            [self setNoZoneFound];
        }
        return;
    }
    
    zone.latitude = _lastCoordinates.latitude;
    zone.longitude = _lastCoordinates.longitude;
    
    [zone persistCollection:@[zone]];
    [self setLabelsWithSnowZone:zone];
}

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

- (IBAction)plowScheduleButtonPressed:(id)sender {
    [Answers logCustomEventWithName:@"PlowScheduleButtonPressed" customAttributes:nil];
    UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Plow Schedule" message:self.plowScheduleAlertText delegate:self cancelButtonTitle:@"Got it!" otherButtonTitles: nil];
    [alertView show];
}

#pragma mark - UIWebView Delegate
-(void)webViewDidFinishLoad:(UIWebView *)webView {
    NSString *html = [NSString stringWithFormat:@"<html><body>%@</body></html>", [webView stringByEvaluatingJavaScriptFromString:
                      @"document.body.innerHTML"]];
    if (html) {
        /*
        CGRect webViewRect = CGRectMake(20, 80, self.view.frame.size.width - 40, self.view.frame.size.height - 120);
        [self.view addSubview:webView];
        webView.frame = webViewRect;
        UIButton *closeWebViewButton = [[UIButton alloc] initWithFrame:CGRectMake(webView.frame.size.width-22, 0 - 22, 44, 44)];
        [closeWebViewButton setTitle:@"X" forState:UIControlStateNormal];
        [closeWebViewButton setBackgroundColor:[UIColor blackColor]];
        [closeWebViewButton addTarget:self action:@selector(closeWebViewIfNeeded:) forControlEvents:UIControlEventTouchUpInside];
        [webView addSubview:closeWebViewButton];
         */
        [self postPrefetchedZoneDataWithHtml:html];
    }
}

-(void)closeWebViewIfNeeded:(id)sender {
    [_cityWebView removeFromSuperview];
    [_loadingRemoteDataIndicator stopAnimating];
}

-(IBAction)addZoneToFavorites:(id)sender {
    SnowZone *snowZone = [SnowZone retrieve];
    if (!snowZone) {
        return;
    }
    
    if (!snowZone.snowZone) {
        return;
    }
    
    if ([[FavoritesDataSource sharedFavorites] addSnowZoneToFavourites:snowZone]) {
        [[[UIAlertView alloc] initWithTitle:@"Added" message:[NSString stringWithFormat:@"Snow Zone %@ added to favourites", (snowZone.snowZone.length < 3 ? snowZone.snowZone : [NSString stringWithFormat:@"at %@", snowZone.nearAddress])] delegate:nil cancelButtonTitle:@"Okay" otherButtonTitles:nil] show];
    } else {
        NSLog(@"Some sort of error.");
    }
    
    
    NSLog(@"Snow Zones: %@" , [[FavoritesDataSource sharedFavorites] allFavourites]);
    
}

@end
