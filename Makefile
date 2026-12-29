# OpenWrt 25.12 APK package Makefile for luci-app-iplimit
# Pure shell + nftables + LuCI JS UI (no kmod dependency, compatible with x86_64 & x86)

include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-iplimit
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT

PKG_MAINTAINER:=Custom OpenWrt Developer

include $(INCLUDE_DIR)/package.mk

define Package/luci-app-iplimit
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=LAN IP Bandwidth Limiter (nftables)
  DEPENDS:=+luci-base +nftables +firewall4
  PKGARCH:=all
endef

define Package/luci-app-iplimit/description
  Lightweight LAN IP upload/download bandwidth limiter for OpenWrt 25.12
  using native nftables (fw4) with a LuCI JavaScript interface.
endef

define Package/luci-app-iplimit/conffiles
/etc/config/iplimit
endef

define Build/Compile
endef

define Package/luci-app-iplimit/install
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) ./root/etc/config/iplimit $(1)/etc/config/iplimit

	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./root/etc/init.d/iplimit $(1)/etc/init.d/iplimit

	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_BIN) ./root/etc/uci-defaults/40_luci-app-iplimit $(1)/etc/uci-defaults/40_luci-app-iplimit

	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) ./root/usr/bin/iplimit-ctl $(1)/usr/bin/iplimit-ctl

	$(INSTALL_DIR) $(1)/usr/share/luci/menu.d
	$(INSTALL_DATA) ./root/usr/share/luci/menu.d/luci-app-iplimit.json $(1)/usr/share/luci/menu.d/luci-app-iplimit.json

	$(INSTALL_DIR) $(1)/usr/share/rpcd/acl.d
	$(INSTALL_DATA) ./root/usr/share/rpcd/acl.d/luci-app-iplimit.json $(1)/usr/share/rpcd/acl.d/luci-app-iplimit.json

	$(INSTALL_DIR) $(1)/www/luci-static/resources/view
	$(INSTALL_DATA) ./htdocs/luci-static/resources/view/iplimit.js $(1)/www/luci-static/resources/view/iplimit.js
endef

define Package/luci-app-iplimit/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
rm -rf /tmp/luci-indexcache /tmp/luci-modulecache/
/etc/init.d/rpcd restart >/dev/null 2>&1 || true
/etc/init.d/iplimit enable >/dev/null 2>&1 || true
/etc/init.d/iplimit restart >/dev/null 2>&1 || true
exit 0
endef

define Package/luci-app-iplimit/prerm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
/etc/init.d/iplimit stop >/dev/null 2>&1 || true
/etc/init.d/iplimit disable >/dev/null 2>&1 || true
exit 0
endef

$(eval $(call BuildPackage,luci-app-iplimit))
