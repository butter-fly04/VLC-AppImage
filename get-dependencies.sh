#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	autoconf-archive         \
	base-devel               \
	boost                    \
	ca-certificates-mozilla  \
	desktop-file-utils       \
	ffmpeg                   \
	git                      \
	glib2                    \
	gtk3                     \
	hicolor-icon-theme       \
	libtorrent-rasterbar     \
	vlc                      \
	vlc-plugins-all

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building vlc-bittorrent plugin from upstream..."
echo "---------------------------------------------------------------"
# The AUR package (2.16) does not compile against libtorrent 2.1: it defaults
# to C++14 and uses implicit conversions to libtorrent's strong typedefs,
# both fixed on upstream master.
git clone https://github.com/johang/vlc-bittorrent ./vlc-bittorrent
(
	cd ./vlc-bittorrent
	autoreconf -i
	./configure --prefix=/usr --libdir=/usr/lib/vlc/plugins/bittorrent
	make -j"$(nproc)"
	make install
)
