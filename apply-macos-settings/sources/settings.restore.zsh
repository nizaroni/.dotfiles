#!/usr/bin/env zsh

# macOS settings (restore)
# Reverses sources/settings.zsh; paired by name and sourced by ../apply.zsh
# when run with --restore-default. Keep this script safe to rerun.
#
# apply.zsh restarts the affected apps after sourcing this file.

# Dock: reset the whole domain to restore the factory icons, auto-hide off,
# and the default delay/animation. This is the reliable way to bring back
# the default icon set (removing persistent-apps alone can come back empty).
defaults delete com.apple.dock 2>/dev/null || true

# Zoom: remove the scroll-to-zoom modifier override.
defaults delete com.apple.universalaccess HIDScrollZoomModifierMask 2>/dev/null || true

# Zoom: disable Ctrl+scroll to zoom.
defaults write com.apple.universalaccess closeViewScrollWheelToggle -bool false

# Scrolling: restore natural scrolling.
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool true
