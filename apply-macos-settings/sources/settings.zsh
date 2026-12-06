#!/usr/bin/env zsh

# macOS settings (apply)
# One of the Settings scripts sourced by ../apply.zsh.
# Keep this script safe to rerun (idempotent where possible).
#
# Settings are sorted alphabetically (case-insensitive) by their full
# `defaults write ...` command. apply.zsh restarts the affected apps after
# sourcing this file, so no restart commands belong here.
#
# Dock: auto-hide when not in use.
defaults write com.apple.dock autohide -bool true

# Dock: appear instantly (no hover delay).
defaults write com.apple.dock autohide-delay -float 0

# Dock: appear instantly (no slide animation).
defaults write com.apple.dock autohide-time-modifier -float 0

# Dock: remove pinned apps; open apps still appear.
# Note: intentionally leaves `persistent-others` alone, so stacks such as
# Downloads and the Trash stay on the right side of the Dock.
defaults write com.apple.dock persistent-apps -array

# Dock: clear the recent-apps list.
defaults write com.apple.dock recent-apps -array

# Dock: hide the recent/suggested apps section.
defaults write com.apple.dock show-recents -bool false

# Zoom: enable Ctrl+scroll to zoom.
defaults write com.apple.universalaccess closeViewScrollWheelToggle -bool true

# Zoom: make Control (0x40000) the scroll-to-zoom modifier.
defaults write com.apple.universalaccess HIDScrollZoomModifierMask -int 262144

# Scrolling: invert direction (turn "natural" scrolling off).
# apply.zsh applies this via activateSettings after sourcing.
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false
