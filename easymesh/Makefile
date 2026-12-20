# SPDX-License-Identifier: GPL-2.0-only
include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/kernel.mk

PKG_NAME:=easymesh
PKG_VERSION:=3.0.0
PKG_RELEASE:=19
PKG_FILE_DEPENDS:=$(CURDIR)/src $(CURDIR)/files
PKG_LICENSE:=GPL-2.0-only

include $(INCLUDE_DIR)/package.mk

define Package/easymesh
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Wireless
  TITLE:=EasyMesh Controller Daemon (multi-OEM, rtw89/MTK/ATH)
  DEPENDS:=+wifi-scripts +iwinfo +libubox +libubus +libblobmsg-json \
           +ucode +ucode-mod-fs +ucode-mod-ubus +ucode-mod-uci +ucode-mod-uloop
endef

define Package/easymesh/conffiles
/etc/config/easymesh
endef

TARGET_CPPFLAGS += -I$(PKG_BUILD_DIR)/include
TARGET_CFLAGS += -std=gnu11 -Wall -Wextra -Werror -Os -ffunction-sections -fdata-sections
TARGET_LDFLAGS += -Wl,--gc-sections

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)/include/linux
	$(CP) ./src/* $(PKG_BUILD_DIR)/
	if [ -f "$(LINUX_DIR)/include/uapi/linux/zte_npu_ctl.h" ]; then \
		$(CP) "$(LINUX_DIR)/include/uapi/linux/zte_npu_ctl.h" \
			$(PKG_BUILD_DIR)/include/linux/zte_npu_ctl.h; \
	fi
endef

define Build/Compile
	$(TARGET_CC) $(TARGET_CPPFLAGS) $(TARGET_CFLAGS) \
		$(PKG_BUILD_DIR)/easymesh_crypto.c \
		$(PKG_BUILD_DIR)/easymesh_1905.c \
		$(PKG_BUILD_DIR)/easymesh_lldp.c \
		$(PKG_BUILD_DIR)/easymesh_transport.c \
		$(TARGET_LDFLAGS) -lubox -lubus -lblobmsg_json \
		-o $(PKG_BUILD_DIR)/easymesh-transport
	$(TARGET_CC) $(TARGET_CPPFLAGS) $(TARGET_CFLAGS) -Wall -Wextra \
		$(PKG_BUILD_DIR)/easymesh_upgrade.c \
		$(TARGET_LDFLAGS) \
		-o $(PKG_BUILD_DIR)/easymesh-upgrade
endef

define Package/easymesh/install
	$(INSTALL_DIR) $(1)/usr/sbin $(1)/usr/libexec/easymesh \
		$(1)/usr/share/easymesh/backends $(1)/usr/share/easymesh/protocols \
		$(1)/etc/config $(1)/etc/init.d $(1)/etc/uci-defaults \
		$(1)/etc/hotplug.d/button $(1)/etc/rc.wps
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/easymesh-transport $(1)/usr/libexec/easymesh/easymesh-transport
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/easymesh-upgrade $(1)/usr/libexec/easymesh/easymesh-upgrade
	$(INSTALL_BIN) ./files/easymesh.uc $(1)/usr/sbin/easymesh
	$(INSTALL_BIN) ./files/easymesh-survey.uc $(1)/usr/libexec/easymesh/easymesh-survey.uc
	$(INSTALL_DATA) ./files/backends/mt76.uc $(1)/usr/share/easymesh/backends/mt76.uc
	$(INSTALL_DATA) ./files/backends/ath11k.uc $(1)/usr/share/easymesh/backends/ath11k.uc
	$(INSTALL_DATA) ./files/backends/rtw89.uc $(1)/usr/share/easymesh/backends/rtw89.uc
	$(INSTALL_DATA) ./files/backends/ath12k.uc $(1)/usr/share/easymesh/backends/ath12k.uc
	$(INSTALL_DATA) ./files/backends/mtwifi.uc $(1)/usr/share/easymesh/backends/mtwifi.uc
	$(INSTALL_DATA) ./files/backends/mac80211-generic.uc $(1)/usr/share/easymesh/backends/mac80211-generic.uc
	$(INSTALL_DATA) ./files/backends/fttr-omci.uc $(1)/usr/share/easymesh/backends/fttr-omci.uc
	$(INSTALL_DATA) ./files/protocols/registry.uc $(1)/usr/share/easymesh/protocols/registry.uc
	$(INSTALL_DATA) ./files/protocols/l2_generic.uc $(1)/usr/share/easymesh/protocols/l2_generic.uc
	$(INSTALL_CONF) ./files/easymesh.config $(1)/etc/config/easymesh
	chmod 0600 $(1)/etc/config/easymesh
	$(INSTALL_BIN) ./files/easymesh.init $(1)/etc/init.d/easymesh
	$(INSTALL_BIN) ./files/99-easymesh-sync $(1)/etc/uci-defaults/99-easymesh-sync
	$(INSTALL_DATA) ./files/wps.button $(1)/etc/hotplug.d/button/10-easymesh-wps
	$(INSTALL_BIN) ./files/10-easymesh.wps $(1)/etc/rc.wps/10-easymesh
endef

$(eval $(call BuildPackage,easymesh))
