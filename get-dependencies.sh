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
# vlc-bittorrent's configure defaults to C++14, but libtorrent 2.1 headers
# require C++17 (std::string_view, std::variant). Append the flag to
# makepkg.conf so it appears after -std=c++14 on the compile line.
echo 'CXXFLAGS="$CXXFLAGS -std=c++17"' >> /etc/makepkg.conf
( cd /tmp && make-aur-package vlc-bittorrent )
