//
//  LabSection.h
//  iOSInterviewLab
//
//  列表页中的一个分组，例如“内存管理”“Runtime”“Swift 并发”。
//

#import <Foundation/Foundation.h>

@class LabDemoItem;

NS_ASSUME_NONNULL_BEGIN

@interface LabSection : NSObject

@property (nonatomic, copy, readonly) NSString *title;
@property (nonatomic, copy, readonly) NSArray<LabDemoItem *> *items;

+ (instancetype)sectionWithTitle:(NSString *)title
                           items:(NSArray<LabDemoItem *> *)items;

@end

NS_ASSUME_NONNULL_END
