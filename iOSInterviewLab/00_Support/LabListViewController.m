//
//  LabListViewController.m
//  iOSInterviewLab
//

#import "LabListViewController.h"
#import "LabDemoItem.h"

@interface LabListViewController () <UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray<LabSection *> *sections;

@end

@implementation LabListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.sections = [self makeSections];
    [self setupUI];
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

    // 已实现的 Demo 可以点击执行；待补充模块点击后只提示，不执行。
    cell.accessoryType = item.isImplemented
        ? UITableViewCellAccessoryDisclosureIndicator
        : UITableViewCellAccessoryNone;

    return cell;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    LabDemoItem *item = self.sections[indexPath.section].items[indexPath.row];

    if (item.demoClass == nil) {
        NSString *message = [NSString stringWithFormat:@"%@\n\n该模块已经划分，Demo 将在后续补充。",
                                                     item.summary];
        [self showAlertWithTitle:@"Demo 待补充" message:message];
        return;
    }

    Class<LabDemo> demoClass = item.demoClass;

    NSLog(@"\n==================== %@ ====================", [demoClass demoTitle]);
    [demoClass runDemo];
    NSLog(@"==================== End ====================\n");

    // 某些 Demo 需要自己展示界面，例如 UIViewController 生命周期实验。
    // 这时首页不再弹出完成提示，避免和 Demo 自己的 present 冲突。
    BOOL presentsOwnUI = NO;
    if ([demoClass respondsToSelector:@selector(demoPresentsOwnUI)]) {
        presentsOwnUI = [demoClass demoPresentsOwnUI];
    }
    if (presentsOwnUI) {
        return;
    }

    NSString *message = [NSString stringWithFormat:@"%@\n\n请查看 Xcode 控制台输出。",
                                                     [demoClass demoSummary]];
    [self showAlertWithTitle:@"Demo 已执行" message:message];
}

#pragma mark - Alert

- (void)showAlertWithTitle:(NSString *)title message:(NSString *)message {
    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:title
                                            message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"好"
                                              style:UIAlertActionStyleDefault
                                            handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
