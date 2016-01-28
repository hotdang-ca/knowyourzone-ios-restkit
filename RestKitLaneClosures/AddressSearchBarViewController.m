//
//  AddressSearchBarViewController.m
//  MapTestLikeDoorDash
//
//  Created by James Perih on 2015-08-04.
//  Copyright (c) 2015 HotDang Interactive. All rights reserved.
//

#import "AddressSearchBarViewController.h"

@interface AddressSearchBarViewController ()
@property (weak, nonatomic) IBOutlet UILabel *foundAddressLabel;
@property (weak, nonatomic) IBOutlet UILabel *foundSnowZoneLetter;
@property (weak, nonatomic) IBOutlet UILabel *snowZoneDescriptionLabel;
@property (weak, nonatomic) IBOutlet UIButton *closeButton;
@property (weak, nonatomic) IBOutlet UILabel *detectedAddressDescriptionLabel;

@end

@implementation AddressSearchBarViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self localize];
    // Do any additional setup after loading the view.
    [self regionWillChange:nil];
}

- (void)localize {
    self.snowZoneDescriptionLabel.text = NSLocalizedString(@"Snow Zone:", nil);
    self.detectedAddressDescriptionLabel.text = NSLocalizedString(@"Detected Address", nil);
}
-(void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    NSLog(@"AddressSearchBarDidAppear");
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(regionWillChange:) name:@"RegionWillChange" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(regionDidChange:) name:@"RegionDidChange" object:nil];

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

- (void)regionWillChange:(NSNotification *)notification {
    _foundAddressLabel.text = NSLocalizedString(@"Searching...", nil);
    _foundAddressLabel.textColor = [UIColor lightGrayColor];
    _foundSnowZoneLetter.text = @"";
}

- (void)regionDidChange:(NSNotification *)notification {
    _foundAddressLabel.text = notification.userInfo[@"newAddress"];
    _foundAddressLabel.textColor = [UIColor darkTextColor];
    
    NSString *snowZoneLetter = notification.userInfo[@"snowZone"] ?: NSLocalizedString(@"There is no snow zone letter assigned here.", nil);
    
    CGFloat fontSize = snowZoneLetter.length < 20 ? 24.0f : 11.0f;
    [_foundSnowZoneLetter setFont:[UIFont fontWithName:_foundSnowZoneLetter.font.fontName size:fontSize]];
    _foundSnowZoneLetter.text = snowZoneLetter;
}

-(IBAction)closeButtonPressed:(id)sender {
    [[NSNotificationCenter defaultCenter] postNotificationName:@"MapViewClosing" object:nil];
}

@end
