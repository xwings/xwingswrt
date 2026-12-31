EnablePatch() {
    local image=target/linux/mediatek/image
    local base_files=target/linux/mediatek/filogic/base-files

    add_package 4IceG/luci-app-sms-tool

    # The board, which OpenWrt does not have
    cp -p "$DEVICE_DIR"/dts/*.dts target/linux/mediatek/dts/
    cp -p "$DEVICE_DIR/airpi-ap3000e.mk" "$image/"
    grep -q airpi-ap3000e.mk "$image/filogic.mk" ||
        printf '\ninclude ./airpi-ap3000e.mk\n' >> "$image/filogic.mk"

    # Same ports as the GL-MT3000, same upgrade as the GL-MT6000
    replace_text "$base_files/etc/board.d/02_network" \
        $'\tglinet,gl-mt3000|' \
        $'\tairpi,ap3000e|\\\n\tglinet,gl-mt3000|'
    replace_text "$base_files/lib/upgrade/platform.sh" \
        $'\tglinet,gl-mt6000|' \
        $'\tairpi,ap3000e|\\\n\tglinet,gl-mt6000|'

    # Four addresses made from the serial number of the eMMC: LAN, WAN and the two radios
    replace_text "$base_files/etc/board.d/02_network" \
        $'\tlocal label_mac=""\n\n\tcase $board in' \
        '	local label_mac=""

	case $board in
	airpi,ap3000e)
		lan_mac=$(macaddr_generate_from_mmc_cid mmcblk0)
		wan_mac=$(macaddr_add "$lan_mac" 1)
		;;'
    replace_text "$base_files/etc/hotplug.d/ieee80211/11_fix_wifi_mac" \
        $'\tglinet,gl-mt6000|' \
        '	airpi,ap3000e)
		addr=$(macaddr_generate_from_mmc_cid mmcblk0)
		[ "$PHYNBR" = "0" ] && macaddr_add $addr 2 > /sys${DEVPATH}/macaddress
		[ "$PHYNBR" = "1" ] && macaddr_add $addr 3 > /sys${DEVPATH}/macaddress
		;;
	glinet,gl-mt6000|'
}
