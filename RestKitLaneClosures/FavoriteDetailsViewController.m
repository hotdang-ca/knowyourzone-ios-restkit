//
//  FavoriteDetailsViewController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-10-24.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "FavoriteDetailsViewController.h"
#import "FavoritesDataSource.h"

#import "SnowZone.h"
#import "BanInfo.h"

@interface FavoriteDetailsViewController () <UIAlertViewDelegate>
@property (weak, nonatomic) IBOutlet UILabel *snowZoneIsLabel;
@property (weak, nonatomic) IBOutlet UILabel *addressLabel;
@property (weak, nonatomic) IBOutlet UILabel *zoneLetterLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *zoneLetterSpacingHeight;
@property (weak, nonatomic) IBOutlet UILabel *zoneElectoralZoneLabel;

@property (weak, nonatomic) IBOutlet UITextView *banInfoTextView;
@property (weak, nonatomic) IBOutlet UIButton *deleteButton;
@property (weak, nonatomic) IBOutlet UIButton *refreshButton;
@property (weak, nonatomic) IBOutlet UISwitch *subscribeToNotificationsSwitch;

@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *progressView;
@property (weak, nonatomic) IBOutlet UIImageView *backgroundImageView;

@end

@implementation FavoriteDetailsViewController {
    kSeason currentSeason;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSLog(@"%@", self.snowZone);
    
    currentSeason = [[NSUserDefaults standardUserDefaults] integerForKey:@"season"];
    if (currentSeason == kSeasonSummer) {
        [self switchToSummerAnimated:NO];
    } else {
        [self switchToWinterAnimated:NO];
    }
    // Do any additional setup after loading the view.
    
    _zoneLetterLabel.text = currentSeason == kSeasonSummer ? _snowZone.insectMgmtZone : _snowZone.snowZone;
    _snowZoneIsLabel.text = currentSeason == kSeasonSummer ? @"Insect Management Zone" : @"Your Snow Zone is...";
    
    _zoneLetterLabel.font = [UIFont fontWithName:_zoneLetterLabel.font.fontName size:24.0];
    _zoneLetterSpacingHeight.constant = 8.0;
    
    _addressLabel.text = _snowZone.nearAddress;
    _zoneElectoralZoneLabel.text = [_snowZone.electoralWard uppercaseString];
    _subscribeToNotificationsSwitch.on = _snowZone.wantsNotification;
    
    // styling
    self.deleteButton.layer.borderColor = [UIColor redColor].CGColor;
    self.deleteButton.layer.borderWidth = 1.0f;
    
//    self.refreshButton.layer.borderColor = [UIColor blueColor].CGColor;
//    self.refreshButton.layer.borderWidth = 1.0f;
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(pushSuccess:) name:@"pushRegistrationSucceeded" object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(pushFailed:) name:@"pushRegistrationFailed" object:nil];
    
    [self requestBanInfoWithZone:self.snowZone];
}

