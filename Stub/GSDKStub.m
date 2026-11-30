// GSDK simulator stub.
//
// The vendor GSDK ships only device (iOS) binaries, so apps that link it
// cannot be built for the arm64 iOS simulator. This file provides the same
// classes for the *simulator slice* of GSDK.xcframework only. The device slice
// is the untouched original binary.
//
// Behaviour on the simulator:
// - every GSDK class exists, so the app links and starts;
// - any GSDK method that is called does nothing and returns nil / 0 / NO;
// - a warning is logged once at startup and once per ignored method.
//
// Build: scripts/build_xcframework.sh

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <CoreBluetooth/CoreBluetooth.h>
#import "Connecter.h"
#import "BLEConnecter.h"
#import "EthernetConnecter.h"
#import "EscCommand.h"
#import "TscCommand.h"
#import "CPCLCommand.h"
#import "CPCLData.h"
#import "ZplCommand.h"
#import "ZplConfig.h"
#import "GPUtils.h"

double GSDKVersionNumber = 0.07;
const unsigned char GSDKVersionString[] = "0.0.7-simulator-stub";

__attribute__((constructor)) static void GSDKStubAnnounce(void) {
  NSLog(@"[GSDK] SIMULATOR STUB: the printer SDK is not available on the "
        @"simulator. All GSDK printer calls are ignored (no-op). Use a real "
        @"device to test printing.");
}

static void GSDKStubLogIgnored(id target, SEL sel, BOOL isClassMethod) {
  static NSMutableSet<NSString *> *logged;
  static dispatch_once_t once;
  dispatch_once(&once, ^{ logged = [NSMutableSet set]; });
  NSString *key = [NSString stringWithFormat:@"%c[%@ %@]", isClassMethod ? '+' : '-',
                                             NSStringFromClass(isClassMethod ? target : [target class]),
                                             NSStringFromSelector(sel)];
  @synchronized(logged) {
    if ([logged containsObject:key]) return;
    [logged addObject:key];
  }
  NSLog(@"[GSDK] SIMULATOR STUB: %@ ignored", key);
}

static void GSDKStubZeroReturn(NSInvocation *inv) {
  NSUInteger len = inv.methodSignature.methodReturnLength;
  if (len == 0) return;
  void *zero = calloc(1, len);
  [inv setReturnValue:zero];
  free(zero);
}

#define GSDK_STUB_FORWARDING                                                   \
  -(NSMethodSignature *)methodSignatureForSelector : (SEL)sel {                \
    NSMethodSignature *sig = [super methodSignatureForSelector:sel];           \
    return sig ?: [NSMethodSignature signatureWithObjCTypes:"@@:"];            \
  }                                                                            \
  -(void)forwardInvocation : (NSInvocation *)inv {                             \
    GSDKStubLogIgnored(self, inv.selector, NO);                                \
    GSDKStubZeroReturn(inv);                                                   \
  }                                                                            \
  +(NSMethodSignature *)methodSignatureForSelector : (SEL)sel {                \
    NSMethodSignature *sig = [super methodSignatureForSelector:sel];           \
    return sig ?: [NSMethodSignature signatureWithObjCTypes:"@@:"];            \
  }                                                                            \
  +(void)forwardInvocation : (NSInvocation *)inv {                             \
    GSDKStubLogIgnored(self, inv.selector, YES);                               \
    GSDKStubZeroReturn(inv);                                                   \
  }

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wincomplete-implementation"
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wprotocol"

@implementation Connecter
GSDK_STUB_FORWARDING
@end
@implementation BLEConnecter
@end
@implementation EthernetConnecter
@end
@implementation EscCommand
GSDK_STUB_FORWARDING
@end
@implementation TscCommand
GSDK_STUB_FORWARDING
@end
@implementation CPCLCommand
GSDK_STUB_FORWARDING
@end
@implementation CPCLData
GSDK_STUB_FORWARDING
@end
@implementation ZplCommand
GSDK_STUB_FORWARDING
@end
@implementation BarCodeConfig
GSDK_STUB_FORWARDING
@end
@implementation QrCodeConfig
GSDK_STUB_FORWARDING
@end
@implementation BitmapImage
GSDK_STUB_FORWARDING
@end
@implementation GPUtils
GSDK_STUB_FORWARDING
@end

#pragma clang diagnostic pop
