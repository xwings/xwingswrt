# Miemietron, installed as the core of OpenClash in place of mihomo.

include $(TOPDIR)/rules.mk

PKG_NAME:=miemietron
# The tag of a release, or latest: build.sh looks up which one that is.
PKG_TAG:=latest

PKG_VERSION:=$(patsubst v%,%,$(PKG_TAG))
PKG_RELEASE:=1

PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-$(ARCH)
PKG_SOURCE_URL:=https://github.com/xwings/miemietron/releases/download/$(PKG_TAG)
PKG_SOURCE_URL_FILE:=miemietron-linux-$(ARCH)
PKG_HASH:=skip

PKG_LICENSE:=MIT

# Keep the binary as released: the updater goes by its checksum.
STRIP:=:
RSTRIP:=:

include $(INCLUDE_DIR)/package.mk

define Package/miemietron
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Web Servers/Proxies
  TITLE:=Proxy core for OpenClash, in place of mihomo
  URL:=https://github.com/xwings/miemietron
  DEPENDS:=@(aarch64||x86_64) +luci-app-openclash
endef

define Package/miemietron/description
  Rust rewrite of mihomo (Clash Meta) for low-powered routers. This installs it
  as the core of OpenClash and makes OpenClash update it from its own releases.
endef

define Build/Prepare
	$(INSTALL_DIR) $(PKG_BUILD_DIR)
	$(INSTALL_BIN) $(DL_DIR)/$(PKG_SOURCE) $(PKG_BUILD_DIR)/miemietron
endef

define Build/Configure
endef

# The updater calls these functions of OpenClash. When one is gone, fail here
# and not on the router.
OPENCLASH_FUNCTIONS:=job_start job_lock job_done uci_get_config LOG_TIP LOG_ERROR

define Build/Compile
	$(foreach f,$(OPENCLASH_FUNCTIONS), \
		grep -q "^$(f) *()" $(STAGING_DIR_ROOT)/usr/share/openclash/*.sh || { \
			echo "OpenClash no longer has $(f)(), which files/openclash_core.sh calls" >&2; \
			exit 1; \
		};)
endef

define Package/miemietron/install
	$(INSTALL_DIR) $(1)/etc/openclash/core
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/miemietron $(1)/etc/openclash/core/clash_meta
	chmod 4755 $(1)/etc/openclash/core/clash_meta
endef

# Copied over the root filesystem after installation, as the file belongs to
# luci-app-openclash
define Package/miemietron/install-overlay
	$(INSTALL_DIR) $(1)/usr/share/openclash
	$(INSTALL_BIN) ./files/openclash_core.sh $(1)/usr/share/openclash/openclash_core.sh
endef

$(eval $(call BuildPackage,miemietron))
