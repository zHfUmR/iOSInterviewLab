//
//  LabLogViewController.m
//  iOSInterviewLab
//

#import "LabLogViewController.h"
#import "LabDemoItem.h"
#import "LabLogCenter.h"

@interface LabLogViewController () <LabLogCenterObserver>

@property (nonatomic, strong, readonly) LabDemoItem *item;
@property (nonatomic, copy, readonly, nullable) NSString *expectedLogFileBaseName;
@property (nonatomic, strong) UITextView *logTextView;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) NSMutableString *logBuffer;
@property (nonatomic, assign) BOOL hasStarted;

@end

@implementation LabLogViewController

- (instancetype)initWithItem:(LabDemoItem *)item {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _item = item;
        _logBuffer = [NSMutableString string];

        self.title = item.title;
        self.hidesBottomBarWhenPushed = YES;

        Class<LabDemo> demoClass = item.demoClass;
        if (demoClass != Nil) {
            NSString *className = NSStringFromClass(demoClass);
            // 兼容带模块前缀的类名，例如 Module.DemoClass。
            NSString *baseName = [className componentsSeparatedByString:@"."].lastObject;
            if (baseName.length > 0) {
                _expectedLogFileBaseName = [baseName copy];
            }
        }
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupUI];

    if (self.item.demoClass == nil) {
        self.statusLabel.text = [self statusLineWithStatus:@"Demo 待补充"];
        self.logTextView.text = @"该模块已经划分，Demo 将在后续补充。";
        return;
    }

    self.statusLabel.text = [self statusLineWithStatus:@"正在执行 Demo…"];
    [[LabLogCenter sharedCenter] addObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];

    if (self.hasStarted || self.item.demoClass == nil) {
        return;
    }
    self.hasStarted = YES;

    Class<LabDemo> demoClass = self.item.demoClass;
    self.statusLabel.text = [self statusLineWithStatus:@"正在执行 Demo…"];

    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (strongSelf == nil || strongSelf.view.window == nil) {
            return;
        }

        [demoClass runDemo];
        strongSelf.statusLabel.text =
            [strongSelf statusLineWithStatus:@"Demo 已执行，异步日志会继续追加"];
    });
}

- (void)didMoveToParentViewController:(nullable UIViewController *)parent {
    [super didMoveToParentViewController:parent];

    // 退出页面后只保留控制台输出，避免旧的异步日志进入下一个 Demo 的页面。
    if (parent == nil) {
        [[LabLogCenter sharedCenter] removeObserver:self];
    }
}

#pragma mark - LabLogCenterObserver

- (void)logCenter:(LabLogCenter *)logCenter
    didReceiveMessage:(NSString *)message
           sourceFile:(NSString *)sourceFile {
    if (self.expectedLogFileBaseName == nil) {
        return;
    }

    NSString *fileName = sourceFile.lastPathComponent;
    NSString *objcFileName = [self.expectedLogFileBaseName stringByAppendingString:@".m"];
    NSString *swiftFileName = [self.expectedLogFileBaseName stringByAppendingString:@".swift"];
    if (![fileName isEqualToString:objcFileName] &&
        ![fileName isEqualToString:swiftFileName]) {
        return;
    }

    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf appendLogMessage:message];
    });
}

#pragma mark - UI

- (void)setupUI {
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    UILabel *summaryLabel = [[UILabel alloc] init];
    summaryLabel.text = self.item.summary;
    summaryLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    summaryLabel.textColor = [UIColor labelColor];
    summaryLabel.numberOfLines = 0;
    summaryLabel.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *statusLabel = [[UILabel alloc] init];
    statusLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
    statusLabel.textColor = [UIColor secondaryLabelColor];
    statusLabel.numberOfLines = 0;
    statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel = statusLabel;

    UITextView *logTextView = [[UITextView alloc] initWithFrame:CGRectZero];
    logTextView.editable = NO;
    logTextView.selectable = YES;
    logTextView.alwaysBounceVertical = YES;
    logTextView.backgroundColor = [UIColor secondarySystemBackgroundColor];
    logTextView.textColor = [UIColor labelColor];
    logTextView.font = [UIFont monospacedSystemFontOfSize:13.0
                                                   weight:UIFontWeightRegular];
    logTextView.textContainerInset = UIEdgeInsetsMake(12.0, 12.0, 12.0, 12.0);
    logTextView.layer.cornerRadius = 12.0;
    logTextView.clipsToBounds = YES;
    logTextView.translatesAutoresizingMaskIntoConstraints = NO;
    self.logTextView = logTextView;

    [self.view addSubview:summaryLabel];
    [self.view addSubview:statusLabel];
    [self.view addSubview:logTextView];

    UILayoutGuide *safeArea = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [summaryLabel.topAnchor constraintEqualToAnchor:safeArea.topAnchor constant:16.0],
        [summaryLabel.leadingAnchor constraintEqualToAnchor:safeArea.leadingAnchor constant:20.0],
        [summaryLabel.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-20.0],

        [statusLabel.topAnchor constraintEqualToAnchor:summaryLabel.bottomAnchor constant:6.0],
        [statusLabel.leadingAnchor constraintEqualToAnchor:summaryLabel.leadingAnchor],
        [statusLabel.trailingAnchor constraintEqualToAnchor:summaryLabel.trailingAnchor],

        [logTextView.topAnchor constraintEqualToAnchor:statusLabel.bottomAnchor constant:12.0],
        [logTextView.leadingAnchor constraintEqualToAnchor:safeArea.leadingAnchor constant:16.0],
        [logTextView.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-16.0],
        [logTextView.bottomAnchor constraintEqualToAnchor:safeArea.bottomAnchor constant:-16.0],
    ]];
}

- (NSString *)statusLineWithStatus:(NSString *)status {
    if (self.item.questionReferences.length == 0) {
        return status;
    }
    return [NSString stringWithFormat:@"%@ · %@", self.item.questionReferences, status];
}

- (void)appendLogMessage:(NSString *)message {
    if (message == nil) {
        return;
    }

    [self.logBuffer appendString:message];
    [self.logBuffer appendString:@"\n"];
    self.logTextView.text = self.logBuffer;

    if (self.logTextView.text.length > 0) {
        NSRange bottom = NSMakeRange(self.logTextView.text.length - 1, 1);
        [self.logTextView scrollRangeToVisible:bottom];
    }
}

@end
