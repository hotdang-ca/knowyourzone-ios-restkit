//
//  Pin.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-22.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import "Pin.h"

@implementation Pin

-(instancetype)initWithCoordinate:(CLLocationCoordinate2D)newCoordinate {
    self = [super init];
    if (self) {
        _coordinate = newCoordinate;
        _title = @"Hello";
        _subtitle = @"Are you still there?";
    }
    return self;
}

@end
