#!/bin/bash
#
# Builds OpenWrt for one device and puts the images in build/firmware.
# README.md explains the settings and how to add a device.

set -euo pipefail

# A PATH with spaces, as WSL makes it from the Windows one, breaks the build.
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$ROOT/settings.sh"

# Where our packages go in the OpenWrt tree.
PACKAGES=package/xwingswrt

usage() {
    cat <<EOF
Usage: ./build.sh -c <device> [options]

  -c <device>     device to build for, see below
  -r <source>     OpenWrt to build, as owner/repo:branch (default: $DEFAULT_SOURCE)
  -p <directory>  start with the downloads of another OpenWrt tree, from its dl/
  -d 1            build one thing at a time, to see where an error comes from
  -h              show this help

Devices:
$(cd "$ROOT/config" && printf '  %s\n' */ | tr -d /)
EOF
}

die() {
    echo "build.sh: $*" >&2
    exit 1
}

# clone <owner/repo[:branch]> <directory>
clone() {
    local repo=${1%%:*} branch=
    [[ $1 != *:* ]] || branch=${1#*:}
    git clone --depth 1 ${branch:+--branch "$branch"} "https://github.com/$repo" "$2"
}

# The next three are for patch.sh of a device as well. They run in the OpenWrt
# tree, and may find it already changed by an earlier build. When OpenWrt no
# longer has what they change they stop the build, where sed and cp would leave
# the firmware without the change.

# add_package <owner/repo[:branch]>
add_package() {
    local repo=${1%%:*}
    # LuCI names a package after its directory, so that has to be the one of the repository
    local directory=$PACKAGES/${repo#*/}

    # A device can have its own version of one in PACKAGE_REPOS
    rm -rf "$directory"
    clone "$1" "$directory"
}

# replace_text <file> <text> <new text>
replace_text() {
    local before after
    before=$(<"$1")

    # What an earlier build changed goes back first, so as not to change it twice
    after=${before//"$3"/"$2"}
    [[ $after == *"$2"* ]] || die "$1 in $SOURCE does not have: $2"
    after=${after//"$2"/"$3"}
    [ "$after" = "$before" ] || printf '%s\n' "$after" > "$1"
}

# replace_file <file> <new file>
replace_file() {
    [ -f "$1" ] || die "$SOURCE does not have $1"
    cp --preserve=timestamps "$2" "$1"
}

# setting <name>: the value it has in .config
setting() {
    sed -n "s/^CONFIG_$1=\"\(.*\)\"$/\1/p" .config
}

DEVICE=
SOURCE=$DEFAULT_SOURCE
DOWNLOADS=
DEBUG=

while getopts c:r:p:d:h option; do
    case $option in
        c) DEVICE=$OPTARG ;;
        r) SOURCE=$OPTARG ;;
        p) DOWNLOADS=$(realpath "$OPTARG")/dl ;;
        d) DEBUG=$OPTARG ;;
        h) usage; exit ;;
        *) usage >&2; exit 1 ;;
    esac
done

[ -n "$DEVICE" ] || { usage >&2; exit 1; }
DEVICE_DIR=$ROOT/config/$DEVICE
[ -f "$DEVICE_DIR/$DEVICE" ] || die "no device $DEVICE in config/, see ./build.sh -h"
[ -z "$DOWNLOADS" ] || [ -d "$DOWNLOADS" ] || die "no directory $DOWNLOADS"

### The OpenWrt tree, one for each source

