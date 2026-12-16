# AURKNIX on Amlogic GX (S905X / S905D / S905W / GXBB)

AURKNIX image for Amlogic GXL/GXBB (S905X family) TV boxes, based on the
mainline Linux 6.16 kernel with the lima GPU driver and mesa GLES.

## Boot

- Write the image to a USB stick or SD card, insert it into the box and boot.
- The stock Amlogic bootloader chain-loads the image from removable media;
  on most boxes you need to hold the reset button (AV jack) while powering on.
- If your box needs a specific device tree, copy the matching
  `meson-gxl-*.dtb` to the boot partition as `dtb.img` (P212 reference boards
  work with `meson-gxl-s905x-p212.dtb`).

## Hardware support

- HDMI video/audio: mainline meson-drm + dw-hdmi
- GPU: Mali-450 via lima (GLES2)
- Ethernet: stmmac/dwmac-meson
- WiFi/BT: brcmfmac SDIO (needs firmware on the boot partition)

## Supported emulators and cores

See the main ROCKNIX documentation. All aarch64 libretro cores and standalone
emulators shipped by the distribution are supported on this device.
