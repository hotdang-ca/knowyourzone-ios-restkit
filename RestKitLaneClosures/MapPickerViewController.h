//
//  MapPickerViewController.h
//  MapTestLikeDoorDash
//
//  Created by James Perih on 2015-08-04.
//  Copyright (c) 2015 HotDang Interactive. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MapKit/MapKit.h>
#import <CoreLocation/CoreLocation.h>
#import "SnowZone.h"

@class SnowZone;

@protocol MapPickerDelegate <NSObject>
-(void)mapPickerDidPickZone:(SnowZone *)zone andLocation:(CLLocation *)location;
@end

@interface MapPickerViewController : UIViewController <MKMapViewDelegate,CLLocationManagerDelegate>
@property (weak) id<MapPickerDelegate> delegate;
@property (nonatomic) CLLocationCoordinate2D initialCoordinates;
@property (nonatomic) NSString *initialAddress;
@property kSeason season;

@end

