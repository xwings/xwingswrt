#!/bin/sh
#
# Takes the place of OpenClash's core updater, so that updating the core installs
# the latest miemietron and not mihomo.
#
# OpenClash runs this from its update pages, and when it starts without a core.
# Its arguments, a core type, a download URL or a version, all name a build of
# mihomo, so they are ignored.

. /usr/share/openclash/log.sh
. /usr/share/openclash/uci.sh
. /usr/share/openclash/openclash_ps.sh

RELEASE="https://github.com/xwings/miemietron/releases/latest/download/miemietron-linux-$(uname -m)"
DOWNLOAD=/tmp/miemietron

CORE=/etc/openclash/core/clash_meta
[ "$(uci_get_config small_flash_memory)" != 1 ] || CORE="/tmp$CORE"

# The GitHub proxy chosen in OpenClash. jsDelivr is one that has no release files.
PROXY=$(uci_get_config github_address_mod)
case "$PROXY" in
	*jsdelivr*) PROXY="" ;;
	http*) ;;
	*) PROXY="" ;;
esac

# finish <1 to restart OpenClash, or 0> <exit status>
finish() {
	rm -f "$DOWNLOAD" "$CORE.new"
	job_done "$1" "${OIX_INSTALL_ONLY:-0}"
	exit "$2"
}

fail() {
	LOG_ERROR "【Miemietron】$1"
	finish 0 1
}

fetch() {
	curl -fsSL --connect-timeout 10 --speed-time 30 --speed-limit 1 --retry 2 "$1"
}

is_latest() {
	[ "$(sha256sum "$1" 2>/dev/null | cut -d' ' -f1)" = "$LATEST" ]
}

job_start
job_lock /tmp/lock/openclash_core.lock

# From GitHub itself when possible, or a proxy could vouch for its own download.
LATEST=$(fetch "$RELEASE.sha256" || fetch "$PROXY$RELEASE.sha256")
LATEST=${LATEST%% *}
[ "${#LATEST}" = 64 ] || fail "Could not look up the latest release, check the network or try again later"

if is_latest "$CORE"; then
	LOG_TIP "【Miemietron】Already up to date"
	finish 0 0
fi

LOG_TIP "【Miemietron】Downloading the latest release..."
fetch "$PROXY$RELEASE" > "$DOWNLOAD" || fail "Download failed, check the network or try again later"
is_latest "$DOWNLOAD" || fail "The download does not match its checksum"

# Next to the old core first, so that the last step cannot leave half a file.
# OpenClash wants its core setuid root.
mkdir -p "${CORE%/*}"
mv "$DOWNLOAD" "$CORE.new" && chmod 4755 "$CORE.new" || fail "Could not write to ${CORE%/*}"
VERSION=$("$CORE.new" -v) || fail "The new version does not run on this router"
mv -f "$CORE.new" "$CORE" || fail "Could not replace $CORE"

LOG_TIP "【Miemietron】Updated to $(echo "$VERSION" | cut -d' ' -f3)"
finish 1 0
