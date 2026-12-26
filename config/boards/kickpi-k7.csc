# Rockchip RK3576 octa core
BOARD_NAME="KICKPI K7"
BOARDFAMILY="rk35xx"
BOOT_SOC="rk3576"
BOARD_MAINTAINER="kickpi"
BOARD_VENDOR="kickpi"
INTRODUCED="2025"
BOOTCONFIG="kickpi-k7-rk3576_defconfig"
# Logo-only quiet boot.  BOOT_LOGO="desktop" makes the framework install armbian-plymouth-theme and
# write bootlogo=true into /boot/armbianEnv.txt; config/bootscripts/boot-rk3576.cmd then puts
# `splash plymouth.ignore-serial-consoles` on the kernel command line, so plymouthd comes up in the
# initramfs and shows the Armbian logo instead of kernel/systemd text.
#
# The `Begin: Running /scripts/init-premount ...` hang of the previous build happened because
# plymouthd initialised the RK3576 DRM device *inside* the initramfs while no panel was enabled at
# all (no connected connector, no backlight driver yet).  It is fixed by two things that are both in
# place now: the 5" MIPI-DSI panel (F050008M01) is enabled by default through `overlays=` below, and
# module-init-tools force-loads panel-simple + pwm_bl + panfrost before init-premount - see
# image_specific_armbian_env_ready__kickpi_k7_boot_logo() and
# post_family_tweaks__kickpi_k7_boot_splash().
BOOT_LOGO="desktop"
BOOT_FDT_FILE="rockchip/rk3576-kickpi-k7.dtb"
BOOT_SCENARIO="spl-blobs"
LINUXCONFIG='linux-rk3576-kickpi'
KERNEL_TARGET="vendor"
FULL_DESKTOP="yes"
IMAGE_PARTITION_TABLE="gpt"
PACKAGE_LIST_BOARD="vim rfkill bluetooth bluez bluez-tools alsa-ucm-conf cloud-guest-utils busybox net-tools"
# No Qt/PyQt packages are pulled in for first boot any more: the custom GUI wizard is gone and the
# stock `armbian-firstlogin` questionnaire runs on the serial/tty1 console instead (it needs no
# extra packages).  Only the default font of the minimal KDE tier is added here:
#   fonts-dejavu-core   2.37-8build1     main      (default font on the minimal KDE tier)
PACKAGE_LIST_BOARD+=" fonts-dejavu-core"
# kscreen (4:6.6.5, /usr/bin/kscreen-doctor) is what kickpi-mipi-default-scale uses to
# set the MIPI panel's 125% default scale.  It is already pulled in by the kde-plasma
# desktop (verified in the built image), but it is listed explicitly so the helper can
# never end up in an image without its tool.
PACKAGE_LIST_BOARD+=" kscreen"
# Virtual keyboard for touchscreens (MIPI panel + DP/USB touch monitors).  Checked against the
# resolute arm64 indexes (ports.ubuntu.com/ubuntu-ports/dists/resolute/universe) first; the
# image then pulled the newer resolute-updates builds in the last column:
#   plasma-keyboard                      4:6.6.4-0ubuntu1   6.6.6-0ubuntu0.1   universe
#        the native Plasma 6 Wayland on-screen keyboard (input-method-v1 protocol); ships
#        /usr/share/applications/org.kde.plasma.keyboard.desktop, which is what KWin's
#        [Wayland] InputMethod= below points at.  Depends on qt6-virtualkeyboard-plugin,
#        qml6-module-qtquick-virtualkeyboard, org.kde.layershell and the Breeze VK style.
#   qt6-virtualkeyboard-plugin           6.10.2+dfsg-1     6.10.2+dfsg-1      universe
#        Qt 6 platform input-context plugin; this is what SDDM (`InputMethod=qtvirtualkeyboard`)
#        loads for the login screen.  Listed explicitly: sddm only Suggests the keyboard.
#   qml6-module-qtquick-virtualkeyboard  6.10.2+dfsg-1     6.10.2+dfsg-1      universe
#        QML module the Qt 6 virtual keyboard needs at runtime (SDDM greeter + plasma-keyboard).
# maliit-keyboard (2.3.1-6build1) exists too, but it is the Qt5/maliit-framework keyboard that
# Plasma 6.6 replaced with plasma-keyboard and would drag in a complete Qt5 stack - not used.
PACKAGE_LIST_BOARD+=" plasma-keyboard qt6-virtualkeyboard-plugin qml6-module-qtquick-virtualkeyboard"
# RK3576 GPU (Mali-G52 via Panfrost) — Mesa userspace.  In Ubuntu 24.04+ (resolute) the
# Gallium drivers were split out of libgl1-mesa-dri into mesa-libgallium, and
# /usr/lib/aarch64-linux-gnu/dri/panfrost_dri.so is a symlink to the (thin) libdril_dri.so
# loader, so mesa-libgallium must be listed explicitly: it carries the actual Panfrost
# Gallium driver (verified against the resolute arm64 indexes, Mesa 26.2.4).
PACKAGE_LIST_BOARD+=" mesa-libgallium libgl1-mesa-dri libglx-mesa0 libegl-mesa0 libgles2 libgbm1"
PACKAGE_LIST_BOARD+=" mesa-utils mesa-vulkan-drivers mesa-va-drivers libva2 libva-drm2 gstreamer1.0-gl"
# Desktop / browser usability.  All names verified against the resolute arm64 indexes
# (ports.ubuntu.com + apt.armbian.com) before adding them here:
#   fonts-noto-cjk        1:20240730+repack1-1build1  main        (CJK glyphs for Chromium/KDE)
#   kde-spectacle          4:6.6.6-0ubuntu0.1          universe    (in resolute the KDE screenshot
#                                                                 tool is renamed from `spectacle`)
#   ark                    4:25.12.3-0ubuntu1          universe    (archive manager)
#   gwenview               4:25.12.3-0ubuntu1          universe    (image viewer)
#   okular                 4:25.12.3-0ubuntu1          universe    (PDF viewer)
#   libspa-0.2-bluetooth   1.6.2-1ubuntu1.3            main        (PipeWire BT audio, A2DP/HSP)
#   ffmpeg (native resolute arm64, software codecs; no rkmpp in Ubuntu's build, see below)
PACKAGE_LIST_BOARD+=" fonts-noto-cjk kde-spectacle ark gwenview okular libspa-0.2-bluetooth ffmpeg"
# mDNS / .local: `ssh user@kickpi-k7.local` (and any other .local name) works out of the box.
#   avahi-daemon   0.8-18ubuntu1  main   -> the mDNS/DNS-SD responder (pulls in libavahi-core7 +
#                                            libavahi-common3); ships avahi-daemon.{service,socket},
#                                            both enabled on install by dh_installsystemd.
#   libnss-mdns    0.15.1-5       main   -> NSS plugin (libnss_mdns4_minimal.so.2 etc.); its postinst
#                                            inserts `mdns4_minimal [NOTFOUND=return]` before `dns` on
#                                            the `hosts:` line of /etc/nsswitch.conf (dh_installnss),
#                                            which is what makes getaddrinfo() resolve *.local names.
# Both versions verified against dists/resolute/main/binary-arm64 (arm64 Packages) before adding.
# post_family_tweaks__kickpi_k7_mdns() below enables avahi-daemon.service and installs the stock
# ssh.service advertisement, so the board announces itself as `kickpi-k7.local` with an _ssh._tcp
# SRV record (Avahi publishes the system hostname automatically once the daemon runs).
PACKAGE_LIST_BOARD+=" avahi-daemon libnss-mdns"
# Chromium is NOT listed here on purpose.  The Armbian apt repo is disabled during the
# AGGREGATED_PACKAGES_IMAGE install (image-early), and in that window Ubuntu's
# `chromium-browser` (Provides: chromium, the snap transitional stub) is the only provider
# of the `chromium` name -- asking for it there silently installs the snap stub *plus snapd*.
# The native .deb is installed in post_armbian_repo_customize_image__kickpi_k7_chromium()
# below, which runs with the Armbian repo enabled (resolute-desktop component).
DDR_BLOB="rk35/rk3576_ddr_lp4_1560MHz_lp5_2736MHz_v1.08.bin"

