//
//  LabInteropProbe.h
//  iOSInterviewLab
//
//  用于 Swift 与 Objective-C 混编 Demo 的 Objective-C 探针。
//
//  Swift 通过桥接头看到本类；LabInteropProbe 是 SwiftObjCInteropDemo 的 ObjC 调用目标。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface LabInteropProbe : NSObject

@property (nonatomic, copy) NSString *name;
@property (nonatomic, assign) NSInteger count;

- (instancetype)initWithName:(NSString *)name NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

- (NSString *)greeting;
- (void)increment;

@end

NS_ASSUME_NONNULL_END
