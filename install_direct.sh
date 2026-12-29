#!/bin/sh
# Optional direct installer for testing on OpenWrt 25.12 (x86/x86_64) without building .apk
set -e

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Installing luci-app-iplimit files directly to / ..."
if [ ! -f /etc/config/iplimit ]; then
	cp "${SRC_DIR}/root/etc/config/iplimit" /etc/config/iplimit
fi
install -m 0755 "${SRC_DIR}/root/etc/init.d/iplimit" /etc/init.d/iplimit
install -m 0755 "${SRC_DIR}/root/usr/bin/iplimit-ctl" /usr/bin/iplimit-ctl
install -m 0644 "${SRC_DIR}/root/usr/share/luci/menu.d/luci-app-iplimit.json" /usr/share/luci/menu.d/luci-app-iplimit.json
install -m 0644 "${SRC_DIR}/root/usr/share/rpcd/acl.d/luci-app-iplimit.json" /usr/share/rpcd/acl.d/luci-app-iplimit.json
install -m 0644 "${SRC_DIR}/htdocs/luci-static/resources/view/iplimit.js" /www/luci-static/resources/view/iplimit.js

sh "${SRC_DIR}/root/etc/uci-defaults/40_luci-app-iplimit" || true
rm -rf /tmp/luci-indexcache /tmp/luci-modulecache/
/etc/init.d/rpcd restart || true
/etc/init.d/iplimit enable || true
/etc/init.d/iplimit restart || true

echo "Installed! Refresh LuCI and open: Network -> IP Limit"
