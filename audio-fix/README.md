# PS5 HDMI Audio Fix (Zero-Latency eARC, Track Switching & Volume Control)

This folder contains the system configuration and one-click installer for the custom `7.3.5-pc8fe-bc2` kernel with the `hdmi.audio_channels` patch.

## Quick Install
1. Download `ps5-kernel-7.3.5-pc8fe-bc2-audio.tar.zst` from **Releases** and extract it to `/` (`sudo tar --zstd -xf ps5-kernel-7.3.5-pc8fe-bc2-audio.tar.zst -C /`).
2. Run `./install-audio-fix.sh`.
3. Shut down the PS5 completely and boot back into Linux.
