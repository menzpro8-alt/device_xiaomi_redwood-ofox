#!/usr/bin/env bash
#
# Copyright (C) 2023-2026 The OrangeFox Recovery Project
# SPDX-License-Identifier: Apache-2.0
#

FDEVICE="redwood"

# Kernel version selector: 6.18 (default) or 5.4
export REDWOOD_KERNEL_VERSION="${REDWOOD_KERNEL_VERSION:-6.18}"

_redwood_clone_deps() {
	local script_dir rom_root kernel_dir
	script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
	rom_root="$(cd -- "$script_dir/../../.." && pwd -P)"

	if [ "$REDWOOD_KERNEL_VERSION" = "6.18" ]; then
		kernel_dir="$rom_root/device/xiaomi/redwood-kernel-6.18"
		if [ ! -d "$kernel_dir" ]; then
			echo "[redwood] Cloning device/xiaomi/redwood-kernel-6.18 (main)..."
			mkdir -p "$(dirname "$kernel_dir")"
			git clone --depth=1 -b main \
				"https://github.com/menzpro8-alt/device_xiaomi_redwood-kernel-6.18.git" \
				"$kernel_dir" || \
				echo "[redwood] WARNING: Failed to clone device/xiaomi/redwood-kernel-6.18"
		fi
	fi

	local bootctrl_dir="$rom_root/hardware/qcom-caf/bootctrl"
	if [ ! -d "$bootctrl_dir" ]; then
		echo "[redwood] Cloning hardware/qcom-caf/bootctrl (lineage-23.0-caf)..."
		mkdir -p "$(dirname "$bootctrl_dir")"
		git clone --depth=1 -b lineage-23.0-caf \
			"https://github.com/LineageOS/android_hardware_qcom_bootctrl.git" \
			"$bootctrl_dir" || \
			echo "[redwood] WARNING: Failed to clone hardware/qcom-caf/bootctrl"
	fi
}

fox_get_target_device() {
	local chkdev
	chkdev=$(echo "$BASH_SOURCE" | grep -w "$FDEVICE")
	if [ -n "$chkdev" ]; then
		FOX_BUILD_DEVICE="$FDEVICE"
	else
		chkdev=$(set | grep BASH_ARGV | grep -w "$FDEVICE")
		[ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
	fi
}

if [ -z "$1" ] && [ -z "$FOX_BUILD_DEVICE" ]; then
	fox_get_target_device
fi

_redwood_clone_deps
unset -f _redwood_clone_deps

if [ "$1" = "$FDEVICE" ] || [ "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then
	export TARGET_ARCH=arm64
	export TW_DEFAULT_LANGUAGE="en"
	export LC_ALL="C"
	export ALLOW_MISSING_DEPENDENCIES=true

	# Variant tag & maintainer
	export OF_MAINTAINER="Hamid"
	export FOX_VARIANT="K${REDWOOD_KERNEL_VERSION}"

	# Virtual A/B & Dynamic Partitions (Android 14-17)
	export FOX_AB_DEVICE=1
	export FOX_VIRTUAL_AB_DEVICE=1
	export OF_DYNAMIC_FULL_SIZE=9122611200
	export OF_ENABLE_LPTOOLS=1

	# Magiskboot & AVB
	export OF_USE_MAGISKBOOT=1
	export OF_USE_MAGISKBOOT_FOR_ALL_PATCHES=1
	export OF_DONT_PATCH_ENCRYPTED_DEVICE=1
	export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
	export OF_NO_MIUI_PATCH_WARNING=1
	export OF_SUPPORT_VBMETA_AVB2_PATCHING=1
	export OF_TWRP_COMPATIBILITY_MODE=1

	# Screen & Notch (1080x2400)
	export OF_SCREEN_H=2400
	export OF_STATUS_H=89
	export OF_STATUS_INDENT_LEFT=48
	export OF_STATUS_INDENT_RIGHT=48
	export OF_CLOCK_POS=1
	export OF_HIDE_NOTCH=1
	export OF_ALLOW_DISABLE_NAVBAR=0
	export OF_USE_GREEN_LED=0
	export FOX_NO_BLANK_DT2W=1

	# Binaries & Tools
	export FOX_USE_BASH_SHELL=1
	export FOX_ASH_IS_BASH=1
	export FOX_USE_TAR_BINARY=1
	export FOX_USE_SED_BINARY=1
	export FOX_USE_XZ_UTILS=1
	export FOX_USE_ZSTD_BINARY=1
	export FOX_USE_LZ4_BINARY=1
	export FOX_DELETE_AROMAFM=1

	# Quick Backup
	export OF_QUICK_BACKUP_LIST="/boot;/data;"
fi
