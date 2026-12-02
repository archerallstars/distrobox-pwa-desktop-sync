# TESTING.md

Living outline of what is live-verified.

## Gates

- [x] `bash -n templates/watch_browser_desktop.sh` (this round)

## Features

- [x] watchexec inside `email-dbx` watching `~/Desktop` and host-exec of a rewrite script: proven on the author's machine (install PWA → host launcher appears; remove PWA → host launcher goes away). The live script only copies **missing** host files.
- [ ] `systemd.path` + oneshot on the host: **not live-tested**. Default template in this repo.
- [ ] Refresh host `.desktop` when the rewritten content differs from the existing host copy: **not live-tested**. Template behavior; the live script skips existing host files.

## Not features

- Live-mirroring with lsyncd.
- Export of the author's rclone document watcher.
- Switching the author's live watchexec unit in this round.
