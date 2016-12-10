//
//  ViewController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-20.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import "ClosuresViewController.h"
#import "LaneClosuresDataSource.h"
#import "LaneClosureObject.h"
#import "LaneClosure.h"

#import "LaneClosureCell.h"

#import "ClosureMapViewController.h"

#import <Crashlytics/Crashlytics.h>

@interface ClosuresViewController () {
    LaneClosuresDataSource *dataSource;
    CLLocationCoordinate2D firstPointOnMap;
    CLLocationCoordinate2D lastPointOnMap;
    NSString *mapTitle;
}

@property (nonatomic, strong) NSArray <LaneClosure *> *closures;
@property (nonatomic, weak) IBOutlet UILabel *laneClosureTitleLabel;
@property (nonatomic, weak) IBOutlet UITextView *laneClosureDisclaimerTextView;
@property (nonatomic, weak) IBOutlet UILabel *laneClosureLastUpdatedLabel;

@property (nonatomic) CLGeocoder *geocoder;

@end

@implementation ClosuresViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self refreshDataSource];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [Answers logCustomEventWithName:@"TriedAgainTapped" customAttributes:nil];

}
- (IBAction)refreshButtonPressed:(id)sender {
    [Answers logCustomEventWithName:@"RefreshPressed" customAttributes:nil];

    [self.memoryStorage setItems:@[] forSectionIndex:0];
    [self refreshDataSource];
}

- (void)refreshDataSource {
    [LaneClosuresDataSource refresh:^(NSArray *data) {
        if ([[data firstObject] isKindOfClass:LaneClosureObject.class]) {
            
            dataSource = [[LaneClosuresDataSource alloc] initWithData:[data firstObject]];
            
            self.laneClosureTitleLabel.text = dataSource.dataTitle;
            self.laneClosureDisclaimerTextView.text = dataSource.disclaimer;
            self.laneClosureLastUpdatedLabel.text = dataSource.lastUpdated;
            
            [self configureCells];
        }
    }];
}
- (void)configureCells {
    [self registerCellClass:[LaneClosureCell class] forModelClass:[LaneClosure class]];
    [self.memoryStorage addItems:dataSource.closures];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (CGSize)collectionView:(UICollectionView *)collectionView
                  layout:(UICollectionViewLayout *)collectionViewLayout
  sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    id cell = [self.collectionView cellForItemAtIndexPath:indexPath];
    
    if ([cell isKindOfClass:LaneClosureCell.class]) {
        return CGSizeMake(self.collectionView.frame.size.width - 20, 180.0f);
    }
    
    return CGSizeMake(self.collectionView.frame.size.width - 20, 180.0f);
    
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    [self.collectionView performBatchUpdates:nil completion:nil];
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    
    LaneClosureCell *cell = (LaneClosureCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
    NSString *title = cell.streetLabel.text;
    NSString *location = cell.locationLabel.text;

    [Answers logCustomEventWithName:@"TappedItem" customAttributes:@{@"location": [NSString stringWithFormat:@"%@, %@", title, location]}];

    NSString *rawLocation = [[[[[title stringByReplacingOccurrencesOfString:@" Westbound" withString:@""] stringByReplacingOccurrencesOfString:@" Eastbound" withString:@""] stringByReplacingOccurrencesOfString:@" Southbound" withString:@""] stringByReplacingOccurrencesOfString:@" Northbound" withString:@""] stringByReplacingOccurrencesOfString:@"&" withString:@""];
    
    if ([location containsString:@"At"]) {
        // location is a single point
        
        NSString *firstSubpoint = [[location componentsSeparatedByString:@"At "] lastObject];
        
        NSString *firstPoint = [NSString stringWithFormat:@"%@ & %@, Winnipeg", rawLocation, firstSubpoint];
        
        [_geocoder geocodeAddressString:firstPoint completionHandler:^(NSArray<CLPlacemark *> * _Nullable placemarks, NSError * _Nullable error) {
            if ([placemarks count] > 0) {
                CLPlacemark *firstLocation = (CLPlacemark *)[placemarks firstObject];
                
                CLLocationCoordinate2D firstCoordinates = firstLocation.location.coordinate;
                firstPointOnMap = firstCoordinates;
                lastPointOnMap = kCLLocationCoordinate2DInvalid;
                [self performSegueWithIdentifier:@"closureDetailSegue" sender:self];
                
            }
        }];
        
    } else if ([location containsString:@"to"]) {
        // location is two points
        if (!mapTitle) {
            mapTitle = [[NSString alloc] init];
        }
        
        mapTitle = location;
        
        NSString *firstSubpoint = [[location componentsSeparatedByString:@" to "] firstObject];
        NSString *lastSubpoint = [[location componentsSeparatedByString:@" to "] lastObject];
        
        NSString *firstPoint = [NSString stringWithFormat:@"%@ & %@, Winnipeg", rawLocation, firstSubpoint];
        NSString *lastPoint = [NSString stringWithFormat:@"%@ & %@, Winnipeg", rawLocation, lastSubpoint];
        
        
        if (!self.geocoder) {
            self.geocoder = [[CLGeocoder alloc] init];
        }
        
        [_geocoder geocodeAddressString:firstPoint completionHandler:^(NSArray<CLPlacemark *> * _Nullable placemarks, NSError * _Nullable error) {
            if ([placemarks count] > 0) {
                CLPlacemark *firstLocation = (CLPlacemark *)[placemarks firstObject];
                
                CLLocationCoordinate2D firstCoordinates = firstLocation.location.coordinate;
            
                [_geocoder geocodeAddressString:lastPoint completionHandler:^(NSArray<CLPlacemark *> * _Nullable placemarks, NSError * _Nullable error) {
                    
                    CLPlacemark *lastLocation = (CLPlacemark *)[placemarks firstObject];
                    
                    CLLocationCoordinate2D lastCoordinates = lastLocation.location.coordinate;
                    
                    firstPointOnMap = firstCoordinates;
                    lastPointOnMap = lastCoordinates;
                    
                    [Answers logCustomEventWithName:@"GeocodedPoint" customAttributes:@{@"firstPoint": [NSString stringWithFormat:@"%4.8f, %4.8f", firstPointOnMap.latitude, firstPointOnMap.longitude],@"lastPoint": [NSString stringWithFormat:@"%4.8f, %4.8f", lastPointOnMap.latitude, lastPointOnMap.longitude]}];

                    // title is
                    [self performSegueWithIdentifier:@"closureDetailSegue" sender:self];
                    // NOW perform the segue

                }];
            }
        }];
//        [_geocoder reverseGeocodeLocation:self.lastLocation completionHandler:^(NSArray<CLPlacemark *> * _Nullable placemarks, NSError * _Nullable error) {
//            
//                if (self.delegate) {
//                    [delegate locationDescriptionFoundWithData:placemarks[0].addressDictionary];
//                }
//            }
//        }];

        
        NSLog(@"Need coordinates for:\n%@\n%@", firstPoint, lastPoint);
        
    } else {
        // it's something else... maybe use the main address point
    }
}

-(void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"closureDetailSegue"]) {
        ClosureMapViewController *mapViewController = (ClosureMapViewController *)segue.destinationViewController;
        mapViewController.startCoordinate = firstPointOnMap;
        mapViewController.endCoordinate = lastPointOnMap;
        
        mapViewController.viewTitle = mapTitle;
        
        [Answers logCustomEventWithName:@"MapSegue" customAttributes:nil];

    }
}
@end
