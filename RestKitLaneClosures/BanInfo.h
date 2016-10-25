//
//  BanInfo.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-10-25.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface BanInfo : NSObject
@property (strong, nonatomic) NSString *address;
@property (strong, nonatomic) NSString *ESRPB;
@property (strong, nonatomic) NSString *lat;
@property (strong, nonatomic) NSString *lon;
@property (strong, nonatomic) NSString *RPB;
@property (strong, nonatomic) NSString *RPBNoBan;
@property (strong, nonatomic) NSString *RPBPEnd;
@property (strong, nonatomic) NSString *RPBShiftEnd;
@property (strong, nonatomic) NSString *RPBShiftID;
@property (strong, nonatomic) NSString *RPBShiftStart;
@property (strong, nonatomic) NSString *RPBStart;
@property (strong, nonatomic) NSString *RSN;
@property (strong, nonatomic) NSString *SRPB;
@property (strong, nonatomic) NSString *SRPBHours;
@property (strong, nonatomic) NSString *snowRoute;
@property (strong, nonatomic) NSString *snowZone;
@property (strong, nonatomic) NSString *snowZoneMap;
@property (strong, nonatomic) NSString *streetPriority;
@property (strong, nonatomic) NSString *boundingStreets;
@property (strong, nonatomic) NSString *currentShiftID;
@property (strong, nonatomic) NSString *currentTime;
@property (strong, nonatomic) NSString *lastShiftID;


-(instancetype)initWithDictionary:(NSDictionary *)dictionary;

@end
