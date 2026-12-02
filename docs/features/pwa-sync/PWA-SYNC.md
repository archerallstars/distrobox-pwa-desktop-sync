# PWA-SYNC

One-line purpose: copy Chromium/Brave PWA `.desktop` files from a Distrobox Desktop onto the host, with `Exec=` pointing at the readiness wrapper.

Pointers: [TESTING.md](../../../TESTING.md), [SECURITY.md](../../../SECURITY.md).

## Locked decisions

| Decision | Choice |
|---|---|
| Default trigger | `systemd.path` on the host Desktop path |
| Live machine | watchexec inside the box (proven, not the default template) |
| lsyncd | Do not use |
| Existing host files | Template refreshes when rewritten content differs (**not live-tested**) |
| Container required | No, for the path-unit path |
| Example browser | Brave |

## What shipped

| Path | Behavior |
|---|---|
| `templates/watch_browser_desktop.sh` | Rewrite + copy + orphan delete |
| `templates/systemd/pwa-watcher.path` | Default watch |
| `templates/systemd/pwa-watcher.service` | Oneshot rewrite |
| `templates/systemd/pwa-watcher-watchexec.service` | Proven alternative |

## Related

- [docs/researches/watchexec-vs-lsyncd/WATCHEXEC-VS-LSYNCD.md](../../researches/watchexec-vs-lsyncd/WATCHEXEC-VS-LSYNCD.md)
- [github.com/archerallstars/distrobox-readiness](https://github.com/archerallstars/distrobox-readiness)
