//
//  ViewController.h
//  KnowYourZone
//
//  Created by James Perih on 2015-02-19.
//  Copyright (c) 2015 Hot Dang Interactive. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MapPickerViewController.h"

@interface ZoneViewController : UIViewController <MapPickerDelegate>
- (IBAction)findMyZoneAgain:(id)sender;
@property (nonatomic, strong) NSMutableArray *snowZones;

@end

