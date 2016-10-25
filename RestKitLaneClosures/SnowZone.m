//
//  SnowZone.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-28.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import "SnowZone.h"

NSString * const kSnowZoneKeyZoneLetter = @"snowZone";
NSString * const kSnowZoneKeyZoneBoolean = @"hasSnowZone";
NSString * const kSnowZoneKeyNearAddress = @"nearAddress";
NSString * const kSnowZoneKeyParkingZone = @"parkingZone";
NSString * const kSnowZoneKeyElectoralWard = @"electoralWard";
NSString * const kSnowZoneKeyCouncillorName = @"councellorName";
NSString * const kSnowZoneKeyCouncillorPhone = @"councellorPhone";
NSString * const kSnowZoneKeyCouncillorUrl = @"councellorUrl";
NSString * const kSnowZoneKeyGarbageDay = @"garbageDay";
NSString * const kSnowZoneKeyPickupLocation = @"pickupLocation";
NSString * const kSnowZoneKeyWasteCalendarUrl = @"calendarUrl";
NSString * const kSnowZoneKeyInsectMgmtZone = @"insectMgmtZone";
NSString * const kSnowZoneKeyZoningCode = @"zoningCode";
NSString * const kSnowZoneKeyZoningDesc = @"zoningDescription";
NSString * const kSnowZoneKeyPlowSchedule = @"plowSchedule";
NSString * const kSnowZoneWantsNotification = @"wantsNotification";
NSString * const kSnowZoneCoordinateLatitude = @"lat";
NSString * const kSnowZoneCoordinateLongitude = @"lon";

@implementation SnowZone

-(instancetype)initWithJsonDictionary:(NSDictionary *)jsonData {
    self = [super init];
    if (self) {
        self.snowZone = [jsonData objectForKey:kSnowZoneKeyZoneLetter];
        self.hasSnowZone = [[jsonData objectForKey:kSnowZoneKeyZoneBoolean] boolValue];
        self.nearAddress = [jsonData objectForKey:kSnowZoneKeyNearAddress];
        self.parkingZone = [jsonData objectForKey:kSnowZoneKeyParkingZone];
        self.electoralWard = [jsonData objectForKey:kSnowZoneKeyElectoralWard];
        self.councillorName = [jsonData objectForKey:kSnowZoneKeyCouncillorName];
        self.councillorPhone = [jsonData objectForKey:kSnowZoneKeyCouncillorPhone];
        self.councillorUrl = [jsonData objectForKey:kSnowZoneKeyCouncillorUrl];
        self.wasteCollectionDay = [jsonData objectForKey:kSnowZoneKeyGarbageDay];
        self.wasteCollectionLocation = [jsonData objectForKey:kSnowZoneKeyPickupLocation];
        self.wasteCollectionCalendarUrl = [jsonData objectForKey:kSnowZoneKeyWasteCalendarUrl];
        self.insectMgmtZone = [jsonData objectForKey:kSnowZoneKeyInsectMgmtZone];
        self.zoningCode = [jsonData objectForKey:kSnowZoneKeyZoningCode];
        self.zoningDesc = [jsonData objectForKey:kSnowZoneKeyZoningDesc];
        self.plowSchedule = [jsonData objectForKey:kSnowZoneKeyPlowSchedule];
        
        self.latitude = 0;
        self.longitude = 0;
        
        self.wantsNotification = NO;
    }
    return self;
}

-(id)copyWithZone:(NSZone *)zone {
    id copy = [[[self class] alloc] init];
    
    if (copy) {
        [copy setSnowZone:[self.snowZone copyWithZone:zone]];
        [copy setHasSnowZone:self.hasSnowZone];
        [copy setNearAddress:[self.nearAddress copyWithZone:zone]];
        [copy setParkingZone:[self.parkingZone copyWithZone:zone]];
        [copy setElectoralWard:[self.electoralWard copyWithZone:zone]];
        [copy setCouncillorName:[self.councillorName copyWithZone:zone]];
        [copy setCouncillorUrl:[self.councillorUrl copyWithZone:zone]];
        [copy setCouncillorPhone:[self.councillorPhone copyWithZone:zone]];
        [copy setWasteCollectionDay:[self.wasteCollectionDay copyWithZone:zone]];
        [copy setWasteCollectionLocation:[self.wasteCollectionLocation copyWithZone:zone]];
        [copy setWasteCollectionCalendarUrl:[self.wasteCollectionCalendarUrl copyWithZone:zone]];
        [copy setInsectMgmtZone:[self.insectMgmtZone copyWithZone:zone]];
        [copy setZoningCode:[self.zoningCode copyWithZone:zone]];
        [copy setZoningDesc:[self.zoningDesc copyWithZone:zone]];
        [copy setPlowSchedule:[self.plowSchedule copyWithZone:zone]];
        
        [copy setLongitude:self.longitude];
        [copy setLatitude:self.latitude];
        [copy setWantsNotification:self.wantsNotification];
    }
    
    return copy;
}


