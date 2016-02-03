//
//  ReportStep2ViewController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-01-28.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "ReportStep2ViewController.h"

#define Step2ApiEndpoint @"https://cis.hotdang.ca/311proxy.php?method=service_format&service_id=%@"

@interface ReportStep2ViewController ()
@property (weak, nonatomic) UIActivityIndicatorView *activityIndicator;
@property (strong, nonatomic) NSArray *options;
@property (strong, nonatomic) NSString *optionKey;


@end

@implementation ReportStep2ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
}

- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    NSLog(@"Service Code: %@", self.serviceCode);
    
    [self confirmSnowComplaintParams];
}

- (void) confirmSnowComplaintParams {
    [_activityIndicator startAnimating];
    [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:YES];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        
        NSURL *serviceParams = [NSURL URLWithString:[NSString stringWithFormat:Step2ApiEndpoint, self.serviceCode]];
        
        NSURLSession *session = [NSURLSession sharedSession];
        [[session dataTaskWithURL:serviceParams
                completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                    
                    NSError *jsonError;
                    NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data
                                                                         options:kNilOptions
                                                                           error:&jsonError];
                    if (json && [json[@"service_code"] isEqualToString:self.serviceCode]) {
                        
                        for (NSDictionary *attribute in json[@"attributes"][@"attribute"]) {
                            
                            if ([attribute[@"code"] isEqualToString:@"chs_specifics"]) {
                                self.locations = attribute[@"values"][@"value"];
                                
                            }
                        }
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:NO];
                            [self.activityIndicator stopAnimating];
                        });
                    } else {
                        // it's not the right one...
                    }
                    // TODO: need more error stuff
                }] resume];
        
        
    });

    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
