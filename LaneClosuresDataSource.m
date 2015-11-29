//
//  LaneClosuresDataSource.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2015-11-20.
//  Copyright © 2015 Hot Dang Interactive. All rights reserved.
//

#import "LaneClosuresDataSource.h"
#import "LaneClosureObject.h"
#import "LaneClosure.h"

#import <RestKit.h>

@interface LaneClosuresDataSource ()
@property (strong, nonatomic, readwrite) LaneClosureObject *dataSource;
@end

@implementation LaneClosuresDataSource

-(instancetype)initWithData:(LaneClosureObject *)data {
    self = [super init];
    if (self) {
        self.dataSource = data;
    }
    return self;
}

-(NSString *)dataTitle {
    return self.dataSource.title;
}

-(NSString *)disclaimer {
    return self.dataSource.disclaimer;
}

-(NSString *)lastUpdated {
    return self.dataSource.lastUpdated;
}

-(NSArray <LaneClosure *> *)closures {
    return self.dataSource.laneClosures.array;
}

+(void)refresh:(void (^)(NSArray *data))success {
    RKObjectMapping *mainObjectMapping = [RKObjectMapping mappingForClass:[LaneClosureObject class]];
    [mainObjectMapping addAttributeMappingsFromDictionary:@{
                                                            @"title": @"title",
                                                            @"lastUpdated": @"lastUpdated",
                                                            @"disclaimer":  @"disclaimer"
                                                            }];
    
    RKObjectMapping *innerItemMapping = [RKObjectMapping mappingForClass:[LaneClosure class]];
    [innerItemMapping addAttributeMappingsFromDictionary:@{
                                                           @"street": @"street",
                                                           @"update": @"update",
                                                           @"details": @"details"
                                                           }];
    
    [mainObjectMapping addPropertyMapping:[RKRelationshipMapping relationshipMappingFromKeyPath:@"closures"
                                                                                      toKeyPath:@"laneClosures"
                                                                                    withMapping:innerItemMapping]];
    
    
    RKResponseDescriptor *responseDescriptor = [RKResponseDescriptor responseDescriptorWithMapping:mainObjectMapping method:RKRequestMethodAny pathPattern:nil keyPath:nil statusCodes:nil];
    
    NSURL *url = [NSURL URLWithString:@"http://direct.hotdang.ca/comps/cis/lane_closures.php"];
    
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    RKObjectRequestOperation *operation = [[RKObjectRequestOperation alloc] initWithRequest:request responseDescriptors:@[responseDescriptor]];
    [operation setCompletionBlockWithSuccess:^(RKObjectRequestOperation *operation, RKMappingResult *result) {
        success(result.array);
    } failure:nil];
    [operation start];
}
@end
