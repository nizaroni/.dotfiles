#!/usr/bin/env zsh

set -o errexit -o nounset -o pipefail

script_dir=${0:A:h}
map_file="$script_dir/deploy-map.txt"

while IFS= read -r line || [[ -n "$line" ]]; do
	# Skip blank lines and comments
	[[ -z "$line" || "$line" == \#* ]] && continue

	if [[ "$line" != *" -> "* ]]; then
		print -u2 "Invalid entry (expected 'source -> target'): $line"
		exit 1
	fi

	source_name=${line%% -> *}
	target_spec=${line#* -> }
	source_path="$script_dir/sources/$source_name"
	target_path=${target_spec/#\~/$HOME}

	if [[ ! -e "$source_path" ]]; then
		print -u2 "Source dotfile not found: $source_path"
		exit 1
	fi

	mkdir -p "${target_path:h}"

	if [[ "${1:-}" == "--debug" || "${1:-}" == "--dry-run" ]]; then
		print "ln -sfn $source_path $target_path"
	else
		ln -sfn "$source_path" "$target_path"
		print "Linked $source_name -> $target_path"
	fi
done < "$map_file"
