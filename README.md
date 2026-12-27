# Bootstrap27

Rootless bootstrap for **iOS 27.x** (arm64 / arm64e) on a device that already has a live **kernel R/W + sandbox escape + VFS write** session.

Target reference: `iPhone16,1` · build `24A446` · 27.0.1

## Layout (Procursus-style rootless)

```
$PREFIX/
  usr/bin/
  usr/lib/
  usr/libexec/
  usr/share/
  etc/
  etc/apt/
  var/lib/dpkg/
  var/cache/apt/
  tmp/
  Library/
```

Default `$PREFIX`:

1. `/var/jb` — if the session can create it  
2. else `/var/mobile/jb` — always under mobile after SBX  

## What you need before install

Already running in-process:

- kernel read/write (`kread64` / `kwrite64` or equivalent)
- sandbox escaped for the installer process
- VFS path write (`write` / overwrite to system-visible paths) **or** plain POSIX create under the chosen prefix

This repo does **not** ship an exploit. It is the **bootstrap stage only**.

## Install flow

```
1. Drop bootstrap.tar (ustar) into app Documents  — or use embedded minimal
2. Call JB27Install(prefix, tarPath)
3. PREFIX/usr/bin populated
4. Export PATH=$PREFIX/usr/bin:$PATH for the session
```

```c
NSString *err = nil;
BOOL ok = JB27Install(nil, nil, &err);
// ok → JB27Prefix() holds active root
```

## Real base contents

See `bootstrap/README.md`. Ship a proper **Procursus rootless arm64** tarball as `Documents/bootstrap.tar` for a full dpkg/apt tree. The embedded seed only creates the directory skeleton + marker scripts so the prefix is usable immediately.

## Build

- Theos: `make package`
- CI: `.github/workflows/build.yml` → IPA artifact / Release

## Device note

`device/iphone16,1-24a446.json` — offsets/capabilities from a live session on that build. Adjust if your slide/base differ.
