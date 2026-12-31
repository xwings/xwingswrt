define Device/airpi-ap3000e
  DEVICE_VENDOR := Airpi
  DEVICE_MODEL := Airpi-AP3000E
  DEVICE_DTS := mt7981b-airpi-ap3000e
  DEVICE_DTS_DIR := ../dts
  DEVICE_PACKAGES := kmod-mt7915e kmod-mt7981-firmware mt7981-wo-firmware kmod-usb3 f2fsck mkf2fs
  UBINIZE_OPTS := -E 5
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  KERNEL_IN_UBI := 1
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
endef
TARGET_DEVICES += airpi-ap3000e
