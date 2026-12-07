#!/bin/sh
# Launcher inside the sandbox. Replaces the AppImage's AppRun, which only set
# LD_LIBRARY_PATH (not needed: bundled FFmpeg lives in /app/lib) and LC_ALL=C.

# QIDI Studio stores everything in $XDG_CONFIG_HOME/QIDIStudio. Point it at the
# host's ~/.config (exposed via finish-args) so settings, printers and profiles
# are shared with an existing AppImage install. Remove this line to keep them
# under ~/.var/app/io.github.pekulior_sudo.QIDIStudio instead.
export XDG_CONFIG_HOME="$HOME/.config"

# Upstream AppRun workaround: Bambu-based slicers can crash with some locales.
export LC_ALL=C

exec /app/qidi/bin/qidi-studio "$@"
