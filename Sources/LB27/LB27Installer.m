#import "LB27Installer.h"

#if __has_include("vfs.h")
#import "vfs.h"
#define LB27_HAS_VFS 1
#else
#define LB27_HAS_VFS 0
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

static NSString *g_activePrefix = nil;

NSString *LB27ActivePrefix(void) { return g_activePrefix; }

static BOOL lb27_vfs_ready(void) {
#if LB27_HAS_VFS
    return vfs_isready();
#else
    return NO;
#endif
}

static int lb27_vfs_write_file(const char *dst, const void *buf, size_t len) {
#if LB27_HAS_VFS
    if (!vfs_isready()) return -1;
    /* try overwrite first if exists */
    int64_t n = vfs_write(dst, buf, len, 0);
    if (n == (int64_t)len) return 0;
    return -1;
#else
    (void)dst; (void)buf; (void)len;
    return -1;
#endif
}

static int lb27_posix_write_file(const char *dst, const void *buf, size_t len) {
    FILE *f = fopen(dst, "wb");
    if (!f) return -1;
    size_t w = fwrite(buf, 1, len, f);
    fclose(f);
    return w == len ? 0 : -1;
}

static BOOL lb27_mkdir_p(NSString *path) {
    NSError *e = nil;
    return [[NSFileManager defaultManager] createDirectoryAtPath:path
                                     withIntermediateDirectories:YES
                                                      attributes:nil
                                                           error:&e];
}

/** Very small tar (ustar) extractor — regular files only. */
static BOOL lb27_untar_data(NSData *data, NSString *destRoot, NSString **err) {
    const uint8_t *p = data.bytes;
    NSUInteger len = data.length;
    NSUInteger off = 0;
    NSFileManager *fm = [NSFileManager defaultManager];
    int files = 0;

    while (off + 512 <= len) {
        const char *hdr = (const char *)(p + off);
        if (hdr[0] == 0) break; /* end blocks */

        char name[101] = {0};
        memcpy(name, hdr, 100);
        char sizeOct[13] = {0};
        memcpy(sizeOct, hdr + 124, 12);
        char type = hdr[156];
        long fsz = strtol(sizeOct, NULL, 8);
        if (fsz < 0) fsz = 0;

        off += 512;
        NSUInteger dataOff = off;
        NSUInteger blocks = (NSUInteger)((fsz + 511) / 512);
        off += blocks * 512;
        if (off > len) break;

        if (type != '0' && type != '\0') continue; /* skip non-files */
        if (name[0] == '\0') continue;

        NSString *rel = [NSString stringWithUTF8String:name];
        if ([rel hasPrefix:@"./"]) rel = [rel substringFromIndex:2];
        if (rel.length == 0) continue;

        NSString *out = [destRoot stringByAppendingPathComponent:rel];
        NSString *parent = [out stringByDeletingLastPathComponent];
        [fm createDirectoryAtPath:parent withIntermediateDirectories:YES attributes:nil error:nil];

        NSData *blob = [NSData dataWithBytes:p + dataOff length:(NSUInteger)fsz];
        if (![blob writeToFile:out atomically:YES]) {
            /* try vfs if posix fails */
            if (lb27_vfs_write_file(out.fileSystemRepresentation, blob.bytes, blob.length) != 0) {
                continue;
            }
        }
        files++;
    }

    if (files == 0) {
        if (err) *err = @"untar: 0 files (need ustar bootstrap.tar)";
        return NO;
    }
    return YES;
}

static NSData *lb27_load_tar(NSString *tarPath, NSString **err) {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSMutableArray<NSString *> *cands = [NSMutableArray array];
    if (tarPath.length) [cands addObject:tarPath];

    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    [cands addObject:[docs stringByAppendingPathComponent:@"bootstrap.tar"]];
    [cands addObject:[docs stringByAppendingPathComponent:@"bootstrap-minimal.tar"]];

    NSString *bundled = [[NSBundle mainBundle] pathForResource:@"bootstrap-minimal" ofType:@"tar"];
    if (bundled) [cands addObject:bundled];

    for (NSString *c in cands) {
        if ([fm fileExistsAtPath:c]) {
            NSData *d = [NSData dataWithContentsOfFile:c];
            if (d.length > 512) return d;
        }
    }
    if (err) *err = @"no bootstrap.tar found (Documents/bootstrap.tar or bundle)";
    return nil;
}

