#!/bin/sh
# Launcher inside the sandbox.

# Keep settings in the normal ~/.config/QIDIStudio (exposed via finish-args)
# so they're shared with an existing AppImage/CachyBox install. Remove this
# line if you'd rather keep everything under ~/.var/app/io.github.QIDITECH.QIDIStudio.
export XDG_CONFIG_HOME="$HOME/.config"

export APPDIR=/app/qidi
# Prefer runtime libs over anything left bundled in the AppImage
export LD_LIBRARY_PATH="/app/lib:${LD_LIBRARY_PATH}"

exec /app/qidi/AppRun "$@"
