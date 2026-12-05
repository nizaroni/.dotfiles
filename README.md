.dotfiles
=========

Personal dotfiles.

Structure
---------

- `deploy-dotfiles/` — deploys source dotfiles to their target locations.
  - `deploy.zsh` — entrypoint.
  - `deploy-map.txt` — deploy map (source dotfile -> target path).
  - `sources/` — source dotfiles.

Usage
-----

Deploy dotfiles:

```sh
./deploy-dotfiles/deploy.zsh
```

Preview dotfile deployment (no changes):

```sh
./deploy-dotfiles/deploy.zsh --dry-run
```

Commits
-------

This project uses [gitmoji](https://gitmoji.dev/) for commits.
Make commits with `npx gitmoji-cli --commit`.
