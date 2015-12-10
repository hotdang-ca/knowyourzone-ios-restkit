//
//  ZoneNotificationController.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-12-08.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import <Foundation/Foundation.h>

extern NSInteger const kNotificationTagSnowZone;
extern NSInteger const kNotificationTagGarbageDay;

@interface ZoneNotificationController : NSObject
+(ZoneNotificationController *)sharedController;

@end
