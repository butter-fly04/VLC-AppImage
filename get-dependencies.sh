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
	gtk3                     \
	hicolor-icon-theme       \
	vlc                      \
	vlc-plugins-all

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building vlc-bittorrent plugin from AUR..."
echo "---------------------------------------------------------------"
( cd /tmp && make-aur-package vlc-bittorrent )
