#!/bin/sh
# Emit the DSM INFO file to stdout. build-spk.sh runs this so version/arch/
# checksum stay in one place. Keep keys DSM 7.2+ compatible.
: "${SILO_SPK_VERSION:=0.1.0-1}"
: "${SILO_SPK_ARCH:=noarch}"
cat <<INFO
package="silo"
version="${SILO_SPK_VERSION}"
os_min_ver="7.2-64570"
displayname="Silo Media Server"
description="Self-hosted media streaming server (Go + PostgreSQL + Redis) run via Container Manager. Direct play, remux, hardware-accelerated transcoding, and a Jellyfin-compatible API. This is an unofficial community package; Silo brand assets are not included."
maintainer="liquidmonks"
maintainer_url="https://github.com/liquidmonks/silo-server"
distributor="liquidmonks"
distributor_url="https://github.com/liquidmonks/silo-server"
support_url="https://github.com/Silo-Server/silo-server/issues"
arch="${SILO_SPK_ARCH}"
adminport="8090"
adminprotocol="http"
startable="yes"
ctl_stop="yes"
silent_install="no"
silent_upgrade="no"
silent_uninstall="no"
install_dep_packages="ContainerManager"
thirdparty="yes"
INFO
