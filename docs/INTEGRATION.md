# Integration

## In-process (required for system prefix)

Link `JB27Installer.m` into the same process that already holds KRW + sandbox escape + VFS.

If you have a VFS API compatible with:

```c
int  vfs_isready(void);
int64_t vfs_write(const char *path, const void *buf, size_t len, off_t off);
```

compile with `-DJB27_HAS_VFS=1` and provide `vfs.h`.

## API

```objc
#import "JB27Installer.h"

NSString *err = nil;
// tarPath nil → Documents/bootstrap.tar or bundle seed
// prefix nil  → /var/jb then /var/mobile/jb
BOOL ok = JB27Install(/*prefix*/ nil, /*tarPath*/ nil, &err);
NSString *root = JB27Prefix();
```

## After install

```sh
export PREFIX=$(JB27Prefix)
export PATH=$PREFIX/usr/bin:$PATH
```

Session only unless you re-apply after each boot + exploit.
