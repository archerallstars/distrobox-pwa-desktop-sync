# Distrobox PWA desktop sync

Chromium and Brave write Progressive Web App `.desktop` files into the **container** Desktop. Distrobox export does not rewrite those files for the host. This repo copies them to `~/.local/share/applications` after pointing `Exec=` at a host wrapper that goes through the Distrobox readiness gate.

## Default on a new machine: systemd.path

The container Desktop is a normal directory on the host (Distrobox bind-mounts the box home). A systemd **path** unit watches that folder and starts a oneshot that runs the rewrite script. No watchexec, no extra `distrobox-enter`, no in-container daemon.

**This default is not live-tested.** The author's `email-dbx` machine still runs watchexec inside the box. Both the `.path` units and the “refresh host files when the container file changes” logic are template improvements. See [TESTING.md](TESTING.md).

Comparison: [docs/researches/watchexec-vs-lsyncd/WATCHEXEC-VS-LSYNCD.md](docs/researches/watchexec-vs-lsyncd/WATCHEXEC-VS-LSYNCD.md).

## What the script changes

For each `*brave*.desktop` (configurable) under the container Desktop:

- `Exec=` → host wrapper (example: `brave-with-video-accelerated` → `email-dbx-start` → `brave-browser`)
- `Name=` — strip a Distrobox ` (on box)` suffix
- `StartupWMClass=` ← `Icon=` so the window matches the PWA icon
- Copy onto the host when the host file is missing **or** the rewritten content differs
- Delete host copies whose container file is gone (never delete `brave-browser.desktop`)

The script only reads files and writes the host applications directory. The box does not need to be running.

## Install (recommended)

1. Install the Distrobox readiness wrapper from [distrobox-readiness](https://github.com/archerallstars/distrobox-readiness) so PWA launches wait for the box.
2. Copy [templates/watch_browser_desktop.sh](templates/watch_browser_desktop.sh) to `~/.local/bin/watch_browser_desktop.sh` and set the configuration block (wrapper path, container Desktop path, browser substring).
3. Copy [templates/systemd/pwa-watcher.path](templates/systemd/pwa-watcher.path) and [templates/systemd/pwa-watcher.service](templates/systemd/pwa-watcher.service). Replace `CONTAINER` and the Desktop path. Keep the `.path` Desktop path in sync with `CONTAINER_DESKTOP_DIRECTORY` in the script.

```sh
install -m 0755 templates/watch_browser_desktop.sh ~/.local/bin/watch_browser_desktop.sh
mkdir -p ~/.config/systemd/user
cp templates/systemd/pwa-watcher.path ~/.config/systemd/user/
cp templates/systemd/pwa-watcher.service ~/.config/systemd/user/
# edit both files, then:
systemctl --user daemon-reload
systemctl --user enable --now pwa-watcher.path
# seed existing PWAs once:
~/.local/bin/watch_browser_desktop.sh
```

## Optional: watchexec inside the box

[templates/systemd/pwa-watcher-watchexec.service](templates/systemd/pwa-watcher-watchexec.service) is the proven in-container unit. Use it only if you want the same setup the author's machine runs. It needs watchexec **inside** the Distrobox and `After=` the readiness oneshot.

Do not use lsyncd. It would copy container `Exec=` lines onto the host and the launchers would miss the readiness wrapper.

## Related

- [distrobox-readiness](https://github.com/archerallstars/distrobox-readiness)
- [TESTING.md](TESTING.md) · [SECURITY.md](SECURITY.md)

## License

MIT
