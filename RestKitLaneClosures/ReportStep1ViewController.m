//
//  ReportStep1ViewController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-01-28.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "ReportStep1ViewController.h"
#import "ReportStep2ViewController.h"

@interface ReportStep1ViewController ()
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *activityView;
@property (weak, nonatomic) IBOutlet UIButton *firstOption;
@property (weak, nonatomic) IBOutlet UIButton *secondOption;

@property (strong, nonatomic) NSMutableArray *serviceCodes;
@property (strong, nonatomic) NSString *selectedServiceCode;

@end

@implementation ReportStep1ViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    // TODO: make this a managed controller.
    _firstOption.hidden = YES;
    _secondOption.hidden = YES;
    
    [self confirmSnowComplaintEndpoint];
    // Do any additional setup after loading the view.
}

- (void)confirmSnowComplaintEndpoint {
    // check the API for a service name called "Snow Removal" and fetch it's xml
    //
    [self.activityView startAnimating];
    [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:YES];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
    
        NSURL *servicesList = [NSURL URLWithString:@"https://cis.hotdang.ca/311proxy.php?method=services"];
        NSURLSession *session = [NSURLSession sharedSession];
        [[session dataTaskWithURL:servicesList
                completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                    
                    NSError *jsonError;
                    NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data
                                                                         options:kNilOptions
                                                                           error:&jsonError];
                    if (json) {
                        if (!self.serviceCodes) {
                            self.serviceCodes = [NSMutableArray array];
                        }
                        
                        for (NSDictionary *service in json[@"service"]) {
                            NSString *serviceName = service[@"service_name"];
                            
                            if ([serviceName isEqualToString:@"Snow Removal"]) {
                                [self.serviceCodes addObject:service];
                            } else if ([serviceName isEqualToString:@"Sanding"]) {
                                [self.serviceCodes addObject:service];
                            }
                        }
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            // set up selection with service codes
                            [self setupWithServices:self.serviceCodes];
                            [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:NO];
                            [self.activityView stopAnimating];
                        });
                    }
                    // TODO: need more error stuff
                }] resume];
    });
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)setupWithServices:(NSMutableArray *)services {
    NSInteger count = 0;
    
    for (NSDictionary *service in services) {
        UIButton *buttonToChange = count == 0 ? _firstOption : _secondOption;
        [buttonToChange setTitle:service[@"description"] forState:UIControlStateNormal];
        buttonToChange.hidden = NO;
        
        count++;
    }
}

- (IBAction)firstButtonTapped:(id)sender {
    NSDictionary *dictionary = self.serviceCodes[0];
    self.selectedServiceCode = dictionary[@"service_code"];
    [self performSegueWithIdentifier:@"ToStepTwo" sender:self];
}

- (IBAction)secondButtonTapped:(id)sender {
    NSDictionary *dictionary = self.serviceCodes[1];
    self.selectedServiceCode = dictionary[@"service_code"];
    [self performSegueWithIdentifier:@"ToStepTwo" sender:self];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if (!_selectedServiceCode) {
        return;
    }
    
    if ([segue.identifier isEqualToString:@"ToStepTwo"]) {
        ReportStep2ViewController *step2vc = (ReportStep2ViewController *)segue.destinationViewController;
        step2vc.serviceCode = self.selectedServiceCode;
    }
}

- (IBAction)cancelPressed:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
