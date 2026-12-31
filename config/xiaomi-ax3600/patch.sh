EnablePatch() {
    replace_file target/linux/qualcommax/ipq807x/base-files/etc/init.d/bootcount \
        "$DEVICE_DIR/bootcount"
    replace_file target/linux/qualcommax/files/arch/arm64/boot/dts/qcom/ipq8071-ax3600.dts \
        "$DEVICE_DIR/ipq8071-ax3600.dts"
}
