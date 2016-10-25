//
//  FavoritesDataSource.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-10-24.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SnowZone.h"

@interface FavoritesDataSource : NSObject

+(instancetype)sharedFavorites;

-(BOOL)addSnowZoneToFavourites:(SnowZone *)snowZone;
-(void)removeSnowZone:(SnowZone *)snowZone fromDeleteButton:(BOOL)fromDeleteButton;

-(void)requestNotificationForZone:(SnowZone *)snowZone;
-(void)informServerOfNotificationSubscription:(NSString *)zoneSubscription forDeviceId:(NSString *)deviceId andZone:(SnowZone *)zone;

-(NSArray *)allFavourites;

@end
