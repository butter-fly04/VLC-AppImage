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
# Qt only enters through VLC's dlopened GUI plugin, so quick-sharun's Qt
# auto-detection (which scans the main binaries) misses it; force deployment
# so the platform/platformtheme/input plugins are bundled.
export DEPLOY_QT=1
export QT_DIR=qt6
# Do not bundle GPU/Mesa drivers (tens of MB). quick-sharun ships zero
# drivers and forwards OpenGL/EGL/GLES plus dlopened VA-API drivers to the
# host stack via cross-libc-dlopen, so hardware acceleration keeps working.
export USE_HOST_DRIVERS=1

# Deploy dependencies. VLC loads almost everything (Qt GUI, codecs, demuxers,
# outputs) as dlopened plugins from /usr/lib/vlc, so deploy that whole tree
# along with the main binary; quick-sharun pulls in each plugin's library
# closure (ffmpeg, Qt6, lua, ...).
quick-sharun /usr/bin/vlc \
             /usr/lib/vlc \
             /usr/lib/libQt6Gui.so*

# libva (bundled as a dependency of the VA-API plugins) is Arch-built and
# defaults to /usr/lib/dri; include the common host driver directories so
# VA-API hardware decoding finds the host's drivers on any distro.
echo 'LIBVA_DRIVERS_PATH=/usr/lib/dri:/usr/lib/x86_64-linux-gnu/dri:/usr/lib/aarch64-linux-gnu/dri:/usr/lib64/dri:/run/opengl-driver/lib/dri' >> ./AppDir/.env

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
find ./AppDir -name 'libqxcb.so' | grep -q .
# Hardware-accelerated decode/output plugins stay bundled; only the GPU
# driver libraries themselves come from the host (USE_HOST_DRIVERS).
ls ./AppDir/lib/libva.so* >/dev/null
test -f ./AppDir/lib/vlc/plugins/codec/libvaapi_plugin.so
test -f ./AppDir/lib/vlc/plugins/codec/libvaapi_drm_plugin.so
test -f ./AppDir/lib/vlc/plugins/video_output/libgl_plugin.so
test -f ./AppDir/lib/vlc/plugins/video_output/libglx_plugin.so
test -f ./AppDir/lib/vlc/plugins/vdpau/libvdpau_avcodec_plugin.so
# Excluded plugins and Mesa DRI drivers must not be present
for f in libsmb_plugin.so libgstdecode_plugin.so libstream_out_chromecast_plugin.so \
         libprojectm_plugin.so libdvdread_plugin.so liblibbluray_plugin.so \
         libaccess_bittorrent_plugin.so; do
	! find ./AppDir/lib/vlc -name "$f" | grep -q .
done
test ! -d ./AppDir/lib/dri

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the final app. VLC refuses to run as root, and the CI container runs
# as root, so drop to an unprivileged user for the test when needed.
if [ "$(id -u)" = 0 ]; then
	id tester >/dev/null 2>&1 || useradd -m tester
	mkdir -p /tmp/qs-test-tmp /tmp/qs-runtime
	chmod 777 /tmp/qs-test-tmp
	chown tester /tmp/qs-runtime
	chmod a+rwX .
	chmod a+rwX ./dist
	su tester -s /bin/sh -c 'TMPDIR=/tmp/qs-test-tmp XDG_RUNTIME_DIR=/tmp/qs-runtime HOME=/home/tester quick-sharun --test ./dist/*.AppImage'
else
	quick-sharun --test ./dist/*.AppImage
fi
