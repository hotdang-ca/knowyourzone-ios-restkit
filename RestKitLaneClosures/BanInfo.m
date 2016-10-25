//
//  BanInfo.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-10-25.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "BanInfo.h"

@implementation BanInfo

-(instancetype)initWithDictionary:(NSDictionary *)dictionary {
    self = [super init];
    if (self) {
        self.currentShiftID = dictionary[@"currentShiftID"];
        self.ESRPB = dictionary[@"ESRPB"];
        self.RSN = dictionary[@"RSN"];
        self.RPBShiftID = dictionary[@"RPBShiftID"];
        self.RPB = dictionary[@"RPB"];
        self.streetPriority = dictionary[@"StreetPriority"];
        self.currentTime = dictionary[@"currentTime"];
        self.lastShiftID = dictionary[@"lastShiftID"];
        self.snowRoute = dictionary[@"SnowRoute"];
        self.snowZoneMap = dictionary[@"SnowZoneMap"];
        self.snowZone = dictionary[@"SnowZone"];
        self.RPBNoBan = dictionary[@"RPBNoBan"];
        self.RPBShiftEnd = dictionary[@"RPBShiftEnd"];
        self.SRPBHours = dictionary[@"SRPBHours"];
        self.address = dictionary[@"Address"];
        self.SRPB = dictionary[@"SRPB"];
        self.RPBPEnd = dictionary[@"RPBPEnd"];
        self.RPBShiftStart = dictionary[@"RPBShiftStart"];
        self.snowZone = dictionary[@"SnowZone"];
        self.boundingStreets = dictionary[@"boundingStreets"];
        self.RPBStart = dictionary[@"RPBStart"];
        self.lat = dictionary[@"Lat"];
        self.lon = dictionary[@"Lon"];
    }
    
    return self;
}
@end
