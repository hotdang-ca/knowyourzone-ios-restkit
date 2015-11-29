//
//  LaneClosureObject.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-20.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import <Foundation/Foundation.h>
@class LaneClosure;

@interface LaneClosureObject : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *lastUpdated;
@property (nonatomic, copy) NSString *disclaimer;
@property (nonatomic, copy) NSOrderedSet<LaneClosure *> *laneClosures;

@end
