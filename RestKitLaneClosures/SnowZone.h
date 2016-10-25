//
//  SnowZone.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-28.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSUInteger, kSeason) {
    kSeasonWinter = 0,
    kSeasonSummer = 1
};

@interface SnowZone : NSObject <NSCoding,NSCopying>
@property (strong, nonatomic) NSString *snowZone;
@property (nonatomic) BOOL hasSnowZone;
@property (strong, nonatomic) NSString *nearAddress;
@property (strong, nonatomic) NSString *parkingZone;
@property (strong, nonatomic) NSString *electoralWard;
@property (strong, nonatomic) NSString *councillorName;
@property (strong, nonatomic) NSString *councillorPhone;
@property (strong, nonatomic) NSString *councillorUrl;
@property (strong, nonatomic) NSString *wasteCollectionDay;
@property (strong, nonatomic) NSString *wasteCollectionLocation;
@property (strong, nonatomic) NSString *wasteCollectionCalendarUrl;
@property (strong, nonatomic) NSString *insectMgmtZone;
@property (strong, nonatomic) NSString *zoningCode;
@property (strong, nonatomic) NSString *zoningDesc;
@property (strong, nonatomic) NSString *plowSchedule;

@property (nonatomic) BOOL wantsNotification;
@property (nonatomic) double latitude;
@property (nonatomic) double longitude;

-(instancetype)initWithJsonDictionary:(NSDictionary *)jsonData;

-(void)persistCollection:(NSArray *)collection;
+
(SnowZone *)retrieve;
@end
