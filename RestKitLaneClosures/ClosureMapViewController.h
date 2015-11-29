//
//  ClosureMapViewController.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-22.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MapKit/MapKit.h>

@interface ClosureMapViewController : UIViewController <MKMapViewDelegate>
@property (nonatomic) CLLocationCoordinate2D startCoordinate;
@property (nonatomic) CLLocationCoordinate2D endCoordinate;
@property (nonatomic) NSString *viewTitle;

@end
