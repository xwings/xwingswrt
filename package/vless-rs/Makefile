# vless-rs, a small VLESS client for when xray-core is more than needed.

include $(TOPDIR)/rules.mk

PKG_NAME:=vless-rs
# The tag of a release, or latest: build.sh looks up which one that is.
PKG_TAG:=latest

PKG_VERSION:=$(patsubst v%,%,$(PKG_TAG))
PKG_RELEASE:=1

PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-$(ARCH)
PKG_SOURCE_URL:=https://github.com/xwings/vless-rs/releases/download/$(PKG_TAG)
PKG_SOURCE_URL_FILE:=vless-rs-$(ARCH)
PKG_HASH:=skip

PKG_LICENSE:=MIT

STRIP:=:
RSTRIP:=:

include $(INCLUDE_DIR)/package.mk

define Package/vless-rs
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Web Servers/Proxies
  TITLE:=VLESS client with XHTTP transport
  URL:=https://github.com/xwings/vless-rs
  DEPENDS:=@(aarch64||x86_64)
endef

define Package/vless-rs/description
  Forwards UDP through VLESS over XHTTP. Reads the configuration of xray-core,
  as far as it needs it.
endef

define Build/Prepare
	$(INSTALL_DIR) $(PKG_BUILD_DIR)
	$(INSTALL_BIN) $(DL_DIR)/$(PKG_SOURCE) $(PKG_BUILD_DIR)/vless-rs
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/vless-rs/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/vless-rs $(1)/usr/bin/vless-rs
	chmod 4755 $(1)/usr/bin/vless-rs
endef

$(eval $(call BuildPackage,vless-rs))
