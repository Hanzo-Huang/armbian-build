Board-specific KICKPI K7 additions for the Rockchip 6.1 vendor kernel.

Upstream Armbian policy for the vendor kernels is to send patches to
`armbian/linux-rockchip` directly (hence the note that used to be here).
The files in this directory are KICKPI K7 board bring-up material that is not
part of the SoC vendor tree and is kept in the build framework instead:

* `dt/rk3576-kickpi-k7.dts` — K7 board device tree (copied into
  `arch/arm64/boot/dts/rockchip/` by the patching config).
* `overlay/*.dts` — the four KICKPI MIPI-DSI LCD overlays, plus the overlay
  `Makefile` (upstream rk-6.1-rkr7.2 Makefile + the KICKPI .dtbo targets).
* `002-panel-simple-gt9xx-fix-tp-power-from-panel-power.patch` — ties GT9xx
  touch panel suspend/resume to the panel power state (panel-simple notifier).
* `003-touchscreen-ft8756-add-ft8756-driver.patch` — FocalTech FT8756
  touchscreen driver (K7 LCD kits use it as an alternative to GT9xx).

Everything here was re-checked against `rk-6.1-rkr7.2`; the two patches apply
with (context-free) line offsets only.