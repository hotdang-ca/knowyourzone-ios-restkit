//
//  LocationController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-20.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import "LocationController.h"
@implementation LocationController

+(LocationController *)sharedManager {
    static LocationController *sharedMyManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedMyManager = [[self alloc] init];
    });
    return sharedMyManager;
}

-(void)invokeLocationServices {
    if(self.locationManager==nil){
        self.locationManager=[[CLLocationManager alloc] init];
    }
    self.locationManager.delegate=self;

    self.locationManager.desiredAccuracy=kCLLocationAccuracyBest;
    self.locationManager.activityType = CLActivityTypeFitness;
    self.locationManager.distanceFilter = kCLDistanceFilterNone;
    if ([self.locationManager respondsToSelector:@selector(requestWhenInUseAuthorization)]) {
        [self.locationManager requestWhenInUseAuthorization];
    }
    [self.locationManager startUpdatingLocation];
}

- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error {
    
    [self.locationManager stopUpdatingLocation];
    if (error.code == kCLErrorDenied) {
        
    }
    
    NSLog(@"%@", [error localizedDescription]);
}

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations {
    CLLocation* lastLoc = [locations lastObject];
    
    NSLog(@"Found a location.");
    
    if (lastLoc != nil) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        [defaults setDouble:lastLoc.coordinate.latitude forKey:@"LAT"];
        [defaults setDouble:lastLoc.coordinate.longitude forKey:@"LNG"];
        [defaults synchronize];
    }
    
    [[NSNotificationCenter defaultCenter] postNotificationName:@"LOCATION_FOUND" object:nil];
    
    [self.locationManager stopUpdatingLocation];
}


@end
