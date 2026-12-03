#!/bin/sh
# Emit DSM 7.2+ INFO metadata to stdout.
set -eu

: "${SILO_SPK_VERSION:=0.1.0-1}"
: "${SILO_SPK_ARCH:=x86_64}"
: "${SILO_PACKAGE_CHECKSUM:=}"

case "$SILO_SPK_ARCH" in
  x86_64|amd64)
    DSM_ARCH_LIST="x86_64 apollolake avoton braswell broadwell broadwellnk broadwellnkv2 broadwellntbap denverton dockerx64 epyc7002 epyc7003 epyc7003ntb geminilake geminilakenk grantley purley kvmx64 v1000 v1000nk r1000 r1000nk"
    ;;
  armv8|aarch64|arm64)
    DSM_ARCH_LIST="armv8 aarch64 rtd1296 rtd1619b armada37xx"
    ;;
  *)
    DSM_ARCH_LIST="$SILO_SPK_ARCH"
    ;;
esac

cat <<INFO
package="silo"
version="${SILO_SPK_VERSION}"
os_min_ver="7.2-64570"
displayname="Silo"
description="Standalone native media streaming server for movies, series, audiobooks, ebooks, podcasts, and manga. Runs directly on Synology DSM as an unprivileged package without Docker or Container Manager, bundling Silo, private Unix-socket PostgreSQL 18 + pgvector, libvips, and FFmpeg."
maintainer="Liquid Monks"
maintainer_url="https://github.com/liquidmonks/silo-server"
distributor="Liquid Monks"
distributor_url="https://github.com/liquidmonks/silo-server"
support_url="https://github.com/Silo-Server/silo-server/issues"
arch="${DSM_ARCH_LIST}"
dsmuidir="ui"
dsmappname="com.liquidmonks.silo"
adminport="8090"
adminprotocol="http"
adminurl="/"
startable="yes"
ctl_stop="yes"
checkport="no"
support_conf_folder="yes"
silent_install="no"
silent_upgrade="no"
silent_uninstall="no"
thirdparty="yes"
INFO

if [ -n "$SILO_PACKAGE_CHECKSUM" ]; then
  printf 'checksum="%s"\n' "$SILO_PACKAGE_CHECKSUM"
fi