TREE=$ROOT/build/${SOURCE//[:\/]/-}
if [ -d "$TREE" ]; then
    echo "Using $TREE as it is, delete it to get the latest OpenWrt"
else
    clone "$SOURCE" "$TREE"
fi
cd "$TREE"

if [ -n "$DOWNLOADS" ]; then
    mkdir -p dl
    cp -au "$DOWNLOADS/." dl/
fi

### Packages: ours, those of the device, those of PACKAGE_REPOS

# The last build may have been for another device, so start over. OpenWrt's notes
# on our packages go too: they keep it from installing the ones of the feeds.
rm -rf "$PACKAGES" tmp/info/.packageinfo-xwingswrt_*

# These are copies because the path of a link's target would end up in the firmware.
mkdir "$PACKAGES"
cp -a "$ROOT/package" "$PACKAGES/local"
[ ! -d "$DEVICE_DIR/package" ] || cp -a "$DEVICE_DIR/package" "$PACKAGES/device"
for repo in "${PACKAGE_REPOS[@]}"; do
    add_package "$repo"
done

# Ours with PKG_TAG:=latest get the tag of their latest release.
for makefile in "$PACKAGES"/local/*/Makefile; do
    grep -q '^PKG_TAG:=latest$' "$makefile" || continue
    package=$(basename "$(dirname "$makefile")")
    # Redirects to .../releases/tag/<tag>
    url=$(curl -fsSL --retry 3 -o /dev/null -w '%{url_effective}' "https://github.com/xwings/$package/releases/latest") || url=
    [[ $url == */tag/* ]] || die "cannot find the latest release of $package on GitHub"
    echo "Using $package ${url##*/}"
    sed -i "s|^PKG_TAG:=latest$|PKG_TAG:=${url##*/}|" "$makefile"
    # Download it again, as a release can change without a new tag
    rm -f "dl/$package"-*
done

### Changes to OpenWrt

replace_text package/base-files/files/etc/passwd /bin/ash /bin/bash

if [ -f "$DEVICE_DIR/patch.sh" ]; then
    source "$DEVICE_DIR/patch.sh"
    EnablePatch
fi

# OpenWrt copies this directory into the firmware.
rm -rf files
cp -R "$ROOT/files" files
[ ! -d "$DEVICE_DIR/files" ] || cp -R "$DEVICE_DIR/files/." files

### Packages of the feeds

# Those that we have as well are not installed. Any that an earlier build did
# install would be used instead of ours, so remove them all first.
./scripts/feeds update -a
./scripts/feeds uninstall -a > /dev/null
./scripts/feeds install -a

### Configuration

cat "$ROOT/config/common" "$DEVICE_DIR/$DEVICE" > .config
make defconfig

# OpenWrt drops what it does not know or cannot build without a word. When that
# is the device itself, it goes on to build for some other device.
dropped=$(grep -h '^CONFIG_.*=[^n]' "$ROOT/config/common" "$DEVICE_DIR/$DEVICE" | sort -u | grep -vxFf .config || true)
lost=$(grep '^CONFIG_TARGET_.*_DEVICE_' <<< "$dropped" || true)
[ -z "$lost" ] || die "$SOURCE does not have the device: $lost"

report_dropped() {
    [ -z "$dropped" ] || echo "In config/, but not possible with $SOURCE on $DEVICE:" \
        "$(sed 's/^CONFIG_//; s/=.*//' <<< "$dropped" | xargs)"
}
report_dropped

### Build

make download -j"$CPU_COUNT"
if [ "$DEBUG" = 1 ]; then
    make -j1 V=sc
else
    make -j"$CPU_COUNT" V=s
fi

### Images

board=$(setting TARGET_BOARD)
subtarget=$(setting TARGET_SUBTARGET)
profile=$(setting TARGET_PROFILE)
name=$board-$subtarget-${profile#DEVICE_}

mkdir -p "$ROOT/build/firmware"
found=
for ending in "${FIRMWARE_IMAGES[@]}"; do
    for image in "bin/targets/$board/$subtarget"/*-"$name-$ending"; do
        # Neither a pattern without a match nor an image of an earlier build
        [ "$image" -nt .config ] || continue
        sum=$(sha256sum "$image")
        found=$ROOT/build/firmware/xwingswrt-$DEVICE-$(date +%Y%m%d)-Full-${sum:0:5}-$ending
        cp "$image" "$found"
        echo "Firmware: $found"
    done
done
[ -n "$found" ] || die "no image of $name in $TREE/bin/targets is in FIRMWARE_IMAGES"
report_dropped
