//
//  FavoriteDetailsViewController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-10-24.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "FavoriteDetailsViewController.h"
#import "SnowZone.h"

@interface FavoriteDetailsViewController ()
@property (weak, nonatomic) IBOutlet UILabel *snowZoneIsLabel;
@property (weak, nonatomic) IBOutlet UILabel *addressLabel;
@property (weak, nonatomic) IBOutlet UILabel *zoneLetterLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *zoneLetterSpacingHeight;
@property (weak, nonatomic) IBOutlet UILabel *zoneElectoralZoneLabel;
@end

@implementation FavoriteDetailsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    NSLog(@"%@", self.snowZone);
    // Do any additional setup after loading the view.
    
    _zoneLetterLabel.text = _snowZone.snowZone;
    _zoneLetterLabel.font = [UIFont fontWithName:_zoneLetterLabel.font.fontName size:_snowZone.snowZone.length > 3 ? 18.0 : 120.0];
    
    _zoneLetterSpacingHeight.constant = (_snowZone.snowZone.length > 3 ? 8.0 : -33.0);
    
    _addressLabel.text = _snowZone.nearAddress;
    _zoneElectoralZoneLabel.text = [_snowZone.electoralWard uppercaseString];
    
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
