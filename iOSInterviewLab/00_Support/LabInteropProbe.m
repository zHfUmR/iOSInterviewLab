//
//  LabInteropProbe.m
//  iOSInterviewLab
//

#import "LabInteropProbe.h"

@implementation LabInteropProbe

- (instancetype)initWithName:(NSString *)name {
    self = [super init];
    if (self) {
        _name = [name copy];
    }
    return self;
}

- (NSString *)greeting {
    return [NSString stringWithFormat:@"Hello from Objective-C, %@ (count=%ld)",
                                      self.name, (long)self.count];
}

- (void)increment {
    self.count += 1;
}

@end
