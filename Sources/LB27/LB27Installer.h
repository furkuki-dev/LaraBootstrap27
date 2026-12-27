#pragma once
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * Install rootless bootstrap using Lara VFS after SBX escape.
 *
 * @param tarPath  path to bootstrap.tar / .tar.gz, or nil to search Documents + bundle
 * @param preferSystemPrefix  YES → try /var/jb first, fallback Documents/LaraJB
 * @param errorOut optional error string
 * @return YES if at least the fallback prefix was populated
 */
BOOL LB27InstallBootstrap(NSString * _Nullable tarPath,
                          BOOL preferSystemPrefix,
                          NSString * _Nullable * _Nullable errorOut);

/** Active prefix used by last install (or nil). */
NSString * _Nullable LB27ActivePrefix(void);

#ifdef __cplusplus
}
#endif
