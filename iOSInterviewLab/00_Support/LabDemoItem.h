//
//  LabDemoItem.h
//  iOSInterviewLab
//
//  列表页中的一行：既可以是已经实现的 Demo 类，也可以是按题库划分出的待补充模块。
//

#import <Foundation/Foundation.h>
#import "LabDemo.h"

NS_ASSUME_NONNULL_BEGIN

@interface LabDemoItem : NSObject

/// 行标题。
@property (nonatomic, copy, readonly) NSString *title;

/// 一句话说明这一行要解决什么问题。
@property (nonatomic, copy, readonly) NSString *summary;

/// 对应的题库题号，例如 "Q318 / Q323"。
@property (nonatomic, copy, readonly) NSString *questionReferences;

/// 已实现的 Demo 类；待补充的模块为 nil。
@property (nonatomic, strong, readonly, nullable) Class<LabDemo> demoClass;

+ (instancetype)itemWithDemoClass:(Class<LabDemo>)demoClass
               questionReferences:(NSString *)questionReferences;

+ (instancetype)itemWithTitle:(NSString *)title
                      summary:(NSString *)summary
           questionReferences:(NSString *)questionReferences;

- (BOOL)isImplemented;

/// 列表副标题：题号 + 状态 + 说明。
- (NSString *)displaySubtitle;

@end

NS_ASSUME_NONNULL_END
