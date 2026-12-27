#pragma once
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * Install rootless bootstrap.
 *
 * @param prefix   nil → try /var/jb, then /var/mobile/jb
 * @param tarPath  nil → Documents/bootstrap.tar or bundled empty/minimal
 * @param errorOut optional message
 * @return YES if prefix exists and was seeded or extracted
 */
BOOL JB27Install(NSString * _Nullable prefix,
                 NSString * _Nullable tarPath,
                 NSString * _Nullable * _Nullable errorOut);

/** Prefix from last successful JB27Install, or nil. */
NSString * _Nullable JB27Prefix(void);

#ifdef __cplusplus
}
#endif
