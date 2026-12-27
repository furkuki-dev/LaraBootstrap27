# STATUS

## In scope

- Rootless prefix creation
- ustar extract of `bootstrap.tar`
- Minimal seed if no tar present
- Generic VFS write hook (`JB27_HAS_VFS`) when linked against a VFS layer
- POSIX fallback under mobile-writable paths

## Out of scope

- Kernel exploit / KRW acquisition
- AMFI / CoreTrust bypass
- TrollStore / Tips helper install
- launchd persistence after reboot
- Classic `uid=0` via credential structure writes (blocked on 27.x RO regions)

## Success bar

| Check | Meaning |
|-------|--------|
| `$PREFIX/usr/bin` exists | tree created |
| `$PREFIX/usr/bin/jb27-ready` runs | seed ok |
| full `bootstrap.tar` extracted | real tooling present |
| survives reboot without re-exploit | **not claimed** |
