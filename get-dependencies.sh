#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	base-devel               \
	ca-certificates-mozilla  \
	desktop-file-utils       \
	ffmpeg                   \
	git                      \
	glib2                    \
	hicolor-icon-theme       \
	vlc                      \
	vlc-plugin-aalib         \
	vlc-plugin-alsa          \
	vlc-plugin-aom           \
	vlc-plugin-aribb24       \
	vlc-plugin-aribb25       \
	vlc-plugin-ass           \
	vlc-plugin-avahi         \
	vlc-plugin-caca          \
	vlc-plugin-cddb          \
	vlc-plugin-dca           \
	vlc-plugin-dvb           \
	vlc-plugin-ffmpeg        \
	vlc-plugin-firewire      \
	vlc-plugin-fluidsynth    \
	vlc-plugin-freetype      \
	vlc-plugin-gme           \
	vlc-plugin-jack          \
	vlc-plugin-kate          \
	vlc-plugin-libsecret     \
	vlc-plugin-lirc          \
	vlc-plugin-live555       \
	vlc-plugin-mad           \
	vlc-plugin-mdns          \
	vlc-plugin-modplug       \
	vlc-plugin-mpeg2         \
	vlc-plugin-mtp           \
	vlc-plugin-musepack      \
	vlc-plugin-nfs           \
	vlc-plugin-notify        \
	vlc-plugin-samplerate    \
	vlc-plugin-sdl           \
	vlc-plugin-sftp          \
	vlc-plugin-soxr          \
	vlc-plugin-srt           \
	vlc-plugin-svg           \
	vlc-plugin-udev          \
	vlc-plugin-upnp          \
	vlc-plugin-x264          \
	vlc-plugin-x265          \
	vlc-plugin-zvbi

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano
