# Hook into lara-f2

## Files to copy

```
Sources/LB27/LB27Installer.h
Sources/LB27/LB27Installer.m
→ lara/kexploit/lb27/
```

Add to Xcode target. Include path for `vfs.h` (`kexploit/pe`).

## Call site

After log lines:

```
vfs ready!
sandbox escape ready!
```

```objc
#import "LB27Installer.h"

NSString *err = nil;
BOOL ok = LB27InstallBootstrap(
    /* tarOrNil */ nil,          // nil = use bundled or download URL
    /* preferSystemPrefix */ YES,
    &err
);
NSLog(@"[LB27] %@ %@", ok ? @"OK" : @"FAIL", err ?: @"");
```

## Swift UI button

```swift
var err: NSString?
let ok = LB27InstallBootstrap(nil, true, &err)
print(ok, err ?? "")
```

## Bootstrap payload

Place `bootstrap.tar` (or `.tar.gz`) in app Documents **or** embed under
`Resources/bootstrap-minimal.tar`.

Minimal recommended contents (rootless):

```
./usr/bin/sh
./usr/bin/bash   (optional)
./usr/bin/dpkg   (optional)
./usr/lib/...
./etc/apt/...
./var/lib/dpkg/status  (empty skeleton)
```

Use a Procursus **rootless** arm64 bootstrap matching your ABI if you have one.
Do not use an old hardcode `/` bootstrap from iOS 14.
