//
//  LabSection.m
//  iOSInterviewLab
//

#import "LabSection.h"
#import "LabDemoItem.h"

@interface LabSection ()

@property (nonatomic, copy, readwrite) NSString *title;
@property (nonatomic, copy, readwrite) NSArray<LabDemoItem *> *items;

@end

@implementation LabSection

+ (instancetype)sectionWithTitle:(NSString *)title
                           items:(NSArray<LabDemoItem *> *)items {
    LabSection *section = [[self alloc] init];
    section.title = title;
    section.items = items ?: @[];
    return section;
}

@end
