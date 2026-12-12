# HDMI Audio & eARC Fix (`hdmi.audio_channels` + PipeWire PCM)

By default, the PS5's `FLAVA3` HDMI bridge initializes audio for the maximum channel count advertised in the TV's EDID (typically 8 channels on LG OLED TVs) and passes compressed bitstreams (`AC3`, `DTS`, `EAC3`) directly over `IEC958`. On Linux, this causes:
- Cold-start silence on HDMI audio until a stereo stream plays first.
- Audio dropouts when switching movie audio tracks on the fly.
- Audio buffer looping/stuttering when pausing media players.
- Disabled volume control in Linux and media players (volume locked to the soundbar/AVR).

This fork solves all of these issues via `patches/0019-ps5-hdmi-audio-channels.patch` (ported from `VivaLaVent/ps5-bazzite-deck`) and a PipeWire `IEC958` PCM-only rule.

---

## 1. TV & Soundbar / AVR Configuration (Zero-Latency eARC)

To prevent internal TV audio buffering (300–500 ms eARC lag):
1. Connect the PS5 to a standard HDMI input on your TV, and connect your soundbar/AVR to the TV's **HDMI eARC** port.
2. Configure your TV audio settings (LG OLED / webOS example):
   - **eARC Support:** `On`
   - **HDMI Input Audio Format:** `Bitstream`
   - **Digital Sound Output:** `Pass-Through` *(do not use `Auto` or `PCM`)*
   - **AV Sync Adjustment → Bypass:** `On`

---

## 2. Installation

### Option A: Prebuilt Kernel from Releases (Recommended)
1. Download `ps5-kernel-7.3.5-pc8fe-bc2-audio.tar.zst` and its `.sha256` file from this repository's **Releases** page, verify the checksum, and extract it to `/`:
   ```bash
   sha256sum -c ps5-kernel-7.3.5-pc8fe-bc2-audio.tar.zst.sha256
   sudo tar --zstd -xf ps5-kernel-7.3.5-pc8fe-bc2-audio.tar.zst -C /
   ```
2. Run the one-click system configuration script:
   ```bash
   cd ~/PS5-CachyOS/audio-fix
   ./install-audio-fix.sh
   ```
3. Shut down the PS5 completely and boot back into Linux via payload.

### Option B: Building the Kernel from Source
Follow `kernel/KERNEL-SOURCE.md` and apply `patches/0019-ps5-hdmi-audio-channels.patch` on top of patches `0005`–`0018`, then run `./install-audio-fix.sh`.

---

## 3. Instant HDMI Bridge Reset (`sound-fix`)

`install-audio-fix.sh` installs `/usr/local/bin/sound-fix`, which triggers a 1-second hardware hotplug reset (`trigger_hotplug`) if the `FLAVA3` bridge ever loses sync after a display mode switch—recovering audio without closing running games or media players.

---

## 4. Optional: Unlocking Native 2K (`2560x1440 @ 120 Hz`) on LG OLED TVs

TVs such as the LG C4 do not list `2560x1440` in their standard EDID modes, and the stock kernel restricts 1440p timings to `htotal=2720`. If you build the kernel from source and want `2560x1440 @ 120 Hz` available in KDE and Gaming Mode on an LG OLED TV, edit `drivers/ps5/hdmi.c`:

1. In `isHdmiModeStock()`, allow all valid 1440p timings up to 600 MHz:
   ```c
   if (mode->hdisplay == 2560 && mode->vdisplay == 1440)
       return hasPlainSyncFlags(mode) && isTimingValid(mode) && mode->clock <= 600000;
   ```
2. In `isManualMode()` and `isHdmiModeValid()`, replace `isManualTiming(mode)` for `2560x1440` with `hasPlainSyncFlags(mode) && isTimingValid(mode)`.
3. Rebuild `bzImage` (`make -j16 bzImage`) and copy it to `/boot/efi/bzImage`.
