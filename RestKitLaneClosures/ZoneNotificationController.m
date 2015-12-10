//
//  ZoneNotificationController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-12-08.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import "ZoneNotificationController.h"
#import <UIKit/UIKit.h>

NSInteger const kNotificationTagSnowZone = 4001;
NSInteger const kNotificationTagGarbageDay = 4002;

typedef NS_ENUM(NSInteger, kDaysOfTheWeek) {
    kSunday = 1,
    kMonday,
    kTuesday,
    kWednesday,
    kThursday,
    kFriday,
    kSaturday
};

@interface ZoneNotificationController () <UIAlertViewDelegate>
@property (strong, nonatomic) NSString *lastGarbageDay;
@property (strong, nonatomic) NSDate *nextGarbageDay;
@property (strong, nonatomic) NSString *lastSnowZone;
@end

@implementation ZoneNotificationController
+(ZoneNotificationController *)sharedController {
    static ZoneNotificationController *controller = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        controller = [ZoneNotificationController new];
        controller.lastSnowZone = @"";      // get from prefs
        controller.lastGarbageDay = @"";    // get from prefs
    });
    
    return controller;
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSString *,id> *)change context:(void *)context {
    UILabel *label = (UILabel *)object;
    
    if (label.tag == kNotificationTagSnowZone) {
        if (! [self.lastSnowZone isEqualToString:label.text]) {
            NSLog(@"New Snow Zone Letter: %@", label.text);
            self.lastSnowZone = label.text;
        } else {
            NSLog(@"Same old snow zone.");
        }
    }
    
    if (label.tag == kNotificationTagGarbageDay) {
        if (! [self.lastGarbageDay isEqualToString:label.text]) {
            kDaysOfTheWeek garbageDayOfWeek = [self.class dayOfWeekForString:label.text];
            
            // we now have the day of the week that garbage day is on. is it earlier or later than today?
            NSDate *today = [NSDate date];
            NSCalendar *calendar = [NSCalendar currentCalendar];
            NSDateComponents *components = [[NSDateComponents alloc] init];
            components.weekday = garbageDayOfWeek;
            
            // nextDateAfterDate is iOS8
            NSDate *nextGarbageDate = [calendar nextDateAfterDate:today matchingComponents:components options:NSCalendarMatchStrictly];
            self.nextGarbageDay = nextGarbageDate;
            
            NSLog(@"Next Garbage day: %@", [nextGarbageDate descriptionWithLocale:[NSLocale currentLocale]]);
            
            NSString *message = [NSString stringWithFormat:@"Garbage day for this zone is %@. Would you like to be notified?", [nextGarbageDate descriptionWithLocale:[NSLocale currentLocale]]];
            
            UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Garbage Day notification" message:message delegate:self cancelButtonTitle:@"No thanks..." otherButtonTitles:@"On the day", @"4 hours previous", nil];
            [alertView show];
            
            self.lastGarbageDay = label.text;
        } else {
            NSLog(@"Same old garbage day");
        }
    }
}

-(void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    
    NSDate *notificationTime;
    
    if (buttonIndex == 0) {
        NSLog(@"0th button pressed.");
    } else if (buttonIndex == 1) {
        notificationTime = self.nextGarbageDay;
        // set a notification for nextGarbageDay time
        NSLog(@"1st button pressed.");

    } else if (buttonIndex == 2) {
        NSLog(@"2nd button pressed.");
        // set a notification for 4 hours previous to next garbage day
        notificationTime = [self.nextGarbageDay dateByAddingTimeInterval:-(60*60*4)];
    }
    
    [self setNotification:notificationTime];
}


- (void)setNotification:(NSDate *)date {
    NSString *notificationId = @"notificationId";
    
    UILocalNotification *cancelThisNotification = nil;
    BOOL hasNotification = NO;
    
    for (UILocalNotification *someNotification in [[UIApplication sharedApplication] scheduledLocalNotifications]) {
        if([[someNotification.userInfo objectForKey:notificationId] isEqualToString:notificationId]) {
            cancelThisNotification = someNotification;
            hasNotification = YES;
            break;
        }
    }
    
    if (hasNotification == YES) {
        NSLog(@"Cancelled Notification: %@ ",cancelThisNotification);
        [[UIApplication sharedApplication] cancelLocalNotification:cancelThisNotification];
    }
    
    UILocalNotification *localNotification = [[UILocalNotification alloc] init];
    localNotification.fireDate = date;
    localNotification.alertBody = @"It's garbage day!";
    localNotification.alertTitle = @"KnowYourZone";
    localNotification.soundName = UILocalNotificationDefaultSoundName;
    localNotification.userInfo = @{notificationId:notificationId};
    localNotification.timeZone = [NSTimeZone localTimeZone];
    [[UIApplication sharedApplication] scheduleLocalNotification:localNotification];
}

#pragma mark - Useful class methods
+ (NSString *)stringForDayOfWeek:(kDaysOfTheWeek)dayOfWeek {
    switch (dayOfWeek) {
        case kSunday:
            return @"Sunday";
            break;
        case kMonday:
            return @"Monday";
            break;
        case kTuesday:
            return @"Tuesday";
            break;
        case kWednesday:
            return @"Wednesday";
            break;
        case kThursday:
            return @"Thursday";
            break;
        case kFriday:
            return @"Friday";
            break;
        case kSaturday:
            return @"Saturday";
            break;
        default:
            break;
    }
}

+ (kDaysOfTheWeek)dayOfWeekForString:(NSString *)dayString {
    dayString = [dayString lowercaseString];
    
    kDaysOfTheWeek dayOfWeek = kSunday;
    
    if ([dayString containsString:@"sunday"]) {
        dayOfWeek = kSunday;
    } else if ([dayString containsString:@"monday"]) {
        dayOfWeek = kMonday;
    } else if ([dayString containsString:@"tuesday"]) {
        dayOfWeek = kTuesday;
    } else if ([dayString containsString:@"wednesday"]) {
        dayOfWeek = kWednesday;
    } else if ([dayString containsString:@"thursday"]) {
        dayOfWeek = kThursday;
    } else if ([dayString containsString:@"friday"]) {
        dayOfWeek = kFriday;
    } else if ([dayString containsString:@"saturday"]) {
        dayOfWeek = kSaturday;
    }
    
    return dayOfWeek;
}
@end
