# Agent notes

- Default install: `pwa-watcher.path` + oneshot `pwa-watcher.service`. Not live-tested.
- Proven on the author's machine: watchexec unit. Do not switch that live unit from this repo.
- Do not recommend lsyncd for this rewrite.
- Live-verify boxes: [TESTING.md](TESTING.md)
- Feature: [docs/features/pwa-sync/PWA-SYNC.md](docs/features/pwa-sync/PWA-SYNC.md)
- Comparison: [docs/researches/watchexec-vs-lsyncd/WATCHEXEC-VS-LSYNCD.md](docs/researches/watchexec-vs-lsyncd/WATCHEXEC-VS-LSYNCD.md)
- Pair with [distrobox-readiness](https://github.com/archerallstars/distrobox-readiness) so `Exec=` goes through the gate.
