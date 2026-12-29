#!/bin/bash
# Build luci-app-iplimit .apk using OpenWrt 25.12.0 x86_64 SDK
set -euo pipefail

SDK_VER="25.12.0"
SDK_NAME="openwrt-sdk-${SDK_VER}-x86-64_gcc-14.3.0_musl.Linux-x86_64"
SDK_URL="https://downloads.openwrt.org/releases/${SDK_VER}/targets/x86/64/${SDK_NAME}.tar.zst"
WORK_DIR="$(pwd)"
PKG_SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "[1/4] Downloading OpenWrt ${SDK_VER} x86_64 SDK (skip if already extracted)..."
if [ ! -d "${WORK_DIR}/${SDK_NAME}" ]; then
	if [ ! -f "${WORK_DIR}/${SDK_NAME}.tar.zst" ]; then
		wget -O "${WORK_DIR}/${SDK_NAME}.tar.zst" "${SDK_URL}"
	fi
	tar --zstd -xf "${WORK_DIR}/${SDK_NAME}.tar.zst" -C "${WORK_DIR}"
fi

cd "${WORK_DIR}/${SDK_NAME}"

echo "[2/4] Copying package source into package/luci-app-iplimit..."
rm -rf package/luci-app-iplimit
mkdir -p package/luci-app-iplimit
cp -r "${PKG_SRC_DIR}/Makefile" "${PKG_SRC_DIR}/root" "${PKG_SRC_DIR}/htdocs" package/luci-app-iplimit/

echo "[3/4] Running defconfig and compiling APK..."
make defconfig
make package/luci-app-iplimit/compile V=s

echo "[4/4] Done! Built .apk package(s):"
find bin/packages -name "luci-app-iplimit*.apk" -print
