# STATUS

## Why not copy TrollInstallerBlack bootstrap

TrollInstallerBlack on 17.x:

1. DarkSword KRW
2. **PE writes ucred** → real root
3. Free write anywhere → extract tar → Tips helper → TrollStore

On **27.0.1** step 2 is blocked (RO). So bootstrap must be **rootless + VFS/SBX only**.

## Success criteria for this repo

**Minimum (always):**
- Bootstrap archive staged
- Extracted under Documents / optional `/var/jb` if available
- Log of every vfs write result

**Target (device-dependent):**
- `/var/jb/usr/bin` populated
- `dpkg` / `sh` / `id` present in prefix
- PATH snippet for session use via RemoteCall / shell helper

**Out of scope:**
- Substrate/ElleKit injection
- launchd jailbreak plist persistence
- AMFI-off permanent
