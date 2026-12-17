//
//  LabListViewController.m
//  iOSInterviewLab
//

#import "LabListViewController.h"
#import "LabDemoItem.h"
#import "LabLogViewController.h"

@interface LabListViewController () <UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray<LabSection *> *sections;

@end

@implementation LabListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.sections = [self makeSections];
    [self setupUI];

    self.navigationItem.title = [self pageTitle];
    self.navigationItem.backButtonTitle = @"返回";
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

    // 列表页使用自定义标题，导航栏只在日志详情页显示。
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

#pragma mark - Override Points

- (NSString *)pageTitle {
    return @"iOSInterviewLab";
}

- (NSString *)pageSubtitle {
    return @"";
}

- (NSArray<LabSection *> *)makeSections {
    return @[];
}

#pragma mark - Setup

- (void)setupUI {
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = [self pageTitle];
    titleLabel.font = [UIFont systemFontOfSize:28 weight:UIFontWeightBold];
    titleLabel.textColor = [UIColor labelColor];
    titleLabel.adjustsFontSizeToFitWidth = YES;
    titleLabel.minimumScaleFactor = 0.8;
    titleLabel.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *subtitleLabel = [[UILabel alloc] init];
    subtitleLabel.text = [self pageSubtitle];
    subtitleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
    subtitleLabel.textColor = [UIColor secondaryLabelColor];
    subtitleLabel.numberOfLines = 0;
    subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;

    UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectZero
                                                          style:UITableViewStyleInsetGrouped];
    tableView.dataSource = self;
    tableView.delegate = self;
    tableView.rowHeight = UITableViewAutomaticDimension;
    tableView.estimatedRowHeight = 68.0;
    tableView.translatesAutoresizingMaskIntoConstraints = NO;

    [self.view addSubview:titleLabel];
    [self.view addSubview:subtitleLabel];
    [self.view addSubview:tableView];
    self.tableView = tableView;

    UILayoutGuide *safeArea = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [titleLabel.topAnchor constraintEqualToAnchor:safeArea.topAnchor constant:12.0],
        [titleLabel.leadingAnchor constraintEqualToAnchor:safeArea.leadingAnchor constant:20.0],
        [titleLabel.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-20.0],

        [subtitleLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:4.0],
        [subtitleLabel.leadingAnchor constraintEqualToAnchor:titleLabel.leadingAnchor],
        [subtitleLabel.trailingAnchor constraintEqualToAnchor:titleLabel.trailingAnchor],

        [tableView.topAnchor constraintEqualToAnchor:subtitleLabel.bottomAnchor constant:8.0],
        [tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [tableView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
    ]];
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return (NSInteger)self.sections.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.sections[section].items.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sections[section].title;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"LabDemoCell";

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
                                      reuseIdentifier:cellIdentifier];
    }

    LabDemoItem *item = self.sections[indexPath.section].items[indexPath.row];

    cell.textLabel.text = item.title;
    cell.textLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    cell.textLabel.textColor = item.isImplemented
        ? [UIColor labelColor]
        : [UIColor secondaryLabelColor];

    cell.detailTextLabel.text = [item displaySubtitle];
    cell.detailTextLabel.numberOfLines = 0;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];

    // 所有条目都进入详情页；已实现的 Demo 会在详情页内自动执行。
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

    return cell;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    LabDemoItem *item = self.sections[indexPath.section].items[indexPath.row];

    LabLogViewController *logViewController =
        [[LabLogViewController alloc] initWithItem:item];
    [self.navigationController pushViewController:logViewController animated:YES];
}

@end
