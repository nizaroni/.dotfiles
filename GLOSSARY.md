# Dotfiles Glossary

Terms for this repository's dotfile deployment and macOS settings workflow.

## Language

**Dotfile**:
A runtime configuration file for a tool or app, such as `vimrc`.
_Avoid_: config, config file

**Source dotfile**:
The source-of-truth **Dotfile** stored in this repository.
_Avoid_: managed dotfile, local config

**Target dotfile**:
The deployed **Dotfile** at its destination path on the machine (for example, `~/.vimrc`).
_Avoid_: copy, installed config

**Deploy**:
Place a **Source dotfile** at its **Target dotfile** location (usually by symlink). This is repeatable.
_Avoid_: install, copy, sync

**Deploy map**:
The input file that maps each **Source dotfile** name to a **Target dotfile** path for the **Deploy entrypoint**.
_Avoid_: link map, manifest, install config

**Deploy entrypoint**:
The script that reads the **Deploy map** and performs **Deploy** actions for **Source dotfiles**.
_Avoid_: install script

**macOS setting**:
A system preference value on macOS (for example, a Finder or Dock preference).
_Avoid_: mac config, dotfile, Mac setting

**Settings script**:
An executable source file that applies **macOS settings** when run. It is not deployed as a **Dotfile**.
_Avoid_: defaults script, config script, mac config

**Apply**:
Run a **Settings script** to set **macOS settings**. This should be safe to rerun where possible.
_Avoid_: install, configure

**Apply entrypoint**:
The script that runs the repository's **Settings scripts** to **Apply** macOS settings.
_Avoid_: setup script, bootstrap script

**Sources directory**:
A task folder's `sources/` directory containing the source inputs used by that task's entrypoint (either **Source dotfiles** or **Settings scripts**).
_Avoid_: managed folder, config folder

## Relationships

- A **Deploy entrypoint** reads a **Deploy map** and deploys each **Source dotfile** to a **Target dotfile**.
- An **Apply entrypoint** runs a **Settings script** to apply **macOS settings**.
- **Dotfiles** are deployed; **macOS settings** are applied.

## Flagged ambiguities

- "Config" was used for both app dotfiles and macOS preferences. Resolved: use **Dotfile** for app/tool runtime files and **macOS setting** for system preferences.
- "Managed" was used to mean tracked source files. Resolved: use **Source dotfile** or source-of-truth file.
