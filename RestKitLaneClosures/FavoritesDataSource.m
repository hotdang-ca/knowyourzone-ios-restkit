//
//  FavoritesDataSource.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-10-24.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "FavoritesDataSource.h"
#define ZONE_FILE @"zones.plist"

#import <UIKit/UIKit.h>
#import <Crashlytics/Crashlytics.h>

@interface FavoritesDataSource()
@property (strong, nonatomic) NSMutableArray *snowZones;
@end

@implementation FavoritesDataSource

+(instancetype)sharedFavorites {
    static FavoritesDataSource *favoritesDataSource;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        favoritesDataSource = [[FavoritesDataSource alloc] init];
        favoritesDataSource.snowZones = [[NSMutableArray alloc] init];
    });
    
    return favoritesDataSource;
}

-(void)removeSnowZone:(SnowZone *)snowZone fromDeleteButton:(BOOL)fromDeleteButton {
    if (self.snowZones.count == 0) {
        // maaaaybe we haven't inited yet
        [self allFavourites];
        return;
    }
    
    for (SnowZone *zone in self.snowZones) {
        if ([zone.snowZone isEqualToString:snowZone.snowZone] && [zone.nearAddress isEqualToString:snowZone.nearAddress]) {
            // found it
            
            zone.wantsNotification = NO;
            
            if (fromDeleteButton) {
                [self informServerOfNotificationSubscription:zone.snowZone forDeviceId:[[NSUserDefaults standardUserDefaults] objectForKey:@"pushToken"] andZone:zone];
            } // otherwise, it was just a temporary delete
            
            [self.snowZones removeObject:zone];
            break;
        }
    }
    
    [self writeToPlistFile:ZONE_FILE];
}

-(BOOL)addSnowZoneToFavourites:(SnowZone *)snowZone {
    if (self.snowZones.count == 0) {
        // maaaaybe we haven't inited yet
        [self allFavourites];
    }
    
    for (SnowZone *zone in self.snowZones) {
        if ([zone.snowZone isEqualToString:snowZone.snowZone] && [zone.nearAddress isEqualToString:snowZone.nearAddress]) {
            // they are the same, return false
            return NO;
        }
    }
    
    [self.snowZones addObject:snowZone];
    return [self writeToPlistFile:ZONE_FILE];
}

-(NSArray *)allFavourites {
    self.snowZones = [[self readFromPlistFile:ZONE_FILE] mutableCopy];
    if (self.snowZones == nil) {
        self.snowZones = [[NSMutableArray alloc] init];
    }
    
    return [NSArray arrayWithArray:self.snowZones];
}

-(void)requestNotificationForZone:(SnowZone *)snowZone {
    
    NSString *pushToken = [[NSUserDefaults standardUserDefaults] objectForKey:@"pushToken"];
    
    if (pushToken && snowZone.wantsNotification) {
        // we should be registered... lets tell the server
        [[FavoritesDataSource sharedFavorites] informServerOfNotificationSubscription:snowZone.snowZone forDeviceId:pushToken andZone:snowZone];
        
        return;
    } else if (pushToken && !snowZone.wantsNotification) {
        // deregister the server
        [[FavoritesDataSource sharedFavorites] informServerOfNotificationSubscription:snowZone.snowZone forDeviceId:pushToken andZone:snowZone];
        
        return;
    }
    
    
    // we want the notification, but we need to register first
    if ([[UIApplication sharedApplication] respondsToSelector:@selector(currentUserNotificationSettings)]) {
        UIUserNotificationType types = UIUserNotificationTypeBadge |
        UIUserNotificationTypeSound | UIUserNotificationTypeAlert;
        
        UIUserNotificationSettings *mySettings = [UIUserNotificationSettings settingsForTypes:types categories:nil];
        [[UIApplication sharedApplication] registerUserNotificationSettings:mySettings];
        [[UIApplication sharedApplication] registerForRemoteNotifications];
    } else {
        [[UIApplication sharedApplication] registerForRemoteNotificationTypes:UIRemoteNotificationTypeAlert|UIRemoteNotificationTypeBadge|UIRemoteNotificationTypeSound];
    }
    
}

-(BOOL)writeToPlistFile:(NSString*)filename{
    NSData * data = [NSKeyedArchiver archivedDataWithRootObject:self.snowZones];
    NSArray * paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString * documentsDirectory = [paths objectAtIndex:0];
    NSString * path = [documentsDirectory stringByAppendingPathComponent:filename];
    BOOL didWriteSuccessfull = [data writeToFile:path atomically:YES];
    return didWriteSuccessfull;
}

-(NSArray*)readFromPlistFile:(NSString*)filename{
    NSArray * paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString * documentsDirectory = [paths objectAtIndex:0];
    NSString * path = [documentsDirectory stringByAppendingPathComponent:filename];
    NSData * data = [NSData dataWithContentsOfFile:path];
    return  [NSKeyedUnarchiver unarchiveObjectWithData:data];
}

-(void)informServerOfNotificationSubscription:(NSString *)zoneSubscription forDeviceId:(NSString *)deviceId andZone:(SnowZone *)zone {
    
    NSString *serverPath = @"";
    
    NSString *zoneLetter = @"";
    
    if (zone.snowZone.length > 3) {
        // it's some sort of description; lets try to grab the zone.
        NSString *snowZone = [zone.snowZone stringByReplacingOccurrencesOfString:@"." withString:@""];
        
        NSString *possibleZoneLetter = [snowZone substringFromIndex:snowZone.length-1];
        
        if (possibleZoneLetter.length == 1) {
            zoneLetter = possibleZoneLetter;
        }
    } else {
        zoneLetter = zoneSubscription;
    }
    
    if (deviceId && zone) {
        serverPath = [NSString stringWithFormat:@"https://cis.hotdang.ca/subscribe.php?zone=%@&deviceId=%@&turnOn=%@",
                                zoneLetter,
                                deviceId,
                                zone.wantsNotification ? @"true" : @"false"];
        
        NSLog(@"Should hit server URL: %@", serverPath);
        [self makeRequestWithURL:[NSURL URLWithString:serverPath]];
    } else {
        NSLog(@"Invalid push parameters.");
    }
}

-(void)makeRequestWithURL:(NSURL *)url {
    // basically hit it. don't care about the success or failure.
    [Answers logCustomEventWithName:@"AddRemoveFavorite" customAttributes:@{@"url": url}];
    
    [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:YES];
    
    NSURLSession *session = [NSURLSession sharedSession];
    [[session dataTaskWithURL:url
            completionHandler:^(NSData *data,
                                NSURLResponse *response,
                                NSError *error) {
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:NO];
                });
            }] resume];
}


@end
