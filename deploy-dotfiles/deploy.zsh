#!/usr/bin/env zsh

set -o errexit -o nounset -o pipefail

script_name=${0:A:t:r}
log() { print -r -- "[$script_name] $*" }
err() { print -u2 -r -- "[$script_name] error: $*" }

usage() {
	cat <<'EOF'
Usage: deploy.zsh [--dry-run]

  (no options)        Link every dotfile in deploy-map.txt.
  --dry-run           Print the ln commands without running them.
  -h, --help          Show this help.
EOF
}

dry_run=0
for arg in "$@"; do
	case "$arg" in
		--dry-run)
			dry_run=1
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

script_dir=${0:A:h}
map_file="$script_dir/deploy-map.txt"

if (( dry_run )); then
	log "dry run; linking dotfiles (no changes will be made)"
else
	log "linking dotfiles"
fi

while IFS= read -r line || [[ -n "$line" ]]; do
	# Skip blank lines and comments
	[[ -z "$line" || "$line" == \#* ]] && continue

	if [[ "$line" != *" -> "* ]]; then
		err "invalid deploy map entry (expected 'source -> target'): $line"
		exit 1
	fi

	source_name=${line%% -> *}
	target_spec=${line#* -> }
	source_path="$script_dir/sources/$source_name"
	target_path=${target_spec/#\~/$HOME}

	if [[ ! -e "$source_path" ]]; then
		err "source dotfile not found: $source_path"
		exit 1
	fi

	if (( dry_run )); then
		log "$source_name -> $target_path"
		print -r -- "  ln -sfn $source_path $target_path"
	else
		mkdir -p "${target_path:h}"
		ln -sfn "$source_path" "$target_path"
		log "linked $source_name -> $target_path"
	fi
done < "$map_file"

if (( dry_run )); then
	log "done (dry run)"
else
	log "done"
fi
