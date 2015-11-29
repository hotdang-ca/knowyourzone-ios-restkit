//
//  Pin.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-22.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import <UIKit/UIKit.h>
@import MapKit;

@interface Pin : NSObject <MKAnnotation>

@property (nonatomic, readonly) CLLocationCoordinate2D coordinate;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *subtitle;

- (id)initWithCoordinate:(CLLocationCoordinate2D)newCoordinate;

@end
