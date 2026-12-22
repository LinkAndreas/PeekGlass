#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Runs `block` and turns an Objective-C exception it raises into an error, since Swift can't
/// catch those and the app would otherwise abort. Some AVFoundation calls raise instead of
/// returning an error.
/// @return NO with `error` set when `block` raised.
BOOL PGCatchObjCException(NS_NOESCAPE void (^block)(void), NSError * _Nullable * _Nullable error);

NS_ASSUME_NONNULL_END
