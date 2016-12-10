//
//  ClosureMapViewController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-22.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import "ClosureMapViewController.h"
#import "Pin.h"

#import <Crashlytics/Crashlytics.h>

@interface ClosureMapViewController ()
@property (weak, nonatomic) IBOutlet MKMapView *mapView;

@property (nonatomic, strong) NSMutableArray *allPins;
@property (nonatomic, strong) MKPolylineView *lineView;
@property (nonatomic, strong) MKPolyline *polyline;
@end

@implementation ClosureMapViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.viewTitle;
    self.mapView.delegate = self;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    [Answers logCustomEventWithName:@"MapLoaded" customAttributes:nil];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self addPinsForCoordinates];
    });

}
- (void)addPinsForCoordinates {
        // and add it to our view and our array
    
//    if (CLLocationCoordinate2DIsValid(_startCoordinate)) {
        Pin *startCoordinatePin = [[Pin alloc] initWithCoordinate:_startCoordinate];
        [self.mapView addAnnotation:startCoordinatePin];
        [self.allPins addObject:startCoordinatePin];
//    }
    
//    if (CLLocationCoordinate2DIsValid(_endCoordinate)) {
        Pin *endCoordinatePin = [[Pin alloc] initWithCoordinate:_endCoordinate];
        [self.mapView addAnnotation:endCoordinatePin];
        [self.allPins addObject:endCoordinatePin];
//    }
    
    self.allPins = @[startCoordinatePin, endCoordinatePin].mutableCopy;
    [self.mapView setRegion:MKCoordinateRegionMake(_startCoordinate, MKCoordinateSpanMake(0.015, 0.015))];
    
    [self drawLines:self];
}


- (IBAction)drawLines:(id)sender {
    
    [Answers logCustomEventWithName:@"DrawedLines" customAttributes:nil];

    // HACK: for some reason this only updates the map view every other time
    // and because life is too frigging short, let's just call it TWICE
    
    [self drawLineSubroutine];
    [self drawLineSubroutine];
}

- (MKOverlayView *)mapView:(MKMapView *)mapView viewForOverlay:(id<MKOverlay>)overlay {
    return self.lineView;
}

- (void)drawLineSubroutine {
    
    [self.mapView removeOverlay:self.polyline];
    
    if (CLLocationCoordinate2DIsValid(self.endCoordinate) && CLLocationCoordinate2DIsValid(self.startCoordinate)) {
        // create an array of coordinates from allPins
        CLLocationCoordinate2D coordinates[self.allPins.count];
        int i = 0;
        for (Pin *currentPin in self.allPins) {
            coordinates[i] = currentPin.coordinate;
            i++;
        }
        
        // create a polyline with all cooridnates
        MKPolyline *polyline = [MKPolyline polylineWithCoordinates:coordinates count:self.allPins.count];
        [self.mapView addOverlay:polyline];
        self.polyline = polyline;
        
        // create an MKPolylineView and add it to the map view
        self.lineView = [[MKPolylineView alloc] initWithPolyline:self.polyline];
        self.lineView.strokeColor = [UIColor redColor];
        self.lineView.lineWidth = 5;
    }
}
@end
