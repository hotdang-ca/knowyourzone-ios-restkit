//
//  ViewController.h
//  KnowYourZone
//
//  Created by James Perih on 2015-02-19.
//  Copyright (c) 2015 Hot Dang Interactive. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MapPickerViewController.h"

typedef NS_ENUM(NSUInteger, kSeason) {
    kSeasonWinter = 0,
    kSeasonSummer = 1
};

@interface ZoneViewController : UIViewController <MapPickerDelegate>
- (IBAction)findMyZoneAgain:(id)sender;


@end

