//
//  FavoritesDataSource.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-10-24.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "FavoritesDataSource.h"
#define ZONE_FILE @"zones.plist"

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

@end
