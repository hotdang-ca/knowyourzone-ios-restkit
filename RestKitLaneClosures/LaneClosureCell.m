//
//  LaneClosureCellCollectionViewCell.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-20.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import "LaneClosureCell.h"
#import "LaneClosure.h"

@interface LaneClosureCell ()

@end

@implementation LaneClosureCell
-(void)updateWithModel:(id)model {
    LaneClosure *closure = (LaneClosure *)model;
    
    self.contentView.backgroundColor = [UIColor whiteColor];
    self.streetLabel.text = closure.street;

    self.locationLabel.text = closure.details[0];
    self.durationLabel.text = [closure.details[1] stringByReplacingOccurrencesOfString:@"Expected Duration: " withString:@""];
    self.detailsLabel.text = closure.details[2];
    
    if (closure.update) {
        self.lastUpdatedLabel.text = closure.update;
        self.lastUpdatedLabel.alpha = 1.0;
    } else {
        self.lastUpdatedLabel.text = @"";
        self.lastUpdatedLabel.alpha = 0;
    }
    
    self.contentView.layer.cornerRadius = 4.0f;
    self.contentView.clipsToBounds = YES;
    self.contentView.layer.borderColor = [UIColor blackColor].CGColor;
    self.contentView.layer.borderWidth = 2.0f;
    
}

@end
