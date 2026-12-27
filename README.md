# LaraBootstrap27

Rootless-style **bootstrap installer** for **iOS 27.x** on top of a live **Lara / libkrw** session.

Validated context (your device log):

| | |
|--|--|
| Device | `iPhone16,1` |
| Build | `24A446` (27.0.1) |
| KRW | ✅ slide `0x3d1d8000` |
| Sandbox escape | ✅ |
| VFS | ✅ overwrite / listdir / read / write |
| RemoteCall | ✅ SpringBoard |

## What “bootstrap” means here

**Not** Dopamine/checkra1n classic root (`uid=0` via `ucred` write) — that panics on 27.x RO/SPTM.

This project targets a **rootless layout** under a jailbreak prefix (default `/var/jb`) and installs base tools when the active Lara session can create/overwrite paths after SBX escape.

```
Lara: Run Exploit → Initialize System
         ↓
LB27Installer (in-process or bridge)
         ↓
/var/jb/{usr,bin,lib,etc,...}  + dpkg base (if writable)
```

## Limits (read before use)

| Goal | Status |
|------|--------|
| Stage bootstrap tar in Documents | ✅ |
| Extract payload locally | ✅ |
| Push files via `vfs_overwritefile` / `vfs_write` | ✅ where path exists / SBX allows |
| Full Procursus as on 15–16 jailbreaks | ⚠️ depends on whether SBX+VFS allow create under `/var/jb` on your build |
| Persist after reboot without re-Lara | ❌ |
| Classic `sudo` / launchd jailbreak hooks | ❌ not this repo |

If `/var/jb` cannot be created, installer falls back to **user bootstrap** under
`/var/mobile/Documents/LaraJB` (always writable after SBX in practice) so you still get a usable tool tree for the session.

## Integrate into Lara

See [`docs/HOOK_LARA.md`](docs/HOOK_LARA.md). Copy `Sources/LB27/*` into lara-f2 and call after `vfs ready!`.

## Standalone IPA

CI builds a thin UI shell that **stages** the bootstrap and writes an install intent.
Real filesystem work must run **inside Lara** (same process as KRW/VFS).

## Device profile

[`device/iphone16,1-24a446.json`](device/iphone16,1-24a446.json)

## License

Research use. You own the risk (panic / data loss).