function post_family_tweaks__kickpi-k7_naming_audios() {
	display_alert "$BOARD" "Renaming kickpi-k7 audios" "info"

	mkdir -p $SDCARD/etc/udev/rules.d/
	echo 'SUBSYSTEM=="sound", ENV{ID_PATH}=="platform-hdmi0-sound", ENV{SOUND_DESCRIPTION}="HDMI0 Audio"' > $SDCARD/etc/udev/rules.d/90-naming-audios.rules
	echo 'SUBSYSTEM=="sound", ENV{ID_PATH}=="platform-dp0-sound", ENV{SOUND_DESCRIPTION}="DP0 Audio"' >> $SDCARD/etc/udev/rules.d/90-naming-audios.rules
	echo 'SUBSYSTEM=="sound", ENV{ID_PATH}=="platform-es8388-sound", ENV{SOUND_DESCRIPTION}="ES8388 Audio"' >> $SDCARD/etc/udev/rules.d/90-naming-audios.rules

	return 0
}

# Emit the boot environment for a logo-only, silent boot on this board.
#
#  bootlogo=true   -> boot-rk3576.cmd adds `splash plymouth.ignore-serial-consoles`
#  console=serial  -> ... and does NOT add `console=tty1`, so no kernel/systemd text ever
#                     reaches the DSI panel or HDMI.  The serial console (ttyS0, 1500000) stays
#                     enabled and remains the debugging channel.
#  overlays=...    -> 5.0" MIPI-DSI panel F050008M01 / mlk05099v01 (720x1280 + FT5x06 touch).
#  extraargs       -> quiet loglevel=0 systemd.show_status=false rd.udev.log_level=3
#                     vt.global_cursor_default=0 (no plymouth.enable=0 any more!)
#                     video=DSI-1:panel_orientation=right_side_up (see below).
#
#  video=DSI-1:panel_orientation=right_side_up
#                  -> the upstream DRM way of mounting the 5" MIPI panel in landscape.
#                     drivers/gpu/drm/drm_modes.c (6.1.172) parses
#                     `panel_orientation=normal|upside_down|left_side_up|right_side_up`
#                     for the *named connector* and drm_connector_set_panel_orientation()
#                     attaches the standard "panel orientation" property to DSI-1 only, so
#                     plymouth, fbcon, SDDM and KWin all rotate the MIPI panel to landscape
#                     (and KWin rotates the MIPI touchscreen coordinates with it) while
#                     DP-1 / HDMI-A-1 stay untouched.  right_side_up = 90 deg clockwise;
#                     users whose panel is mounted the other way round change it to
#                     left_side_up here (or rotate the output in KDE Display Settings).
#
# To get the verbose serial log back, set `extraargs=` to
# "rd.udev.log_level=3 systemd.show_status=false loglevel=7" (or append `loglevel=7`).
function kickpi_k7_env_set() {
	local key="$1" value="$2" envf="$3" tmp
	tmp="$(mktemp)"
	grep -v "^${key}=" "${envf}" > "${tmp}" || true
	printf '%s=%s\n' "${key}" "${value}" >> "${tmp}"
	cat "${tmp}" > "${envf}"
	rm -f "${tmp}"
}

