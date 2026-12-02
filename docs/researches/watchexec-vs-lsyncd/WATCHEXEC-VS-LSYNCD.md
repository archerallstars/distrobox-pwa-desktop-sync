# WATCHEXEC-VS-LSYNCD

Which watcher should copy Chromium PWA `.desktop` files from a Distrobox Desktop onto the host?

## Recommendation

**Default for a new install: `systemd.path`.** It watches the bind-mounted Desktop on the host and starts a oneshot. No extra package, no long-lived `distrobox-enter`.

**Do not use lsyncd.** It is a live rsync mirror. Copying container `Exec=` lines onto the host skips the Distrobox readiness wrapper, so login races come back. lsyncd is also up for adoption / weakly maintained.

**watchexec** is the right *command-on-change* tool and is what the author's `email-dbx` machine actually runs (inside the box, then `distrobox-host-exec`). Keep it as the proven alternative, not the default.

| | systemd.path | watchexec | lsyncd |
|---|---|---|---|
| Job | Host inotify starts a oneshot | Run a command on change | Mirror a tree with rsync |
| Where | Host | Inside the box, then host-exec | Host or box |
| Extra package | No | Yes (in the box) | Yes |
| Maintenance | systemd | Active (2.8.x in 2026) | Needs a new maintainer |
| Fits rewritten `Exec=` | Yes | Yes | No |
| Status | Recommended, **not live-tested** | Proven on email-dbx | Do not use |

## Why path over watchexec for the template

The rewrite script does not need a running container. The Desktop directory is already on the host disk. A path unit avoids:

- installing watchexec in the box
- a long-running `distrobox-enter`
- ordering the watcher after the readiness oneshot

Brave can emit several filesystem events per write. The path unit sets `TriggerLimitBurst` / `TriggerLimitIntervalSec`, and the oneshot rewrites **every** matching file each run, so a burst still converges.

## Why not lsyncd for this job

lsyncd is the right shape for “keep these two trees identical with rsync.” This job is “transform these files, then copy.” A custom Lua action would reimplement the bash rewriter with more moving parts.

## Live vs template

Author's machine: `pwa-watcher.service` → `distrobox-enter` → `watchexec -n --watch ~/Desktop distrobox-host-exec watch_brave_desktop.sh`. The live rewrite script only installs **missing** host files.

This repo's template: path unit + refresh-if-content-differs. Those two changes are not live-tested.
