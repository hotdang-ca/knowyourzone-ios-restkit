//
//  FavoritesViewController.m
//  RestKitLaneClosures
//
//  Created by James Perih on 2016-10-24.
//  Copyright © 2016 Hot Dang Interactive. All rights reserved.
//

#import "FavoritesViewController.h"
#import "FavoritesDataSource.h"
#import "SnowZone.h"
#import "FavoriteDetailsViewController.h"

@interface FavoritesViewController ()
@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (strong, nonatomic) NSArray *dataSource;
@end

@implementation FavoritesViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    _dataSource = [[FavoritesDataSource sharedFavorites] allFavourites];
    
    // Do any additional setup after loading the view.
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    _dataSource = [[FavoritesDataSource sharedFavorites] allFavourites];
    [self.tableView reloadData];
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [_dataSource count];
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    SnowZone *zone = [_dataSource objectAtIndex:indexPath.row];
    UITableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"ZoneCell" forIndexPath:indexPath];
    
    if (zone && cell) {
        cell.textLabel.text = [NSString stringWithFormat:@"Snow Zone: %@", (zone.snowZone.length < 3 ? zone.snowZone : @"No snow zone for this address.")];
        cell.detailTextLabel.text = zone.nearAddress;
    }
    
    return cell;
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    SnowZone *zone = [_dataSource objectAtIndex:self.tableView.indexPathForSelectedRow.row];
    
    FavoriteDetailsViewController *detailsVC = (FavoriteDetailsViewController *)[segue destinationViewController];
    detailsVC.snowZone = zone;
    
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}

@end
