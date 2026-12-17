//
//  LabLogCenter.m
//  iOSInterviewLab
//

#import "LabLogCenter.h"

@interface LabLogCenter ()

@property (nonatomic, strong) NSHashTable<id<LabLogCenterObserver>> *observers;

@end

@implementation LabLogCenter

+ (instancetype)sharedCenter {
    static LabLogCenter *sharedCenter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedCenter = [[self alloc] init];
    });
    return sharedCenter;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _observers = [NSHashTable weakObjectsHashTable];
    }
    return self;
}

- (void)addObserver:(id<LabLogCenterObserver>)observer {
    if (observer == nil) {
        return;
    }

    @synchronized (self) {
        [self.observers addObject:observer];
    }
}

- (void)removeObserver:(id<LabLogCenterObserver>)observer {
    if (observer == nil) {
        return;
    }

    @synchronized (self) {
        [self.observers removeObject:observer];
    }
}

- (void)logWithSourceFile:(const char *)sourceFile
                   format:(NSString *)format, ... {
    va_list arguments;
    va_start(arguments, format);
    NSString *message = [[NSString alloc] initWithFormat:format arguments:arguments];
    va_end(arguments);

    NSString *source = [NSString stringWithUTF8String:sourceFile] ?: @"";
    [self logMessage:message sourceFile:source];
}

- (void)logMessage:(NSString *)message sourceFile:(NSString *)sourceFile {
    if (message == nil) {
        return;
    }

    // 控制台输出保持原有行为，页面输出由观察者处理。
    NSLog(@"%@", message);

    [self deliverMessage:message sourceFile:sourceFile ?: @""];
}

- (void)deliverMessage:(NSString *)message sourceFile:(NSString *)sourceFile {
    NSArray<id<LabLogCenterObserver>> *observers;
    @synchronized (self) {
        observers = self.observers.allObjects;
    }

    for (id<LabLogCenterObserver> observer in observers) {
        [observer logCenter:self didReceiveMessage:message sourceFile:sourceFile];
    }
}

@end
