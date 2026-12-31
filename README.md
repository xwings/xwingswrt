[![Chat on Telegram](https://img.shields.io/badge/Chat%20on-Telegram-brightgreen.svg)](https://t.me/xwingswrt)

---

Customized OpenWRT firmware, build for national level harden Internet access. LANG=EN mostly.

Firmware includes :-
- Linux Kernel 6.x
- Latest OpenWrt (Vanilla)
- OpenClash, with [miemietron](https://github.com/xwings/miemietron) as its core
- [vless-rs](https://github.com/xwings/vless-rs)
- Argon Theme
- Bash Shell
- USB Modem Support (QMI)

Supported Hardware:
- x86_64
- Airpi AP3000E
- GL-iNet AX1800
- GL-iNet MT3000
- GL-iNet MT3600BE
- GL-iNet MT6000
- XiaoMi AX3600 (with OpenWrt 25.12, not with main)
- Zyxel EX5700 (Custom)

---

#### Screenshot:

[![Overview](https://github.com/xwings/xwingswrt/raw/master/screenshot/overview.png)](https://github.com/xwings/xwingswrt/raw/master/screenshot/overview.png)

[![Realtime](https://github.com/xwings/xwingswrt/raw/master/screenshot/realtime.png)](https://github.com/xwings/xwingswrt/raw/master/screenshot/realtime.png)

[![OpenClash](https://github.com/xwings/xwingswrt/raw/master/screenshot/openclash.png)](https://github.com/xwings/xwingswrt/raw/master/screenshot/openclash.png)

---

#### How To Build:

Build Enviroment (Debian 11/12):
```
sudo apt install -y ack antlr3 aria2 asciidoc autoconf automake autopoint binutils bison build-essential \
bzip2 ccache cmake cpio curl device-tree-compiler fastjar flex gawk gettext gcc-multilib g++-multilib \
git gperf haveged help2man intltool libc6-dev-i386 libelf-dev libglib2.0-dev libgmp3-dev libltdl-dev \
libmpc-dev libmpfr-dev libncurses5-dev libncursesw5-dev libreadline-dev libssl-dev libtool lrzsz \
mkisofs msmtp nano ninja-build p7zip p7zip-full patch pkgconf python2.7 python3 python3-pip libpython3-dev qemu-utils \
rsync scons squashfs-tools subversion swig texinfo uglifyjs upx-ucl unzip vim wget xmlto xxd zlib1g-dev
```

Clone:
```
git clone https://github.com/xwings/xwingswrt.git
```

Build:
```
cd xwingswrt
./build.sh -c x86_64
```

The images end up in `build/firmware`.

Options:
- -c : Device to build for (required), one of the directories in `config/`
- -r : OpenWrt to build, as owner/repo:branch (default: openwrt/openwrt:main)
- -p : Directory of another OpenWrt tree, to start with the downloads in its `dl/`
- -d : Set to 1 to build one thing at a time, to see where an error comes from
- -h : Show the options and the devices

Build with another OpenWrt:
```
./build.sh -c x86_64 -r openwrt/openwrt:openwrt-25.12
```

Each OpenWrt has its own tree in `build/`. The next build uses it again and only builds what changed. It gets the latest feeds, `PACKAGE_REPOS`, miemietron and vless-rs, but not a newer OpenWrt: delete the tree to get that. Delete it after changing a `patch.sh` too.

#### Configuration:

`settings.sh`:
- `DEFAULT_SOURCE`: OpenWrt to build without `-r`
- `CPU_COUNT`: Jobs to run at the same time (default: 4)
- `PACKAGE_REPOS`: Repositories with more packages
- `FIRMWARE_IMAGES`: Images to put in `build/firmware`

What goes into the firmware:
- `config/common`: OpenWrt options and packages for every device
- `files/`: Files for every device, copied into the firmware as they are
- `package/`: Our own OpenWrt packages, miemietron and vless-rs
- `config/<device>/<device>`: OpenWrt options and packages for one device
- `config/<device>/files/`: Files for one device (optional)
- `config/<device>/package/`: OpenWrt packages for one device (optional)
- `config/<device>/patch.sh`: Changes to OpenWrt itself for one device (optional)

To add a device, add its directory with the options that select it in OpenWrt, like `config/gl-inet-mt6000/gl-inet-mt6000`.

`patch.sh` defines a function `EnablePatch`, which runs in the OpenWrt tree. `$DEVICE_DIR` is the directory of the device. To help with the changes, there are:
- `add_package <owner/repo[:branch]>`: Adds the packages of a repository, in place of one with the same name in `PACKAGE_REPOS`
- `replace_text <file> <text> <new text>`: Stops the build when the file does not have the text
- `replace_file <file> <new file>`: Stops the build when OpenWrt does not have the file

#### Miemietron:

`package/miemietron` installs miemietron as the core of OpenClash. It also replaces the script that OpenClash updates its core with, so that the update page of OpenClash installs the latest miemietron.

Every build takes the latest release of miemietron and vless-rs. To build with another one, put its tag in place of `latest` in `package/miemietron/Makefile` or `package/vless-rs/Makefile`.

Updating the OpenClash plugin on the router brings back its own script, which installs mihomo. To update the plugin, flash a new firmware.

#### Login information

Via http://192.168.1.1
```
Username: root
Password: password
```

#### How To Setup x86_64:

- [How to Install Proxmox 7.3 - The Complete Guide](https://www.youtube.com/watch?v=6NfZ1R6jrXQ)
- [Run an OpenWRT VM on Proxmox VE](https://www.youtube.com/watch?v=_fh7tnQW034)

---

#### Credits:
- https://openwrt.org/ - OpenWrt Project
- https://github.com/coolsnowwolf/lede - Alternative OpenWrt source (optional)
- https://github.com/Hyy2001X - AutoBuild framework
- https://github.com/vernesong/OpenClash - OpenClash
- https://github.com/jerrykuku/luci-theme-argon - Argon Theme
- https://github.com/jerrykuku/luci-app-argon-config - Argon Config
