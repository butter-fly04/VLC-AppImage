#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q vlc | awk '{print $2}' | cut -d- -f1) # example command to get version of application here
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/256x256/apps/vlc.png
export DESKTOP=/usr/share/applications/vlc.desktop
export DEPLOY_LOCALE=1

# Deploy dependencies. VLC loads almost everything (Qt GUI, codecs, demuxers,
# outputs) as dlopened plugins from /usr/lib/vlc, so deploy that whole tree
# along with the main binary; quick-sharun pulls in each plugin's library
# closure (ffmpeg, Qt6, GStreamer base libs, libbluray, lua, ...).
quick-sharun /usr/bin/vlc \
             /usr/lib/vlc

# quick-sharun does not copy plugins.dat (it is neither a library nor an
# executable), so regenerate the plugin cache against the bundled plugins.
# If the cached absolute paths do not match the AppImage mountpoint at
# runtime, VLC simply rescans the plugin directory.
LD_LIBRARY_PATH=./AppDir/lib /usr/lib/vlc/vlc-cache-gen "$(pwd)/AppDir/lib/vlc/plugins" || true
rm -f ./AppDir/lib/vlc/vlc-cache-gen

# quick-sharun strips DBusActivatable from the desktop file; drop the matching
# D-Bus service file too, since its Exec path is not valid inside the AppImage.
rm -f ./AppDir/share/dbus-1/services/org.videolan.VLC.service

# Sanity checks
test -x ./AppDir/bin/vlc
test -f ./AppDir/vlc.desktop
ls ./AppDir/lib/libvlc.so* >/dev/null
ls ./AppDir/lib/libQt6Widgets.so* >/dev/null
test -f ./AppDir/lib/vlc/plugins/gui/libqt_plugin.so
ls ./AppDir/lib/vlc/plugins/*/*.so >/dev/null
test -s ./AppDir/lib/vlc/plugins/plugins.dat

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the final app
quick-sharun --test ./dist/*.AppImage
