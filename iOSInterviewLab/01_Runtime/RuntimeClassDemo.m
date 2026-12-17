//
//  RuntimeClassDemo.m
//  iOSInterviewLab
//
//  这一组要回答三个问题：
//  1. 实例对象的 isa 指向谁？
//  2. 类对象的 isa 指向谁？
//  3. 类对象和元类对象的 superclass 链分别怎么走？
//
//  先记住结论：
//  - 实例对象（instance）的 isa 指向类对象（class object）。
//  - 类对象的 isa 指向元类对象（metaclass）。
//  - 元类对象的 isa 指向根元类（root metaclass）；根元类的 isa 指向自己。
//  - 类对象的 superclass 链：子类 -> 父类 -> ... -> 根类 -> nil。
//  - 元类对象的 superclass 链：子类元类 -> 父类元类 -> ... -> 根元类 -> 根类 -> nil。
//
//  方法存放位置：
//  - 实例方法存放在类对象的方法列表里；
//  - 类方法存放在元类对象的方法列表里。
//
//  需要区分：
//  - [obj class] 返回对象的类对象；
//  - object_getClass(obj) 返回对象 isa 指向的真实类对象；
//  - object_getClass(cls) 返回类对象 isa 指向的元类对象。
//  一般情况下 [obj class] 和 object_getClass(obj) 相同，但 KVO 动态子类等场景
//  下 [obj class] 可能被重写，二者就会出现区别。
//

#import "RuntimeClassDemo.h"
#import "../00_Support/LabLogCenter.h"
#import <objc/runtime.h>

#pragma mark - Helper Classes

@interface RuntimePerson : NSObject

- (void)sayHello;

@end

@implementation RuntimePerson

- (void)sayHello {
    LabLog(@"RuntimePerson sayHello");
}

@end

@interface RuntimeStudent : RuntimePerson
@end

@implementation RuntimeStudent
@end

#pragma mark - Helper Functions

/// 打印从 startClass 开始，沿 superclass 一直走到 nil 的链。
static void PrintClassChain(Class startClass, NSString *title) {
    LabLog(@"    %@", title);

    Class currentClass = startClass;
    while (currentClass != Nil) {
        Class superclass = class_getSuperclass(currentClass);

        LabLog(@"        %s (isMeta=%s) -> %s",
              class_getName(currentClass),
              class_isMetaClass(currentClass) ? "YES" : "NO",
              superclass ? class_getName(superclass) : "nil");

        currentClass = superclass;
    }
}


@implementation RuntimeClassDemo

+ (NSString *)demoTitle {
    return @"isa、Class 与 MetaClass";
}

+ (NSString *)demoSummary {
    return @"对象 -> 类对象 -> 元类，以及 class / superclass 的实际指向";
}

+ (void)runDemo {
    LabLog(@"\n================ RuntimeClassDemo 开始 ================");

    RuntimeStudent *student = [[RuntimeStudent alloc] init];

    // 实例对象本身。
    // 在 64 位环境下，isa 可能存放在对象头部的 isa 位域中，
    // 但通过 object_getClass 仍然可以拿到它指向的类对象。
    Class classObject = object_getClass(student);

    // 类对象的 isa 指向元类对象。
    Class metaClass = object_getClass(classObject);

    // 元类对象的 isa 一般指向根元类。
    // 对根元类来说，它的 isa 指向自己。
    Class metaOfMetaClass = object_getClass(metaClass);

    LabLog(@"\n[1] 对象、类对象、元类对象");
    LabLog(@"    实例对象 student             = %p", student);
    LabLog(@"    [student class]               = %s", class_getName([student class]));
    LabLog(@"    object_getClass(student)      = %s", class_getName(classObject));
    LabLog(@"    object_getClass(classObject)  = %s", class_getName(metaClass));
    LabLog(@"    class_isMetaClass(metaClass)  = %s", class_isMetaClass(metaClass) ? "YES" : "NO");
    LabLog(@"    object_getClass(metaClass)    = %s", class_getName(metaOfMetaClass));
    LabLog(@"    [student class] == classObject ? %s",
          ([student class] == classObject) ? "YES" : "NO");

    // 注意：这里打印的是“类对象”的 superclass 链。
    // RuntimeStudent -> RuntimePerson -> NSObject -> nil
    LabLog(@"\n[2] 类对象 superclass 链");
    PrintClassChain(classObject, @"classObject 的 superclass 链");

    // 这里打印的是“元类对象”的 superclass 链。
    // RuntimeStudent 元类 -> RuntimePerson 元类 -> NSObject 元类
    // -> NSObject 根类 -> nil
    //
    // 元类的 superclass 链和类的继承关系是对应的：
    // 子类元类的 superclass 是父类元类；
    // 根元类的 superclass 是根类本身；
    // 根类的 superclass 是 nil。
    LabLog(@"\n[3] 元类对象 superclass 链");
    PrintClassChain(metaClass, @"metaClass 的 superclass 链");

    LabLog(@"\n[4] 结论");
    LabLog(@"    实例对象的 isa -> 类对象；类对象的 isa -> 元类对象；");
    LabLog(@"    元类对象的 isa -> 根元类；根元类的 isa -> 自己。");
    LabLog(@"    实例方法在类对象的方法列表里，类方法在元类对象的方法列表里。");

    // 让对象走一次正常调用，说明消息查找最终落到了类对象的方法列表。
    [student sayHello];

    LabLog(@"================ RuntimeClassDemo 结束 ================\n");
}

@end
