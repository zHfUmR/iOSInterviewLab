//
//  LabDemoItem.m
//  iOSInterviewLab
//

#import "LabDemoItem.h"

@interface LabDemoItem ()

@property (nonatomic, copy, readwrite) NSString *title;
@property (nonatomic, copy, readwrite) NSString *summary;
@property (nonatomic, copy, readwrite) NSString *questionReferences;
@property (nonatomic, strong, readwrite, nullable) Class<LabDemo> demoClass;

@end

@implementation LabDemoItem

+ (instancetype)itemWithDemoClass:(Class<LabDemo>)demoClass
               questionReferences:(NSString *)questionReferences {
    LabDemoItem *item = [[self alloc] init];
    item.title = [demoClass demoTitle];
    item.summary = [demoClass demoSummary];
    item.questionReferences = questionReferences ?: @"";
    item.demoClass = demoClass;
    return item;
}

+ (instancetype)itemWithTitle:(NSString *)title
                      summary:(NSString *)summary
           questionReferences:(NSString *)questionReferences {
    LabDemoItem *item = [[self alloc] init];
    item.title = title;
    item.summary = summary;
    item.questionReferences = questionReferences ?: @"";
    item.demoClass = nil;
    return item;
}

- (BOOL)isImplemented {
    return self.demoClass != nil;
}

- (NSString *)displaySubtitle {
    NSMutableArray<NSString *> *parts = [NSMutableArray array];

    if (self.questionReferences.length > 0) {
        [parts addObject:self.questionReferences];
    }

    if (!self.isImplemented) {
        [parts addObject:@"待补充"];
    }

    if (self.summary.length > 0) {
        [parts addObject:self.summary];
    }

    return [parts componentsJoinedByString:@" · "];
}

@end
