#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "1. Updating /boot/efi/cmdline.txt with hdmi.audio_channels=2..."
sudo sed -i 's/ hdmi.audio_channels=[0-9]//g; s/$/ hdmi.audio_channels=2/' /boot/efi/cmdline.txt

echo "2. Installing PipeWire PCM-only rule..."
mkdir -p ~/.config/wireplumber/wireplumber.conf.d
cp "$SCRIPT_DIR/50-ps5-pcm-only.conf" ~/.config/wireplumber/wireplumber.conf.d/

echo "3. Installing sound-fix command..."
sudo cp "$SCRIPT_DIR/sound-fix" /usr/local/bin/sound-fix
sudo chmod +x /usr/local/bin/sound-fix

echo "4. Restarting audio stack..."
systemctl --user restart pipewire pipewire-pulse wireplumber
sleep 1
pactl set-card-profile alsa_card.pci-0000_20_00.1 output:hdmi-stereo
pactl set-default-sink alsa_output.pci-0000_20_00.1.hdmi-stereo
pactl set-sink-volume alsa_output.pci-0000_20_00.1.hdmi-stereo 100%

echo "✅ Done! Please shut down your PS5 completely and reboot to apply kernel changes."
