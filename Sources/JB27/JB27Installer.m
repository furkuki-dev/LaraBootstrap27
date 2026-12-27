#import "JB27Installer.h"

#ifndef JB27_HAS_VFS
#  if __has_include("vfs.h")
#    import "vfs.h"
#    define JB27_HAS_VFS 1
#  else
#    define JB27_HAS_VFS 0
#  endif
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static NSString *g_prefix = nil;

NSString *JB27Prefix(void) { return g_prefix; }

static BOOL jb_mkdir_p(NSString *path) {
    return [[NSFileManager defaultManager] createDirectoryAtPath:path
                                     withIntermediateDirectories:YES
                                                      attributes:nil
                                                           error:nil];
}

static int jb_write_bytes(const char *dst, const void *buf, size_t len) {
    FILE *f = fopen(dst, "wb");
    if (f) {
        size_t w = fwrite(buf, 1, len, f);
        fclose(f);
        if (w == len) return 0;
    }
#if JB27_HAS_VFS
    if (vfs_isready()) {
        int64_t n = vfs_write(dst, buf, len, 0);
        if (n == (int64_t)len) return 0;
    }
#endif
    return -1;
}

static BOOL jb_untar(NSData *data, NSString *destRoot, NSString **err) {
    const uint8_t *p = data.bytes;
    NSUInteger len = data.length, off = 0;
    int files = 0;
    NSFileManager *fm = [NSFileManager defaultManager];

    while (off + 512 <= len) {
        const char *hdr = (const char *)(p + off);
        if (hdr[0] == 0) break;

        char name[101] = {0};
        memcpy(name, hdr, 100);
        char sizeOct[13] = {0};
        memcpy(sizeOct, hdr + 124, 12);
        char type = hdr[156];
        long fsz = strtol(sizeOct, NULL, 8);
        if (fsz < 0) fsz = 0;

        off += 512;
        NSUInteger dataOff = off;
        off += (NSUInteger)((fsz + 511) / 512) * 512;
        if (off > len) break;

        if (type != '0' && type != '\0') continue;
        if (!name[0]) continue;

        NSString *rel = [NSString stringWithUTF8String:name];
        if ([rel hasPrefix:@"./"]) rel = [rel substringFromIndex:2];
        if (!rel.length) continue;

        NSString *out = [destRoot stringByAppendingPathComponent:rel];
        [fm createDirectoryAtPath:out.stringByDeletingLastPathComponent
      withIntermediateDirectories:YES attributes:nil error:nil];

        NSData *blob = [NSData dataWithBytes:p + dataOff length:(NSUInteger)fsz];
        if (jb_write_bytes(out.fileSystemRepresentation, blob.bytes, blob.length) == 0)
            files++;
    }

    if (files == 0) {
        if (err) *err = @"untar produced 0 files";
        return NO;
    }
    return YES;
}

static NSData *jb_find_tar(NSString *tarPath) {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSMutableArray *c = [NSMutableArray array];
    if (tarPath.length) [c addObject:tarPath];
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    [c addObject:[docs stringByAppendingPathComponent:@"bootstrap.tar"]];
    NSString *bundled = [[NSBundle mainBundle] pathForResource:@"bootstrap-minimal" ofType:@"tar"];
    if (bundled) [c addObject:bundled];
    for (NSString *p in c) {
        if (![fm fileExistsAtPath:p]) continue;
        NSData *d = [NSData dataWithContentsOfFile:p];
        if (d.length > 512) return d;
    }
    return nil;
}

static BOOL jb_seed(NSString *prefix, NSString **err) {
    for (NSString *d in @[ @"usr/bin", @"usr/lib", @"usr/libexec", @"usr/share",
                           @"etc/apt", @"var/lib/dpkg", @"var/cache/apt", @"tmp", @"Library" ]) {
        jb_mkdir_p([prefix stringByAppendingPathComponent:d]);
    }

    NSString *ready = [prefix stringByAppendingPathComponent:@"usr/bin/jb27-ready"];
    const char *script = "#!/bin/sh\necho Bootstrap27 ready\necho PREFIX=$(dirname $(dirname $0))/..\n";
    if (jb_write_bytes(ready.fileSystemRepresentation, script, strlen(script)) != 0) {
        if (err) *err = @"cannot write jb27-ready";
        return NO;
    }
    chmod(ready.fileSystemRepresentation, 0755);

    NSString *status = [prefix stringByAppendingPathComponent:@"var/lib/dpkg/status"];
    jb_write_bytes(status.fileSystemRepresentation, "", 0);

    NSString *info = [prefix stringByAppendingPathComponent:@"README-JB27.txt"];
    NSString *txt = [NSString stringWithFormat:
        "Bootstrap27 rootless prefix\n%@\n"
        "Place a Procursus rootless bootstrap.tar over this tree for full tooling.\n", prefix];
    NSData *td = [txt dataUsingEncoding:NSUTF8StringEncoding];
    jb_write_bytes(info.fileSystemRepresentation, td.bytes, td.length);
    return YES;
}

static NSString *jb_pick_prefix(NSString *requested) {
    if (requested.length) {
        jb_mkdir_p(requested);
        return requested;
    }
    if (jb_mkdir_p(@"/var/jb/usr/bin")) return @"/var/jb";
    NSString *fb = @"/var/mobile/jb";
    jb_mkdir_p([fb stringByAppendingPathComponent:@"usr/bin"]);
    return fb;
}

BOOL JB27Install(NSString *prefix, NSString *tarPath, NSString **errorOut) {
    NSString *err = nil;
    NSString *root = jb_pick_prefix(prefix);

    NSData *tar = jb_find_tar(tarPath);
    BOOL extracted = NO;
    if (tar) extracted = jb_untar(tar, root, &err);

    if (!extracted) {
        if (!jb_seed(root, &err)) {
            if (errorOut) *errorOut = err ?: @"seed failed";
            return NO;
        }
        if (errorOut) {
            *errorOut = [NSString stringWithFormat:
                @"prefix=%@ minimal seed ok (%@). Add Documents/bootstrap.tar for full base.",
                root, tar ? (err ?: @"untar fail") : @"no tar"];
        }
    } else {
        if (errorOut) *errorOut = [NSString stringWithFormat:@"prefix=%@ extracted ok", root];
    }

    g_prefix = root;
    return YES;
}
