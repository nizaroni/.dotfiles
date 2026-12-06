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
A source file that applies **macOS settings**. The **Apply entrypoint** sources one or more of these. It is not deployed as a **Dotfile**.
_Avoid_: defaults script, config script, mac config, module

**Restore script**:
A **Settings script** that reverses the **macOS settings** applied by another **Settings script**. It is paired by filename: `name.zsh` and `name.restore.zsh`.
_Avoid_: undo script, reset script, revert config

**Apply**:
Run one or more **Settings scripts** to set **macOS settings**. This should be safe to rerun where possible.
_Avoid_: install, configure

**Restore**:
Run **Restore scripts** to return **macOS settings** to their defaults. This is the inverse of **Apply**.
_Avoid_: reset, undo, revert

**Apply entrypoint**:
The script that sources the repository's **Settings scripts** to **Apply** macOS settings, or their **Restore scripts** to **Restore** defaults. It also runs the **Restart actions** and any non-restart follow-ups.
_Avoid_: setup script, bootstrap script

**Restart action**:
Restarting an app after **Apply** or **Restore** so **macOS settings** take effect (for example, the Dock or `SystemUIServer`). Every restart is the same action, so the affected apps are kept in one list and killed in a loop. Non-restart follow-ups (such as `activateSettings`) are handled separately.
_Avoid_: refresh command, reload step

**Dry run** (`--dry-run`):
Showing the commands an **entrypoint** would run without executing them. Supported by both the **Deploy entrypoint** and the **Apply entrypoint**.
_Avoid_: preview, test run, simulation

**Debug** (`--debug`):
A **Dry run** of the **Apply entrypoint** that also prints diagnostics such as the selected mode and source files. The **Deploy entrypoint** does not support it.
_Avoid_: verbose, trace

**Sources directory**:
A task folder's `sources/` directory containing the source inputs used by that task's entrypoint (either **Source dotfiles** or **Settings scripts**).
_Avoid_: managed folder, config folder

## Relationships

- A **Deploy entrypoint** reads a **Deploy map** and deploys each **Source dotfile** to a **Target dotfile**.
- An **Apply entrypoint** sources **Settings scripts** to apply **macOS settings**, or **Restore scripts** to restore them.
- A **Restore script** reverses its paired **Settings script**; **Restore** is the inverse of **Apply**.
- An **Apply entrypoint** runs its **Restart actions** and non-restart follow-ups once after applying or restoring.
- A **Dry run** shows an **entrypoint**'s commands without deploying, applying, or restoring anything.
- **Debug** is a **Dry run** of the **Apply entrypoint** that also prints diagnostics.
- **Dotfiles** are deployed; **macOS settings** are applied or restored.

## Flagged ambiguities

- "Config" was used for both app dotfiles and macOS preferences. Resolved: use **Dotfile** for app/tool runtime files and **macOS setting** for system preferences.
- "Managed" was used to mean tracked source files. Resolved: use **Source dotfile** or source-of-truth file.
- "Module" was used for individual files under `sources/`. Resolved: use **Settings script** (and **Restore script**).
