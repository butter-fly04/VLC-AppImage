<div align="center">

# VLC-AppImage 🎬

[![GitHub Downloads](https://img.shields.io/github/downloads/butter-fly04/VLC-AppImage/total?logo=github&label=GitHub%20Downloads)](https://github.com/butter-fly04/VLC-AppImage/releases/latest)
[![CI Build Status](https://github.com/butter-fly04/VLC-AppImage/actions/workflows/appimage.yml/badge.svg)](https://github.com/butter-fly04/VLC-AppImage/releases/latest)
[![Latest Stable Release](https://img.shields.io/github/v/release/butter-fly04/VLC-AppImage)](https://github.com/butter-fly04/VLC-AppImage/releases/latest)

| Latest Stable Release | Upstream URL |
| :---: | :---: |
| [Click here](https://github.com/butter-fly04/VLC-AppImage/releases/latest) | [Click here](https://www.videolan.org/vlc/) |

</div>

---

VLC media player with the full plugin set: FFmpeg-based codec support, Blu-ray and DVD playback (including CSS/AACS/BD+ decryption libraries), subtitles, streaming, visualization and the Qt interface. The Torrent streaming plugin (`vlc-bittorrent`) is included as well.

This build deliberately omits two things found in some other VLC AppImages: the Java runtime (only needed for interactive Blu-ray menus — plain playback works without it) and theme tools such as Kvantum/qt6ct.

AppImage made using [quick-sharun](https://github.com/pkgforge-dev/Anylinux-AppImages/blob/main/useful-tools/quick-sharun.sh), which makes it extremely easy to turn any binary into a portable package reliably without using containers or similar tricks. 

**This AppImage bundles everything and it should work on any Linux distro, including old and musl-based ones.**

This AppImage doesn't require FUSE to run at all, thanks to the [uruntime](https://github.com/VHSgunzo/uruntime).

This AppImage is also supplied with a self-updater by default, so any updates to this application won't be missed, you will be prompted for permission to check for updates and if agreed you will then be notified when a new update is available.

Self-updater is disabled by default if AppImage managers like [am](https://github.com/ivan-hc/AM), [soar](https://github.com/pkgforge/soar) or [dbin](https://github.com/xplshn/dbin) exist, which manage AppImage updates.

---

More at: [AnyLinux-AppImages](https://pkgforge-dev.github.io/Anylinux-AppImages/)