-(void)pushSuccess:(NSNotification *)notif {
    BOOL firstPushOn = [[NSUserDefaults standardUserDefaults] boolForKey:@"firstPushSuccess"];
    
    if (! firstPushOn) {
        [[FavoritesDataSource sharedFavorites] requestNotificationForZone:self.snowZone];
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"firstPushSuccess"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

-(void)pushFailed:(NSNotification *)notif {
    BOOL firstPushFailedAttempt = [[NSUserDefaults standardUserDefaults] boolForKey:@"firstPushFailed"];
    
    if (!firstPushFailedAttempt) {
        [[FavoritesDataSource sharedFavorites] removeSnowZone:self.snowZone fromDeleteButton:NO];
        self.snowZone.wantsNotification = NO;
        [[FavoritesDataSource sharedFavorites] addSnowZoneToFavourites:self.snowZone];
        
        // and, tell server
        [[FavoritesDataSource sharedFavorites] requestNotificationForZone:self.snowZone];

        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"firstPushFailed"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    // and update the switch
    _subscribeToNotificationsSwitch.on = NO;
}

-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"firstPushFailed"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"firstPushSuccess"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self name:@"pushRegistrationFailed" object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:@"pushRegistrationSucceeded" object:nil];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(IBAction)deleteFavorite:(id)sender {
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Delete Favorite" message:@"This will permenantly delete this favourite. Are you sure?" delegate:self cancelButtonTitle:@"Don't do it!" otherButtonTitles:@"Yes, I'm sure", nil];
    [alert show];
}

-(void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex != alertView.cancelButtonIndex) {
        [[FavoritesDataSource sharedFavorites] removeSnowZone:self.snowZone fromDeleteButton:YES];
        
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (IBAction)switchValueChanged:(UISwitch *)sender {
    [[FavoritesDataSource sharedFavorites] removeSnowZone:self.snowZone fromDeleteButton:NO];
    self.snowZone.wantsNotification = sender.isOn;
    [[FavoritesDataSource sharedFavorites] addSnowZoneToFavourites:self.snowZone];
    
    [[FavoritesDataSource sharedFavorites] requestNotificationForZone:self.snowZone];
}

-(IBAction)refreshInfoPressed:(id)sender {
    [self requestBanInfoWithZone:self.snowZone];
}

-(void)requestBanInfoWithZone:(SnowZone *)zone {
    [self.progressView startAnimating];
    
    NSString *urlString = [NSString stringWithFormat:@"https://cms00asa1.winnipeg.ca/AddressInfo.jsp?js=y&lat=%@&lon=%@&mobileApp=y", @(zone.latitude), @(zone.longitude)];
    
    [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:YES];
    
    NSURLSession *session = [NSURLSession sharedSession];
    [[session dataTaskWithURL:[NSURL URLWithString:urlString]
            completionHandler:^(NSData *data,
                                NSURLResponse *response,
                                NSError *error) {
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (!error) {
                        [self getDataFromCityWithData:data];
                    } else {
                        _banInfoTextView.text = @"This info wasn't available this time.";
                    }
                    
                    [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:NO];
                });
            }] resume];
}

-(void)getDataFromCityWithData:(NSData *)data {
    NSString *stringFromData = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    NSArray *params = [stringFromData componentsSeparatedByString:@"%"];
    NSMutableDictionary *keyValuePairs = [[NSMutableDictionary alloc] init];
    for (NSString *param in params) {
        if ([[param componentsSeparatedByString:@"="] count] < 2) {
            continue;
        }
        
        NSString *key = [param componentsSeparatedByString:@"="][0];
        NSString *value = [param componentsSeparatedByString:@"="][1];
        [keyValuePairs addEntriesFromDictionary:@{key: value}];
    }
    
    NSLog(@"keyvalue pairs: %@", keyValuePairs);
    
    BanInfo *banInfo = [[BanInfo alloc] initWithDictionary:keyValuePairs];
    
    [self displayBanInfoInTextBox:banInfo];
}

-(NSInteger)dayFromCSVDate:(NSString *)csvDelimitedDate {
    NSArray *parts = [csvDelimitedDate componentsSeparatedByString:@","];
    NSInteger day = 0;
    
    if (parts.count > 5) {
        //year
        //month
        //day
        day = [parts[2] integerValue];
        //hour
        //min
        //sec
        
    }
    
    return day;
}

-(NSInteger)hourFromCSVDate:(NSString *)csvDelimitedDate {
    NSArray *parts = [csvDelimitedDate componentsSeparatedByString:@","];
    NSInteger hour = 0;
    
    if (parts.count > 5) {
        //year
        //month
        //day
        //hour
        hour = [parts[3] integerValue];
        //min
        //sec
        
    }
    
    return hour;
}

-(NSInteger)monthFromCSVDate:(NSString *)csvDelimitedDate {
    NSArray *parts = [csvDelimitedDate componentsSeparatedByString:@","];
    NSInteger month = 0;
    
    if (parts.count > 5) {
        //year
        //month
        month = [parts[1] integerValue];
        //day
        //hour
        //min
        //sec
    }
    
    return month;
}


-(NSString *)dateFromCSVDate:(NSString *)csvDelimitedDate {
    NSArray *parts = [csvDelimitedDate componentsSeparatedByString:@","];
    if (parts.count > 0 && parts.count > 5) {
        NSString *year = parts[0];
        NSString *month = parts[1];
        NSString *day = parts[2];
        NSString *hr = parts[3];
        NSString *min = parts[4];
        NSString *sec = parts[5];
        
        // TODO: only Nov-April is covered here.
        if ([month isEqualToString:@"12"]) {
            month = @"December";
        } else if ([month isEqualToString:@"11"]) {
            month = @"November";
        } else if ([month isEqualToString:@"1"]) {
            month = @"January";
        } else if ([month isEqualToString:@"2"]) {
            month = @"February";
        } else if ([month isEqualToString:@"3"]) {
            month = @"March";
        } else if ([month isEqualToString:@"4"]) {
            month = @"April";
        }
        
        NSInteger hour = [hr integerValue];
        NSString *ampm = @"am";
        if (hour != 0 && hour > 12) {
            ampm = @"pm";
            hour = hour - 12;
        }
        
        NSString *theDay = [NSString stringWithFormat:@"%@ %@, %@:%@ %@", month, day, @(hour), min, ampm];
        
        return theDay;
    }
    
    return @"Not scheduled";
}

-(BOOL)isNowBeteweenDay:(NSInteger)day1Int andDay:(NSInteger)day2Int andHourStart:(NSInteger)hourStartInt andHourEnd:(NSInteger)hourEndInt inMonth:(NSInteger)monthInt {
    
    NSDateComponents *components = [[NSCalendar currentCalendar] components:NSCalendarUnitDay | NSCalendarUnitMonth | NSCalendarUnitHour fromDate:[NSDate date]];
    NSInteger day = [components day];
    NSInteger month = [components month];
    NSInteger hour = [components hour];

    if (monthInt == month) {
        // it's the current month
        if (day1Int == day2Int && day == day1Int) {
            // it's daytime
            if (hour >= hourStartInt && hour <= hourEndInt) {
                // eg, hour is 8, start is 7, end is 19...
                return YES;
            }
        } else if (day1Int < day2Int) {
            // it's overnight
            
            if (day1Int == day) {
                // it starts tonight
                if (hour >= hourStartInt) {
                    return YES;
                }
            } else if (day2Int == day) {
                // it's still going on
                if (hour <= hourEndInt) {
                    return YES;
                }
            }
        }
    }
    
    return NO;
}

-(void)displayBanInfoInTextBox:(BanInfo *)banInfo {
    // RPBShiftEnd
    // RPBShiftStart
    // RPBShiftID
    // CurrentShiftId
    // SRPBHours
    
    /*
     * banInfo.RPB: yes/no if there is a ban in effect
     * banInfo.RPBShiftStart: comma-delimited list for when the ban starts. yyyy,mm,dd,hh,mm,ss
     * banInfo.RPBShfitEnd: as above (in 24hr format)
     * banInfo.SRPB: a yes/no value of SNOW-ROUTE Parking Ban
     * banInfo.SRPBHours: when that ban is in effect
     * banInfo.snowRoute: yes/no if it is a snow route. SRPB then is in effect
     *
     */
    NSString *banInfoString = [NSString stringWithFormat:@"In Snow Zone: %@\nAddress: %@\nStreet Priority: %@\nOn a Designated Snow Route: %@\nScheduled Clearing: \n%@ - %@\nScheduled: %@",
                               banInfo.snowZoneMap,
                               banInfo.address,
                               banInfo.streetPriority,
                               banInfo.snowRoute,
                               
                               [self dateFromCSVDate:banInfo.RPBShiftStart],
                               [self dateFromCSVDate:banInfo.RPBShiftEnd],
                               [banInfo.currentShiftID isEqualToString:@"-1"] ? @"Not scheduled" : @"Currently scheduled"
                               ];
    
    NSInteger hourStart = [self hourFromCSVDate:banInfo.RPBShiftStart];
    NSInteger monthStart = [self monthFromCSVDate:banInfo.RPBShiftStart];
    NSInteger dayStart = [self dayFromCSVDate:banInfo.RPBShiftStart];
    
    NSInteger hourEnd = [self hourFromCSVDate:banInfo.RPBShiftEnd];
    NSInteger monthEnd = [self monthFromCSVDate:banInfo.RPBShiftEnd];
    NSInteger dayEnd = [self dayFromCSVDate:banInfo.RPBShiftEnd];
    
    if ([self isNowBeteweenDay:dayStart andDay:dayEnd andHourStart:hourStart andHourEnd:hourEnd inMonth:monthStart]) {
        
        banInfoString = [@"PARKING BAN IS IN EFFECT RIGHT NOW!\n\n" stringByAppendingString:banInfoString];
    }

    _banInfoTextView.text = banInfoString;
    [self.progressView stopAnimating];
}

- (void)switchToSummerAnimated:(BOOL)animated {
    
    [[NSUserDefaults standardUserDefaults] setInteger:currentSeason forKey:@"season"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    if (!animated) {
        _snowZoneIsLabel.textColor = [UIColor blackColor];
        _zoneLetterLabel.textColor = [UIColor blackColor];
        _addressLabel.textColor = [UIColor blackColor];
        _zoneElectoralZoneLabel.textColor = [UIColor darkGrayColor];
        
        _snowZoneIsLabel.text = @"Insect Management Zone";
        _zoneLetterLabel.text = self.snowZone.snowZone;
        
        _zoneLetterLabel.font = [UIFont fontWithName:_zoneLetterLabel.font.fontName size:24.0];
        _zoneLetterSpacingHeight.constant = 8.0;
        
        _backgroundImageView.image = [UIImage imageNamed:@"green"];
        return;
    }
    
    [UIView animateWithDuration:1.0 delay:0.0 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        _backgroundImageView.alpha = 0.0;
    } completion:^(BOOL finished) {
        if (finished) {
            _snowZoneIsLabel.textColor = [UIColor blackColor];
            _zoneLetterLabel.textColor = [UIColor blackColor];
            _addressLabel.textColor = [UIColor blackColor];
            _zoneElectoralZoneLabel.textColor = [UIColor darkGrayColor];
            
            _snowZoneIsLabel.text = @"Insect Management Zone";
            _backgroundImageView.image = [UIImage imageNamed:@"green"];
            _zoneLetterLabel.text = self.snowZone.snowZone;

            _zoneLetterLabel.font = [UIFont fontWithName:_zoneLetterLabel.font.fontName size:24.0];
            _zoneLetterSpacingHeight.constant = 8.0;
            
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
        
        _snowZoneIsLabel.textColor = [UIColor whiteColor];
        _zoneLetterLabel.textColor = [UIColor whiteColor];
        _addressLabel.textColor = [UIColor whiteColor];
        _zoneElectoralZoneLabel.textColor = [UIColor lightGrayColor];
        _backgroundImageView.image = [UIImage imageNamed:@"bg"];
        
        _snowZoneIsLabel.text = @"Your Snow Zone is...";
        _zoneLetterLabel.text = self.snowZone.snowZone;
        
        _zoneLetterLabel.font = [UIFont fontWithName:_zoneLetterLabel.font.fontName size:24.0];
        _zoneLetterSpacingHeight.constant = 8.0;
        
        return;
    }
    
    [UIView animateWithDuration:1.0 delay:0.0 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        _backgroundImageView.alpha = 0.0;
    } completion:^(BOOL finished) {
        if (finished) {
            
            _snowZoneIsLabel.textColor = [UIColor whiteColor];
            _zoneLetterLabel.textColor = [UIColor whiteColor];
            _addressLabel.textColor = [UIColor whiteColor];
            _zoneElectoralZoneLabel.textColor = [UIColor lightGrayColor];
            _backgroundImageView.image = [UIImage imageNamed:@"bg"];
            
            _snowZoneIsLabel.text = @"Your Snow Zone is...";
            _zoneLetterLabel.text = self.snowZone.snowZone;
            
            _zoneLetterLabel.font = [UIFont fontWithName:_zoneLetterLabel.font.fontName size:24.0];
            _zoneLetterSpacingHeight.constant = 8.0;
            
            [UIView animateWithDuration:1.0 delay:0.0 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
                _backgroundImageView.alpha = 1.0;
            } completion:^(BOOL finished) {
                //
            }];
        }
    }];
}

@end