- (id)initWithCoder:(NSCoder *)decoder {
    self = [super init];
    if (self) {
        self.snowZone = [decoder decodeObjectForKey:kSnowZoneKeyZoneLetter];
        self.hasSnowZone = [[decoder decodeObjectForKey:kSnowZoneKeyZoneBoolean] boolValue];
        self.nearAddress = [decoder decodeObjectForKey:kSnowZoneKeyNearAddress];
        self.parkingZone = [decoder decodeObjectForKey:kSnowZoneKeyParkingZone];
        self.electoralWard = [decoder decodeObjectForKey:kSnowZoneKeyElectoralWard];
        self.councillorName = [decoder decodeObjectForKey:kSnowZoneKeyCouncillorName];
        self.councillorPhone = [decoder decodeObjectForKey:kSnowZoneKeyCouncillorPhone];
        self.councillorUrl = [decoder decodeObjectForKey:kSnowZoneKeyCouncillorUrl];
        self.wasteCollectionDay = [decoder decodeObjectForKey:kSnowZoneKeyGarbageDay];
        self.wasteCollectionLocation = [decoder decodeObjectForKey:kSnowZoneKeyPickupLocation];
        self.wasteCollectionCalendarUrl = [decoder decodeObjectForKey:kSnowZoneKeyWasteCalendarUrl];
        self.insectMgmtZone = [decoder decodeObjectForKey:kSnowZoneKeyInsectMgmtZone];
        self.zoningCode = [decoder decodeObjectForKey:kSnowZoneKeyZoningCode];
        self.zoningDesc = [decoder decodeObjectForKey:kSnowZoneKeyZoningDesc];
        self.plowSchedule = [decoder decodeObjectForKey:kSnowZoneKeyPlowSchedule];
        self.wantsNotification = [[decoder decodeObjectForKey:kSnowZoneWantsNotification] boolValue];
        self.latitude = [[decoder decodeObjectForKey:kSnowZoneCoordinateLatitude] doubleValue];
        self.longitude = [[decoder decodeObjectForKey:kSnowZoneCoordinateLongitude] doubleValue];
        
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)encoder {
    [encoder encodeObject:self.snowZone forKey:kSnowZoneKeyZoneLetter];
    [encoder encodeObject:@(self.hasSnowZone) forKey:kSnowZoneKeyZoneBoolean];
    [encoder encodeObject:self.nearAddress forKey:kSnowZoneKeyNearAddress];
    [encoder encodeObject:self.parkingZone forKey:kSnowZoneKeyParkingZone];
    [encoder encodeObject:self.electoralWard forKey:kSnowZoneKeyElectoralWard];
    [encoder encodeObject:self.councillorName forKey:kSnowZoneKeyCouncillorName];
    [encoder encodeObject:self.councillorPhone forKey:kSnowZoneKeyCouncillorPhone];
    [encoder encodeObject:self.councillorUrl forKey:kSnowZoneKeyCouncillorUrl];
    [encoder encodeObject:self.wasteCollectionDay forKey:kSnowZoneKeyGarbageDay];
    [encoder encodeObject:self.wasteCollectionLocation forKey:kSnowZoneKeyPickupLocation];
    [encoder encodeObject:self.wasteCollectionCalendarUrl forKey:kSnowZoneKeyWasteCalendarUrl];
    [encoder encodeObject:self.insectMgmtZone forKey:kSnowZoneKeyInsectMgmtZone];
    [encoder encodeObject:self.zoningCode forKey:kSnowZoneKeyZoningCode];
    [encoder encodeObject:self.zoningDesc forKey:kSnowZoneKeyZoningDesc];
    [encoder encodeObject:self.plowSchedule forKey:kSnowZoneKeyPlowSchedule];
    [encoder encodeObject:@(self.wantsNotification) forKey:kSnowZoneWantsNotification];
    [encoder encodeObject:@(self.latitude) forKey:kSnowZoneCoordinateLatitude];
    [encoder encodeObject:@(self.longitude) forKey:kSnowZoneCoordinateLongitude];
    
}

-(void)persistCollection:(NSArray *)collection {
    NSData *zoneAsData = [NSKeyedArchiver archivedDataWithRootObject:collection];
    
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES);
    NSString *cachePath = [paths objectAtIndex:0];
    BOOL isDir = NO;
    NSError *error;
    
    if (! [[NSFileManager defaultManager] fileExistsAtPath:cachePath isDirectory:&isDir] && isDir == NO) {
        [[NSFileManager defaultManager] createDirectoryAtPath:cachePath withIntermediateDirectories:NO attributes:nil error:&error];
    }
    NSString *filePath = [cachePath stringByAppendingPathComponent:@"CurrentSnowZone"];
    
    [zoneAsData writeToFile:filePath atomically:YES];
}

+(SnowZone *)retrieve {
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES);
    NSString *cachePath = [paths objectAtIndex:0];
    BOOL isDir = NO;
    NSError *error;
    if (! [[NSFileManager defaultManager] fileExistsAtPath:cachePath isDirectory:&isDir] && isDir == NO) {
        [[NSFileManager defaultManager] createDirectoryAtPath:cachePath withIntermediateDirectories:NO attributes:nil error:&error];
    }
    NSString *filePath = [cachePath stringByAppendingPathComponent:@"CurrentSnowZone"];

    NSArray *zones = [NSKeyedUnarchiver unarchiveObjectWithData:[NSData dataWithContentsOfFile:filePath]];
    
    SnowZone *zone = [zones firstObject];
    if (zone) {
        return zone;
    } else {
        return [[SnowZone alloc] init];
    }
}

@end
