#!/usr/bin/env zsh

set -o errexit -o nounset -o pipefail

script_name=${0:A:t:r}
log() { print -r -- "[$script_name] $*" }
err() { print -u2 -r -- "[$script_name] error: $*" }

usage() {
	cat <<'EOF'
Usage: apply.zsh [--dry-run | --debug] [--restore-default]

  (no options)        Apply every sources/*.zsh (except *.restore.zsh).
  --restore-default   Run every sources/*.restore.zsh instead.
  --dry-run           Print the settings commands without running them.
  --debug             Like --dry-run, with mode/file diagnostics.
  -h, --help          Show this help.

Settings scripts are paired by name:

  sources/settings.zsh  <->  sources/settings.restore.zsh

Add more pairs by dropping in another set, e.g.:

  sources/dock.zsh      <->  sources/dock.restore.zsh

Settings scripts contain only settings commands. Afterwards apply.zsh
restarts the apps in `restart_apps` below (all via the same killall), then
re-applies input settings (scroll direction, etc.) without a logout.

Some settings live in TCC-protected domains (com.apple.universalaccess for
Zoom) that `defaults` can only write when the app running this script has
Full Disk Access. apply.zsh checks for that before changing anything.
EOF
}

mode=apply
script_kind=settings
dry_run=0
debug=0

for arg in "$@"; do
	case "$arg" in
		--dry-run)
			dry_run=1
			;;
		--debug)
			dry_run=1
			debug=1
			;;
		--restore-default)
			mode=restore
			script_kind=restore
			;;
		-h|--help)
			usage
			exit 0
			;;
		*)
			err "unknown option: $arg"
			usage >&2
			exit 2
			;;
	esac
done

if [[ "$(uname -s)" != "Darwin" ]]; then
	err "this tool requires macOS"
	exit 1
fi

script_dir=${0:A:h}
sources_dir="$script_dir/sources"

if [[ ! -d "$sources_dir" ]]; then
	err "sources directory not found: $sources_dir"
	exit 1
fi

# Apps to restart after sourcing the Settings scripts. Every restart is the
# same action (killall), so a list keeps them consistent as macOS coverage
# grows; add an app here when new settings touch another part of the OS.
restart_apps=(
	Dock
	SystemUIServer
)

# Pushes input settings (e.g. scroll direction) to the WindowServer without
# a logout. This is not a restart, so it is handled separately below.
activate_settings=/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings

# Collect files for the selected mode. The (N) glob qualifier makes an
# unmatched pattern expand to an empty array instead of erroring.
if [[ "$mode" == restore ]]; then
	files=( "$sources_dir"/*.restore.zsh(N) )
else
	all=( "$sources_dir"/*.zsh(N) )
	# Apply mode: drop the paired *.restore.zsh files from the full list.
	files=( "${all[@]:#*.restore.zsh}" )
fi

if (( ${#files[@]} == 0 )); then
	err "no $script_kind scripts found in $sources_dir"
	exit 1
fi

if (( debug )); then
	log "mode: $mode"
	log "sources: $sources_dir"
	for f in "${files[@]}"; do
		log "script: $f"
	done
fi

# Validate every file up front so a syntax error in a later file cannot
# leave the machine partially configured.
for f in "${files[@]}"; do
	if ! zsh -n "$f"; then
		err "syntax error: $f"
		exit 1
	fi
done

if [[ "$mode" == restore ]]; then
	action="restoring defaults"
	verb="restored"
else
	action="applying settings"
	verb="applied"
fi

if (( dry_run )); then
	log "dry run; $action (no changes will be made)"
	for f in "${files[@]}"; do
		log "$f"
		# Print only commands: drop comment-only and blank lines.
		grep -vE '^[[:space:]]*(#|$)' "$f" | sed 's/^/  /' || true
	done
	log "done (dry run)"
	exit 0
fi

# Some settings live in TCC-protected domains that `defaults` can only write
# when the app running this script has Full Disk Access (e.g.
# com.apple.universalaccess, which holds the Zoom preferences). Check up front,
# before changing anything, so a denied write cannot abort halfway and leave
# settings partially applied.
protected_domains=( com.apple.universalaccess )

needed_protected_domains=()
for domain in "${protected_domains[@]}"; do
	for f in "${files[@]}"; do
		if grep -qF "defaults write $domain" "$f" ||
			grep -qF "defaults delete $domain" "$f"; then
			needed_protected_domains+=( "$domain" )
			break
		fi
	done
done

# `defaults read` works without Full Disk Access, so probe writability with a
# throwaway key and remove it again.
denied_domains=()
for domain in "${needed_protected_domains[@]}"; do
	probe_key="__apply_zsh_full_disk_access_probe__"
	if defaults write "$domain" "$probe_key" -bool true >/dev/null 2>&1; then
		defaults delete "$domain" "$probe_key" >/dev/null 2>&1 || true
	else
		denied_domains+=( "$domain" )
	fi
done

if (( ${#denied_domains[@]} )); then
	err "Full Disk Access is required to write: ${denied_domains[*]}"
	err "Grant it to the app you run this script from, then restart that app:"
	err "  System Settings > Privacy & Security > Full Disk Access"
	err "If it is already listed, remove it with '-' and re-add it with '+'."
	exit 1
fi

log "$action"
for f in "${files[@]}"; do
	# Source in a subshell so variables, functions and shell options set
	# by one Settings script cannot leak into the runner or other scripts.
	( source "$f" )
	log "$verb $f"
done

# Make the new settings take effect. Each restart is the same action, so
# loop over the app list instead of duplicating killall calls.
log "restarting ${restart_apps[*]}"
for app in "${restart_apps[@]}"; do
	killall "$app" 2>/dev/null || true
done

# Re-apply input settings to the WindowServer without a logout. Private
# helper; skip it if it is unavailable.
[[ -x "$activate_settings" ]] && "$activate_settings" -u >/dev/null 2>&1 || true

log "done"
