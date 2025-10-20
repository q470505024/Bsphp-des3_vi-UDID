#import <Foundation/Foundation.h>

// Log when the tweak is loaded into SpringBoard
__attribute__((constructor)) static void sampletweak_init() {
    @autoreleasepool {
        NSLog(@"[SampleTweak] Loaded into %@", [[NSBundle mainBundle] bundleIdentifier]);
    }
}

// Optional: Example Logos hook to demonstrate functionality on SpringBoard launch
%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    NSLog(@"[SampleTweak] SpringBoard did finish launching");
}
%end
