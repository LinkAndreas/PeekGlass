#import "PGObjCException.h"

BOOL PGCatchObjCException(NS_NOESCAPE void (^block)(void), NSError **error) {
    @try {
        block();
        return YES;
    } @catch (NSException *exception) {
        if (error) {
            NSMutableDictionary *info = [NSMutableDictionary dictionary];
            info[NSLocalizedFailureReasonErrorKey] = exception.reason ?: exception.name;
            info[@"PGExceptionName"] = exception.name;
            *error = [NSError errorWithDomain:@"PeekGlass.ObjCException" code:1 userInfo:info];
        }
        return NO;
    }
}
