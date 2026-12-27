# Bootstrap payload

## Expected archive

File name: `bootstrap.tar` (ustar). Optional: place in app Documents.

Root of the archive should be **relative** paths (no leading `/`):

```
usr/bin/sh
usr/bin/dpkg
usr/lib/...
etc/apt/sources.list.d/...
var/lib/dpkg/status
```

Use a **rootless** arm64 Procursus (or equivalent) bootstrap built for modern iOS, not a rooted `/` tree from old jailbreaks.

## Minimal seed (no tar)

Installer creates:

```
$PREFIX/usr/bin/jb27-ready
$PREFIX/var/lib/dpkg/status
$PREFIX/etc
$PREFIX/tmp
$PREFIX/README-JB27.txt
```

Replace by extracting a full `bootstrap.tar` over the same prefix.
