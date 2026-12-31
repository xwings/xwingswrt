# Settings for build.sh. What goes into the firmware is chosen in config/.

# OpenWrt to build, as owner/repo:branch. build.sh -r overrides it.
DEFAULT_SOURCE="openwrt/openwrt:main"

# Jobs to run at the same time.
CPU_COUNT=4

# Repositories with packages that OpenWrt does not have, or that replace the
# ones it has, as owner/repo or owner/repo:branch.
PACKAGE_REPOS=(
    jerrykuku/luci-theme-argon
    vernesong/OpenClash:dev
)

# Images to put in build/firmware, by the end of their name.
FIRMWARE_IMAGES=(
    initramfs-kernel.bin
    ext4-combined.img.gz
    squashfs-combined.img.gz
    ext4-combined-efi.img.gz
    squashfs-combined-efi.img.gz
    squashfs-sysupgrade.bin
    squashfs-factory.ubi
)
