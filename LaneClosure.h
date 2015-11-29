//
//  LaneClosure.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-20.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LaneClosure : NSObject
@property (nonatomic, strong) NSString *street;
@property (nonatomic, strong) NSString *update;
@property (nonatomic, strong) NSArray <NSString *> *details;

@end