/** Seed a minimal usable tree if no tar available. */
static BOOL lb27_seed_minimal(NSString *prefix, NSString **err) {
    NSArray *dirs = @[ @"usr/bin", @"usr/lib", @"etc", @"var/lib/dpkg", @"tmp" ];
    for (NSString *d in dirs) {
        if (!lb27_mkdir_p([prefix stringByAppendingPathComponent:d])) {
            /* ignore */
        }
    }

    NSString *marker = [prefix stringByAppendingPathComponent:@"usr/bin/lb27-ready"];
    NSString *body = @"#!/bin/sh\necho LaraBootstrap27 ready\n";
    NSData *data = [body dataUsingEncoding:NSUTF8StringEncoding];
    if (![data writeToFile:marker atomically:YES]) {
        if (lb27_vfs_write_file(marker.fileSystemRepresentation, data.bytes, data.length) != 0) {
            if (err) *err = @"cannot write seed marker";
            return NO;
        }
    }
    chmod(marker.fileSystemRepresentation, 0755);

    NSString *status = [prefix stringByAppendingPathComponent:@"var/lib/dpkg/status"];
    [@"" writeToFile:status atomically:YES encoding:NSUTF8StringEncoding error:nil];

    NSString *readme = [prefix stringByAppendingPathComponent:@"README-LB27.txt"];
    NSString *txt = [NSString stringWithFormat:
        "LaraBootstrap27 session prefix\n"
        "prefix=%@\n"
        "Drop a Procursus rootless bootstrap.tar into Documents and re-run to expand.\n",
        prefix];
    [txt writeToFile:readme atomically:YES encoding:NSUTF8StringEncoding error:nil];
    return YES;
}

BOOL LB27InstallBootstrap(NSString *tarPath, BOOL preferSystemPrefix, NSString **errorOut) {
    NSString *err = nil;
    NSFileManager *fm = [NSFileManager defaultManager];

    NSString *systemPrefix = @"/var/jb";
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *fallback = [docs stringByAppendingPathComponent:@"LaraJB"];

    NSString *prefix = fallback;
    if (preferSystemPrefix) {
        /* probe if we can use /var/jb */
        if (lb27_mkdir_p([systemPrefix stringByAppendingPathComponent:@"usr/bin"])) {
            prefix = systemPrefix;
        } else if (lb27_vfs_ready()) {
            /* directory may exist already */
            prefix = systemPrefix;
        }
    }

    if (!lb27_mkdir_p(prefix)) {
        prefix = fallback;
        if (!lb27_mkdir_p(prefix)) {
            if (errorOut) *errorOut = @"cannot create any bootstrap prefix";
            return NO;
        }
    }

    NSData *tar = lb27_load_tar(tarPath, &err);
    BOOL ok = NO;
    if (tar) {
        ok = lb27_untar_data(tar, prefix, &err);
    }
    if (!ok) {
        /* always leave a usable seed */
        NSString *seedErr = nil;
        if (!lb27_seed_minimal(prefix, &seedErr)) {
            if (errorOut) *errorOut = seedErr ?: err ?: @"seed failed";
            return NO;
        }
        if (errorOut) {
            *errorOut = [NSString stringWithFormat:
                @"prefix=%@ seeded minimal tree (%@). Add Documents/bootstrap.tar for full Procursus.",
                prefix, err ?: @"no tar"];
        }
        g_activePrefix = prefix;
        return YES; /* minimal success */
    }

    g_activePrefix = prefix;
    if (errorOut) {
        *errorOut = [NSString stringWithFormat:@"bootstrap installed at %@", prefix];
    }
    return YES;
}