# Set KEY=VALUE inside [SECTION] of an INI/KConfig-style file, creating the file and/or the
# section when they do not exist yet and never leaving a duplicate key behind.  Used for
# /etc/plymouth/plymouthd.conf, /etc/xdg/kwinrc and /etc/sddm.conf.d/*, which may or may not
# already exist in the rootfs.
#
# Keys are compared literally (index()/substr(); no regex), so KConfig keys that contain
# characters which are special to sed/awk regexes - most notably "InputMethod[$e]" - work
# as-is.  A plain (non-[$e]) spelling of the same key in the same section is replaced, so a
# pre-existing "InputMethod=..." can never shadow "InputMethod[$e]=...".
function kickpi_ini_set_key() {
	local file="$1" section="$2" key="$3" value="$4" tmp
	mkdir -p "$(dirname "${file}")"
	touch "${file}"
	tmp="$(mktemp)"
	if KCFG_SECTION="${section}" KCFG_KEY="${key}" KCFG_VALUE="${value}" awk '
		function trim(s) { gsub(/^[ \t]+/, "", s); gsub(/[ \t]+$/, "", s); return s }
		BEGIN {
			section = ENVIRON["KCFG_SECTION"]
			key = ENVIRON["KCFG_KEY"]
			value = ENVIRON["KCFG_VALUE"]
			basekey = key
			sub(/\[.*\]$/, "", basekey)
			in_section = 0
			written = 0
			section_seen = 0
		}
		/^[ \t]*\[/ {
			if (in_section && !written) { print key "=" value; written = 1 }
			in_section = (trim($0) == "[" section "]")
			if (in_section) section_seen = 1
			print
			next
		}
		{
			if (in_section) {
				eq = index($0, "=")
				if (eq > 0) {
					lhs = trim(substr($0, 1, eq - 1))
					if (lhs == key || lhs == basekey) {
						if (!written) { print key "=" value; written = 1 }
						next
					}
				}
			}
			print
		}
		END {
			if (in_section && !written) { print key "=" value; written = 1 }
			if (!section_seen) {
				if (NR > 0) print ""
				print "[" section "]"
				print key "=" value
			}
		}
	' "${file}" > "${tmp}"; then
		cat "${tmp}" > "${file}"
		rm -f "${tmp}"
		# System-wide config files are 0644: the build container runs with a lax umask (002)
		# which would otherwise leave them group-writable.
		chmod 0644 "${file}"
		return 0
	fi
	rm -f "${tmp}"
	display_alert "${BOARD}" "could not set ${key} in ${file}" "wrn"
	return 1
}

function image_specific_armbian_env_ready__kickpi_k7_boot_logo() {
	local envf="${SDCARD}/boot/armbianEnv.txt"
	[[ -f "${envf}" ]] || return 0

	kickpi_k7_env_set verbosity 0 "${envf}"
	kickpi_k7_env_set console serial "${envf}"
	kickpi_k7_env_set bootlogo true "${envf}"
	kickpi_k7_env_set overlay_prefix rk3576 "${envf}"
	kickpi_k7_env_set overlays rk3576-kickpi-lcd-mipi-F050008M01 "${envf}"
	kickpi_k7_env_set extraargs \
		"quiet loglevel=0 systemd.show_status=false rd.udev.log_level=3 vt.global_cursor_default=0 video=DSI-1:panel_orientation=right_side_up" \
		"${envf}"

	display_alert "$BOARD" "armbianEnv.txt: logo boot, serial console, 5\" MIPI-DSI panel (90 deg), silent kernel" "info"
	cat "${envf}"

	return 0
}

function post_family_tweaks__kickpi_k7() {
	display_alert "$BOARD" "start kickpi config" "info"

	cp -frv $SRC/packages/bsp/kickpi/bin/* $SDCARD/usr/bin/

	cp -v $SRC/packages/bsp/kickpi/kickpi-hardware.service $SDCARD/etc/systemd/system/kickpi-hardware.service

	mkdir -p $SDCARD/lib/firmware/rtl_bt/
	cp -v $SRC/packages/bsp/kickpi/rtl_bt/* $SDCARD/lib/firmware/rtl_bt/

	mkdir -p $SDCARD/etc/init.d/
	cp -v $SRC/packages/bsp/kickpi/kickpi.sh $SDCARD/etc/init.d/kickpi.sh

	cp -frv $SRC/packages/bsp/kickpi/usr/* $SDCARD/usr/
	cp -frv $SRC/packages/bsp/kickpi/etc/* $SDCARD/etc/

	chroot_sdcard systemctl enable kickpi-hardware.service

	return 0
}

# mDNS (.local) plumbing: enable the daemon and advertise SSH.
#
# Two hooks are needed, because the Armbian framework itself touches both files afterwards:
#
#   post_family_tweaks__kickpi_k7_mdns()   runs right after AGGREGATED_PACKAGES_IMAGE (i.e. after
#       avahi-daemon/libnss-mdns are unpacked): enables avahi-daemon.service and installs the
#       upstream _ssh._tcp example.
#   post_customize_image__kickpi_k7_mdns() runs *after* install_distribution_agnostic(), which is
#       the step that rewrites /etc/nsswitch.conf to
#         hosts: files mymachines dns myhostname
#       (lib/functions/rootfs/distro-agnostic.sh) and thereby throws away the
#       `mdns4_minimal [NOTFOUND=return]` entry that libnss-mdns' own postinst (dh_installnss)
#       inserted before `dns`.  Without re-adding it, avahi-daemon would run but nothing would
#       ever *resolve* kickpi-k7.local, so the whole point of the package pair would be lost.
#       The same step also re-copies the avahi examples (ssh + sftp-ssh), so the advertisement is
#       re-asserted there as well.
#
# avahi-daemon publishes the system hostname (`kickpi-k7` -> kickpi-k7.local) as soon as the
# service runs, and the ssh.service example makes that host show up in `avahi-browse -a` /
# KDE / GNOME network browsers / macOS Finder as a reachable SSH server (_ssh._tcp, port 22).
#
# Handle both the plain and the .gz packaging of the example (Ubuntu ships it uncompressed, but a
# documentation-compression policy change must not silently drop the advertisement).
function kickpi_k7_avahi_ssh_advertisement() {
	local example="/usr/share/doc/avahi-daemon/examples/ssh.service"
	local target="${SDCARD}/etc/avahi/services/ssh.service"

	mkdir -p "${SDCARD}/etc/avahi/services"
	if [[ -f "${SDCARD}${example}" ]]; then
		install -m 0644 -o 0 -g 0 "${SDCARD}${example}" "${target}"
	elif [[ -f "${SDCARD}${example}.gz" ]]; then
		zcat "${SDCARD}${example}.gz" > "${target}"
		chmod 0644 "${target}"
	fi
	if [[ -f "${target}" ]]; then
		display_alert "$BOARD" "avahi: _ssh._tcp advertisement installed" "info"
	else
		display_alert "$BOARD" "avahi: ${example} missing - no SSH advertisement in the image" "wrn"
	fi

	return 0
}

# Make sure the `hosts:` line of nsswitch.conf resolves .local names through libnss-mdns while
# keeping whatever the framework put there (files mymachines dns myhostname):
#   hosts: files mymachines mdns4_minimal [NOTFOUND=return] dns myhostname
# [NOTFOUND=return] is what makes a failed mDNS lookup fall through to plain DNS only for
# names that are not .local (mdns4_minimal only claims names ending in .local / .localdomain),
# so this is exactly the ordering Debian's dh_installnss generates.  Idempotent: a second run
# (or a postinst that already patched the file) is left untouched.
function kickpi_k7_nsswitch_mdns() {
	local nsw="${SDCARD}/etc/nsswitch.conf"
	local tmp

	[[ -f "${nsw}" ]] || {
		display_alert "$BOARD" "avahi: /etc/nsswitch.conf missing - .local names will not resolve" "wrn"
		return 0
	}
	grep -qE '^hosts:.*mdns4_minimal' "${nsw}" && return 0

	tmp="$(mktemp)"
	awk '
		/^hosts:/ {
			if ($0 ~ /mdns4_minimal/) { print; next }
			n = split($0, f, /[ \t]+/)
			out = f[1]          # "hosts:"
			inserted = 0
			for (i = 2; i <= n; i++) {
				if (f[i] == "") continue
				if (!inserted && (f[i] == "dns" || f[i] == "resolve")) {
					out = out " mdns4_minimal [NOTFOUND=return]"
					inserted = 1
				}
				out = out " " f[i]
			}
			if (!inserted) out = out " mdns4_minimal [NOTFOUND=return]"
			print out
			next
		}
		{ print }
	' "${nsw}" > "${tmp}"
	cat "${tmp}" > "${nsw}"
	rm -f "${tmp}"
	chmod 0644 "${nsw}"

	display_alert "$BOARD" "avahi: nsswitch.conf hosts line now resolves .local via mdns4_minimal" "info"
	return 0
}

function post_family_tweaks__kickpi_k7_mdns() {
	display_alert "$BOARD" "avahi-daemon (mDNS .local) + SSH service advertisement" "info"

	# The .deb ships avahi-daemon.service already enabled; enable it explicitly so the
	# multi-user.target.wants symlink is guaranteed to exist in the image no matter what a
	# future package revision does in its postinst.
	chroot_sdcard systemctl enable avahi-daemon.service || true

	kickpi_k7_avahi_ssh_advertisement

	# Sanity: libnss-mdns' postinst is what patches nsswitch.conf, so warn (do not fail) when the
	# hosts line did not end up with mdns4_minimal - post_customize_image__* re-adds it anyway.
	if ! grep -qE '^hosts:.*mdns4_minimal' "${SDCARD}/etc/nsswitch.conf"; then
		display_alert "$BOARD" "avahi: nsswitch.conf has no mdns4_minimal yet (re-added after install_distribution_agnostic)" "info"
	fi

	return 0
}

# Runs after install_distribution_agnostic(): re-add the mdns4_minimal nsswitch entry that the
# framework's own nsswitch.conf rewrite dropped, and re-assert the SSH advertisement.
function post_customize_image__kickpi_k7_mdns() {
	display_alert "$BOARD" "mDNS: restoring mdns4_minimal in nsswitch.conf" "info"

	kickpi_k7_nsswitch_mdns
	kickpi_k7_avahi_ssh_advertisement

	return 0
}

# RK3576 GPU (Panfrost/Mesa) plumbing + Chromium system flags.
# Runs after AGGREGATED_PACKAGES_IMAGE (the board package list) and therefore after the
# KDE desktop / SDDM are installed in the image rootfs.  The chromium .deb itself and the
# default-browser configuration are done in post_armbian_repo_customize_image__* below,
# which is the first point where apt.armbian.com is enabled.
function post_family_tweaks__kickpi_k7_gpu_chromium() {
	display_alert "$BOARD" "RK3576 GPU (Panfrost/Mesa) + Chromium setup" "info"

	# --- udev: render node / DMA-heap access for the session user (same as reComputer rk35xx) ---
	mkdir -p "${SDCARD}/etc/udev/rules.d"
	cat > "${SDCARD}/etc/udev/rules.d/99-rk3576-gpu.rules" <<-'EOF'
		SUBSYSTEM=="dma_heap", GROUP="render", MODE="0660", TAG+="uaccess"
		SUBSYSTEM=="drm", KERNEL=="renderD*", TAG+="uaccess"
	EOF

	# Panfrost is also autoloaded by udev (of: modalias of gpu@27800000); load it explicitly
	# so the render node exists deterministically on boot.
	mkdir -p "${SDCARD}/etc/modules-load.d"
	echo "panfrost" > "${SDCARD}/etc/modules-load.d/rk3576-gpu.conf"

	# SDDM is deliberately NOT enabled anywhere at build time: stock armbian-firstlogin enables and
	# starts it once the first-boot questionnaire created the account.  Pre-enabling sddm (as the
	# old c99d666 build did) would bypass armbian-firstlogin entirely.  The group membership is
	# what SDDM needs for GPU/Wayland access, so it belongs here.
	chroot_sdcard usermod -aG render,video sddm || true

	# --- Never suspend/hibernate: RK3576 has no usable S3/S0ix here, and a stray suspend
	# (KDE idle timer, `systemctl suspend`, ACPI/lid event) leaves the board dead until a
	# power cycle.
	mkdir -p "${SDCARD}/etc/systemd/sleep.conf.d"
	cat > "${SDCARD}/etc/systemd/sleep.conf.d/nosuspend.conf" <<-'EOF'
		[Sleep]
		AllowSuspend=no
		AllowHibernation=no
		AllowSuspendThenHibernate=no
		AllowHybridSleep=no
	EOF

	# --- plymouth-quit-wait blocks multi-user.target until plymouthd quits; on RK3576 a
	# plymouthd that never came up on the DRM device keeps it waiting forever.  Bound it.
	mkdir -p "${SDCARD}/etc/systemd/system/plymouth-quit-wait.service.d"
	cat > "${SDCARD}/etc/systemd/system/plymouth-quit-wait.service.d/timeout.conf" <<-'EOF'
		[Service]
		TimeoutSec=2
	EOF

	# --- Chromium: native .deb system flags (read by /usr/bin/chromium before /usr/lib/chromium/chromium) ---
	mkdir -p "${SDCARD}/etc/chromium.d"
	cat > "${SDCARD}/etc/chromium.d/rk3576-gpu" <<-'EOF'
		# KICKPI K7 / RK3576 (Mali-G52 + Panfrost/Mesa): Wayland + hardware acceleration.
		# Sourced by the native chromium .deb launcher (/usr/bin/chromium).
		export CHROMIUM_FLAGS="$CHROMIUM_FLAGS --ozone-platform-hint=auto"
		export CHROMIUM_FLAGS="$CHROMIUM_FLAGS --ignore-gpu-blocklist"
		export CHROMIUM_FLAGS="$CHROMIUM_FLAGS --enable-gpu-rasterization"
		export CHROMIUM_FLAGS="$CHROMIUM_FLAGS --enable-zero-copy"
	EOF

	return 0
}

# ===================================================================================================
# Shared boot splash: Armbian plymouth theme + early panel/GPU modules in the initramfs
# ---------------------------------------------------------------------------------------------------
#  * select the Armbian plymouth theme (update-alternatives is what the initramfs plymouth hook
#    reads; Ubuntu ships no plymouth-set-default-theme) and pin Theme= in plymouthd.conf;
#  * force-load panel-simple + pwm_bl + panfrost from /etc/initramfs-tools/modules so the DSI panel
#    and the DRM device exist before /scripts/init-premount/plymouth starts plymouthd.
# The actual update-initramfs run happens later (create_image -> update_initramfs), which hashes
# /etc/initramfs-tools, so this list always ends up in the shipped uInitrd.
function post_family_tweaks__kickpi_k7_boot_splash() {
	display_alert "$BOARD" "plymouth (armbian theme) + early panel/GPU modules" "info"

	# Ubuntu's plymouth package ships no plymouth-set-default-theme; the armbian-plymouth-theme
	# postinst registers the theme through update-alternatives, which is what the initramfs
	# plymouth hook reads.  Handle both worlds.
	if [[ -x "${SDCARD}/usr/sbin/plymouth-set-default-theme" ]]; then
		chroot_sdcard plymouth-set-default-theme armbian || display_alert "$BOARD" "plymouth-set-default-theme failed" "wrn"
	else
		chroot_sdcard update-alternatives --set default.plymouth \
			/usr/share/plymouth/themes/armbian/armbian.plymouth ||
			display_alert "$BOARD" "could not select the Armbian plymouth theme" "wrn"
	fi
	# Make the choice explicit for plymouthd as well (it prefers Theme= over the alternative),
	# so the initramfs plymouth hook always copies the Armbian theme.
	#
	# DeviceScale=1 is the fix for the blurry boot logo on the 5" MIPI panel: the panel DT
	# node declares width-mm = <68>; height-mm = <121>; -> 720/68in ~= 270 DPI, and
	# plymouth's ply_get_device_scale() (src/libply-splash-core/ply-pixel-buffer.c /
	# ply-renderer.c) auto-selects DeviceScale=2 for anything above 192 DPI.  That
	# pixel-doubles the theme bitmaps (armbian-logo.png is 329x329, watermark.png 333x50)
	# and the result is visibly blurry on the 720x1280 panel.  Forcing DeviceScale=1 makes
	# plymouth draw them 1:1 instead of upscaling a 2x buffer.
	#
	# ShowDelay=0 removes plymouth's default delay before the splash is shown.
	#
	# NOTE: update-initramfs must pick this up - see the /etc/plymouth entry added to
	# initrd_files_to_hash in lib/functions/image/initrd.sh, otherwise the framework would
	# reuse a cached initrd with the stock plymouthd.conf.
	local plyconf="${SDCARD}/etc/plymouth/plymouthd.conf"
	kickpi_ini_set_key "${plyconf}" Daemon Theme armbian
	kickpi_ini_set_key "${plyconf}" Daemon ShowDelay 0
	kickpi_ini_set_key "${plyconf}" Daemon DeviceScale 1
	display_alert "$BOARD" "plymouthd.conf: Theme=armbian ShowDelay=0 DeviceScale=1" "info"
	cat "${plyconf}"

	# --- load panel/backlight/GPU drivers before init-premount starts plymouthd ------------
	# /etc/initramfs-tools/modules is read by load_modules() in the initramfs /init *after*
	# init-top (udev) and *before* init-premount (plymouth), which is exactly the window we need.
	local modulesf="${SDCARD}/etc/initramfs-tools/modules"
	mkdir -p "$(dirname "${modulesf}")"
	touch "${modulesf}"
	if ! grep -q 'KICKPI K7' "${modulesf}"; then
		cat >> "${modulesf}" <<-'EOF'
			# KICKPI K7 (RK3576): bring up the MIPI-DSI panel + its backlight and the Panfrost
			# DRM device before /scripts/init-premount/plymouth starts plymouthd, so that the
			# splash renders on the panel instead of stalling on a DRM device without output.
			panel-simple
			pwm_bl
			panfrost
		EOF
	fi

	display_alert "$BOARD" "initramfs-tools/modules: panel-simple, pwm_bl, panfrost" "info"

	return 0
}

# ===================================================================================================
# Automatic MIPI-DSI presence detection + DP/USB touchscreen support
# ---------------------------------------------------------------------------------------------------
# rk3576-kickpi-lcd-mipi-F050008M01.dtbo uses simple-panel-dsi, a panel driver without any
# hotplug/detect support, so DRM always reports DSI-1 (720x1280) as connected even with no MIPI
# panel attached.  On a DP touchscreen monitor that makes KWin pop up the "new display" chooser,
# lay the UI out for the phantom 720x1280 output and map the DP touchscreen to the wrong output.
# /usr/local/sbin/kickpi-display-detect (oneshot, before display-manager/sddm/getty@tty1) forces
# the DSI connector to `off` via the standard DRM sysfs attribute when (and only when) no KickPi
# MIPI panel touch controller responded *and* an external DP/HDMI display is connected.
function post_family_tweaks__kickpi_k7_display_detect() {
	display_alert "$BOARD" "MIPI-DSI auto-detection + hid_multitouch (DP touchscreen)" "info"

	local bsp="${SRC}/packages/bsp/kickpi"

	# --- the detector + its oneshot unit ---------------------------------------------------
	install -D -m 0755 -o 0 -g 0 "${bsp}/kickpi-display-detect" "${SDCARD}/usr/local/sbin/kickpi-display-detect"
	install -D -m 0644 -o 0 -g 0 "${bsp}/kickpi-display-detect.service" \
		"${SDCARD}/etc/systemd/system/kickpi-display-detect.service"

	# Pulled in by multi-user.target *and* graphical.target, and enabled explicitly so that both
	# wants/ symlinks exist no matter which target the image boots by default.
	chroot_sdcard systemctl enable kickpi-display-detect.service ||
		display_alert "$BOARD" "could not enable kickpi-display-detect.service" "wrn"
	mkdir -p "${SDCARD}/etc/systemd/system/multi-user.target.wants" \
		"${SDCARD}/etc/systemd/system/graphical.target.wants"
	for tgt in multi-user.target graphical.target; do
		ln -sf /etc/systemd/system/kickpi-display-detect.service \
			"${SDCARD}/etc/systemd/system/${tgt}.wants/kickpi-display-detect.service"
	done

	# --- input drivers: USB (DP) multitouch panels need hid_multitouch ---------------------
	# hid-multitouch.ko is shipped by linux-image-vendor-rk35xx (CONFIG_HID_MULTITOUCH=m).  The
	# MIPI panel's own FocalTech controller is instantiated by the DT overlay, so its driver is
	# autoloaded from the modalias and needs no entry here.
	mkdir -p "${SDCARD}/etc/modules-load.d"
	cat > "${SDCARD}/etc/modules-load.d/kickpi-input.conf" <<-'EOF'
		# KICKPI K7 (RK3576): USB HID multitouch (DP/HDMI touchscreen monitors).
		hid_multitouch
	EOF

	return 0
}

# ===================================================================================================
# Default MIPI-DSI scale (125%) for KDE Plasma
# ---------------------------------------------------------------------------------------------------
# The 5" panel is 720x1280 and reads uncomfortably small at 100%.  Orientation is handled
# by the kernel (video=DSI-1:panel_orientation=right_side_up in `extraargs` above); the
# scale is a userspace/KDE setting, so it is applied by a one-shot XDG autostart helper:
#
#   /usr/local/bin/kickpi-mipi-default-scale        (0755)
#   /etc/xdg/autostart/kickpi-mipi-default-scale.desktop   (OnlyShowIn=KDE, phase 2)
#
# The helper runs kscreen-doctor output.DSI-1.scale.1.25 exactly once per user (stamp file
# ${XDG_CONFIG_HOME:-$HOME/.config}/kickpi-mipi-scale-applied) and only when DSI-1 is
# actually enabled, so DP-1/HDMI-A-1 are never touched, a scale the user chooses later is
# never overwritten, and installing the panel later still gets the 125% default once.
function post_family_tweaks__kickpi_k7_mipi_scale() {
	display_alert "$BOARD" "default MIPI-DSI scale 125% (kscreen autostart helper)" "info"

	local bsp="${SRC}/packages/bsp/kickpi"

	install -D -m 0755 -o 0 -g 0 "${bsp}/kickpi-mipi-default-scale" \
		"${SDCARD}/usr/local/bin/kickpi-mipi-default-scale"
	install -D -m 0644 -o 0 -g 0 "${bsp}/kickpi-mipi-default-scale.desktop" \
		"${SDCARD}/etc/xdg/autostart/kickpi-mipi-default-scale.desktop"

	# Sanity: the tool the helper drives must be present (it comes with the KDE desktop).
	if ! chroot_sdcard test -x /usr/bin/kscreen-doctor; then
		display_alert "$BOARD" "/usr/bin/kscreen-doctor missing - 125% MIPI default cannot be applied" "wrn"
	fi

	return 0
}

# ===================================================================================================
# Virtual keyboard for touchscreens: KDE Plasma 6.6 Wayland (KWin) + SDDM
# ---------------------------------------------------------------------------------------------------
# The 5" MIPI panel and the DP/USB touchscreen monitors have no physical keyboard, so a touch
# on a text field must bring up an on-screen keyboard:
#
#   /etc/xdg/kwinrc [Wayland]                      -> KWin (Plasma 6 Wayland session)
#     InputMethod[$e]=/usr/share/applications/org.kde.plasma.keyboard.desktop
#     VirtualKeyboardEnabled=true
#
# KWin 6.6 (libkwin.so.6, src/inputmethod.cpp) reads
#   m_enabled = kwinApp()->config()->group("Wayland").readEntry("VirtualKeyboardEnabled", true)
# and launches the .desktop file named in [Wayland] InputMethod as the input method.  With that
# in place KWin shows the keyboard automatically when a *touch* input focuses a text field
# (MIPI panel or DP touchscreen alike) and keeps it hidden for mouse/keyboard users; set
# KWIN_IM_SHOW_ALWAYS=1 in the session environment to force it always on.  The file is
# system-wide (/etc/xdg), so it applies to every user and every new session, and a fresh
# user's kwinrc does not have to be edited.
#
#   /etc/sddm.conf.d/10-kickpi-virtualkeyboard.conf  -> SDDM login screen
#     [General]
#     InputMethod=qtvirtualkeyboard
#
# SDDM 0.21 is a Qt 6 build and loads the Qt 6 virtual keyboard platform input context for the
# greeter when InputMethod=qtvirtualkeyboard is set (that is why qt6-virtualkeyboard-plugin and
# qml6-module-qtquick-virtualkeyboard are in PACKAGE_LIST_BOARD).  This drop-in only ever sets
# that one key: [Autologin] / [Theme] / [Users] stay owned by sddm itself,
# /etc/sddm.conf.d/armbian.conf (written by armbian-firstlogin) and autologin.conf (written by
# armbian-firstrun), so the first-boot questionnaire keeps working unchanged.
#
# Note: plasma-keyboard only runs in the Wayland session (it speaks input-method-v1), which is
# the default Plasma 6 session in this image (`/usr/share/wayland-sessions/plasma.desktop`).
function post_family_tweaks__kickpi_k7_virtual_keyboard() {
	display_alert "$BOARD" "touchscreen virtual keyboard: KWin Wayland + SDDM (plasma-keyboard)" "info"

	local vk_desktop="/usr/share/applications/org.kde.plasma.keyboard.desktop"
	local kwinrc="${SDCARD}/etc/xdg/kwinrc"
	local sddmconf="${SDCARD}/etc/sddm.conf.d/10-kickpi-virtualkeyboard.conf"

	# The .desktop name is shipped by plasma-keyboard; if the package layout ever changes the
	# kwinrc entry below would point at a file that does not exist and KWin would silently
	# start without an input method - so fail loudly (as a warning) instead.
	if [[ ! -f "${SDCARD}${vk_desktop}" ]]; then
		display_alert "$BOARD" "${vk_desktop} missing - KWin virtual keyboard would not start" "wrn"
	fi

	# --- KWin / Plasma 6 Wayland: system-wide default, merged into /etc/xdg/kwinrc ----------
	kickpi_ini_set_key "${kwinrc}" Wayland 'InputMethod[$e]' "${vk_desktop}"
	kickpi_ini_set_key "${kwinrc}" Wayland VirtualKeyboardEnabled true
	display_alert "$BOARD" "kwinrc [Wayland] InputMethod[$e]=${vk_desktop} VirtualKeyboardEnabled=true" "info"
	cat "${kwinrc}"

	# --- SDDM login screen: Qt 6 virtual keyboard for the greeter -------------------------
	kickpi_ini_set_key "${sddmconf}" General InputMethod qtvirtualkeyboard
	display_alert "$BOARD" "sddm.conf.d/10-kickpi-virtualkeyboard.conf [General] InputMethod=qtvirtualkeyboard" "info"
	cat "${sddmconf}"

	return 0
}

# Native Chromium .deb + default-browser configuration.
# Runs *after* "image-late" re-enabled apt.armbian.com, which is the only repo that carries
# the real chromium package (resolute-desktop component, XTradeDeb build).  Before that
# point `apt-get install chromium` is answered by Ubuntu's chromium-browser snap stub.
function post_armbian_repo_customize_image__kickpi_k7_chromium() {
	display_alert "$BOARD" "Installing native Chromium (.deb) and setting it as default browser" "info"

	# Defensive: make sure the snap transitional stub can never shadow the real .deb.
	if chroot_sdcard dpkg-query -W -f='${db:Status-Status}' chromium-browser 2>/dev/null | grep -q installed; then
		display_alert "$BOARD" "purging snap chromium-browser stub + snapd" "wrn"
		chroot_sdcard_apt_get purge chromium-browser snapd || display_alert "$BOARD" "could not purge the snap stub, continuing" "wrn"
	fi

	chroot_sdcard_apt_get_install chromium

	# The .deb postinst registers x-www-browser / gnome-www-browser alternatives; select them.
	chroot_sdcard update-alternatives --set x-www-browser /usr/bin/chromium || true
	chroot_sdcard update-alternatives --set gnome-www-browser /usr/bin/chromium || true

	# Use the .desktop file name the package actually ships (chromium.desktop).
	local browser_desktop=""
	for candidate in chromium.desktop chromium-browser.desktop; do
		if [[ -f "${SDCARD}/usr/share/applications/${candidate}" ]]; then
			browser_desktop="${candidate}"
			break
		fi
	done
	if [[ -z "${browser_desktop}" ]]; then
		display_alert "$BOARD" "chromium .desktop file not found, not setting default browser" "wrn"
		return 0
	fi
	display_alert "$BOARD" "default browser: ${browser_desktop}" "info"

	mkdir -p "${SDCARD}/etc/xdg"
	cat > "${SDCARD}/etc/xdg/mimeapps.list" <<-EOF
		[Default Applications]
		x-scheme-handler/http=${browser_desktop}
		x-scheme-handler/https=${browser_desktop}
		text/html=${browser_desktop}
		application/xhtml+xml=${browser_desktop}
	EOF

	# KDE (Plasma 6) reads its default browser from kdeglobals; the file does not exist in
	# the stock image, but merge instead of clobbering in case a package starts shipping it.
	local kde_globals="${SDCARD}/etc/xdg/kdeglobals"
	if [[ ! -f "${kde_globals}" ]]; then
		printf '[General]\nBrowserApplication=%s\n' "${browser_desktop}" > "${kde_globals}"
	elif grep -q '^BrowserApplication=' "${kde_globals}"; then
		sed -i "s|^BrowserApplication=.*|BrowserApplication=${browser_desktop}|" "${kde_globals}"
	elif grep -q '^\[General\]' "${kde_globals}"; then
		sed -i "/^\\[General\\]/a BrowserApplication=${browser_desktop}" "${kde_globals}"
	else
		printf '\n[General]\nBrowserApplication=%s\n' "${browser_desktop}" >> "${kde_globals}"
	fi

	return 0
}