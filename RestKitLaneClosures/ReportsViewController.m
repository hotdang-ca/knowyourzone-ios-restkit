//
//  ReportsViewController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-01-28.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "ReportsViewController.h"
#import "ReportTableViewCell.h"

@interface ReportsViewController () <UITableViewDelegate, UITableViewDataSource>
@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (strong, nonatomic) UIImageView *tableBackgroundImageView;
@end

@implementation ReportsViewController
static NSString *reportCell = @"ReportCell";

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

-(NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return @"My 311 Reports";
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSInteger numberOfRows = 0;
    
    if (numberOfRows < 1) {
        UILabel *noItemsLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 320, 240)];
        noItemsLabel.text = @"No reports to view";
        noItemsLabel.font = [UIFont fontWithName:@"Avenir-Black" size:18.0];
        noItemsLabel.textAlignment = NSTextAlignmentCenter;
        
        self.tableView.backgroundView = noItemsLabel;
    } else {
        self.tableView.backgroundView = nil;
    }

    return numberOfRows;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ReportTableViewCell *cell = (ReportTableViewCell *)[tableView dequeueReusableCellWithIdentifier:reportCell];
    cell.titleLabel.text = @"Some sort of title.";
    
    return cell;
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
