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
NSString * const kSnowZoneKeyCouncillorPhone = @"counellorPhone";
NSString * const kSnowZoneKeyCouncillorUrl = @"councellorUrl";
NSString * const kSnowZoneKeyGarbageDay = @"garbageDay";
NSString * const kSnowZoneKeyPickupLocation = @"pickupLocation";
NSString * const kSnowZoneKeyWasteCalendarUrl = @"calendarUrl";
NSString * const kSnowZoneKeyInsectMgmtZone = @"insectMgmtZone";
NSString * const kSnowZoneKeyZoningCode = @"zoningCode";
NSString * const kSnowZoneKeyZoningDesc = @"zoningDescription";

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
    }
    return self;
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

    SnowZone *zone = [[SnowZone alloc] init];
    
    if ([[NSFileManager defaultManager] fileExistsAtPath:filePath]) {
        NSData *data = [NSData dataWithContentsOfFile:filePath];
        NSError *error;
        NSArray *savedData = [NSKeyedUnarchiver unarchiveTopLevelObjectWithData:data error:&error];
        if (!error) {
            zone = [savedData firstObject];
        } else {
            NSLog(@"Error: %@", error.localizedDescription);
        }
    } else {
        NSLog(@"No saved zone.");
    }
    
    return zone;
}
@end
