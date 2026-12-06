.dotfiles
=========

Personal dotfiles and macOS setup scripts.

Structure
---------

- `deploy-dotfiles/` — deploys source dotfiles to their target locations.
  - `deploy.zsh` — entrypoint.
  - `deploy-map.txt` — deploy map (source dotfile -> target path).
  - `sources/` — source dotfiles.
- `apply-macos-settings/` — applies and restores macOS system settings.
  - `apply.zsh` — entrypoint; restarts affected apps after applying.
  - `sources/` — any number of settings scripts, each optionally paired with
    a reverse `*.restore.zsh` script.

Usage
-----

Deploy dotfiles:

```sh
./deploy-dotfiles/deploy.zsh
```

Dry-run dotfile deployment (no changes):

```sh
./deploy-dotfiles/deploy.zsh --dry-run
```

Apply macOS settings:

```sh
./apply-macos-settings/apply.zsh
```

Some settings (e.g. Zoom) live in TCC-protected domains that `defaults` can
only write when the app running the script has Full Disk Access. Grant it to
your terminal app in **System Settings → Privacy & Security → Full Disk
Access**; `apply.zsh` checks this before making any changes.

Dry-run or debug macOS settings (no changes):

```sh
./apply-macos-settings/apply.zsh --dry-run
./apply-macos-settings/apply.zsh --debug
```

Restore macOS defaults:

```sh
./apply-macos-settings/apply.zsh --restore-default
```

Dry-run or debug the restore (no changes):

```sh
./apply-macos-settings/apply.zsh --restore-default --dry-run
./apply-macos-settings/apply.zsh --restore-default --debug
```

Show help for either entrypoint:

```sh
./deploy-dotfiles/deploy.zsh --help
./apply-macos-settings/apply.zsh --help
```

Settings scripts are paired by name: `sources/<name>.zsh` applies settings and
`sources/<name>.restore.zsh` restores them. Add a new pair to add a new group
of settings. When new settings affect another part of macOS, add its app to the
`restart_apps` list in `apply.zsh`.

Commits
-------

This project uses [gitmoji](https://gitmoji.dev/) for commits.
Make commits with `npx gitmoji-cli --commit`.
