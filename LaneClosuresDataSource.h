//
//  LaneClosuresDataSource.h
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-20.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import <Foundation/Foundation.h>
@class LaneClosureObject;
@class LaneClosure;

@interface LaneClosuresDataSource : NSObject

@property (strong, nonatomic, readonly) LaneClosureObject *dataSource;
-(instancetype) initWithData:(LaneClosureObject *)data;

-(NSString *)dataTitle;
-(NSString *)disclaimer;
-(NSString *)lastUpdated;
-(NSArray <LaneClosure *> *)closures;

+(void)refresh:(void (^)(NSArray *data))success;

@end
