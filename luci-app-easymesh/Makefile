# SPDX-License-Identifier: GPL-2.0-only
include $(TOPDIR)/rules.mk

LUCI_TITLE:=LuCI support for EasyMesh
LUCI_DEPENDS:=+luci-base +rpcd-mod-ucode +easymesh
LUCI_PKGARCH:=all

PKG_NAME:=luci-app-easymesh
PKG_VERSION:=3.0.0
PKG_RELEASE:=12
PKG_LICENSE:=GPL-2.0-only

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
