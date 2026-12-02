# SECURITY.md

This project has no credentials, tokens, or network API keys.

## What exists

- A host script that reads `.desktop` files from a Distrobox home Desktop directory and writes `~/.local/share/applications`.
- A systemd path unit (default template) that starts that script when the Desktop directory changes.
- An optional watchexec unit that `distrobox-enter`s the box and `distrobox-host-exec`s the same script.

## Who can run it

The logged-in user. The script only touches that user's applications directory. It does not parse untrusted remote content beyond whatever Chromium already wrote as a `.desktop` file in the box home.

## What this does not protect against

- A malicious `.desktop` already written inside the box. The rewrite changes `Exec=` to the host wrapper; it does not sandbox the PWA.
- `MakeDirectory=true` on the path unit creating an empty Desktop directory before the box exists. That is an empty folder, not a secret.

## README

See [README.md](README.md).
