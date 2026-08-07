#!/usr/bin/env bash
# Build a Synology DSM .spk for Silo. Deterministic: fixed owner/mtime/sort so
# repeated builds hash identically. Requires GNU tar + gzip.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
: "${SILO_SPK_VERSION:=0.1.0-1}"
: "${SILO_SPK_ARCH:=noarch}"
export SILO_SPK_VERSION SILO_SPK_ARCH
OUT_DIR="${OUT_DIR:-${HERE}/dist}"
SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-1735689600}"  # 2025-01-01, override in CI

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

tar_det() { # deterministic tar: tar_det <output> <-C dir> <items...>
  local out="$1"; shift
  tar --sort=name --owner=0 --group=0 --numeric-owner \
      --mtime="@${SOURCE_DATE_EPOCH}" -cf "$out" "$@"
}

echo "==> Generating INFO (v${SILO_SPK_VERSION}, arch=${SILO_SPK_ARCH})"
"${HERE}/INFO.sh" > "${STAGE}/INFO"

echo "==> Building package.tgz payload (extracted to the package target dir)"
PKGROOT="$(mktemp -d)"
cp -r "${HERE}/package" "${PKGROOT}/package"
tar_det "${STAGE}/package.tgz.tar" -C "$PKGROOT" package
gzip -n -9 < "${STAGE}/package.tgz.tar" > "${STAGE}/package.tgz"
rm -f "${STAGE}/package.tgz.tar"
rm -rf "$PKGROOT"

echo "==> Staging SPK members"
cp -r "${HERE}/scripts" "${STAGE}/scripts"
cp -r "${HERE}/conf" "${STAGE}/conf"
cp -r "${HERE}/WIZARD_UIFILES" "${STAGE}/WIZARD_UIFILES"
cp "${HERE}/PACKAGE_ICON.PNG" "${STAGE}/PACKAGE_ICON.PNG"
cp "${HERE}/PACKAGE_ICON_256.PNG" "${STAGE}/PACKAGE_ICON_256.PNG"
[ -f "${HERE}/../../LICENSE" ] && cp "${HERE}/../../LICENSE" "${STAGE}/LICENSE" || true
chmod 0755 "${STAGE}/scripts"/*

echo "==> Assembling outer .spk archive"
mkdir -p "$OUT_DIR"
SPK="${OUT_DIR}/silo-${SILO_SPK_VERSION}-${SILO_SPK_ARCH}.spk"
MEMBERS=(INFO package.tgz scripts conf WIZARD_UIFILES PACKAGE_ICON.PNG PACKAGE_ICON_256.PNG)
[ -f "${STAGE}/LICENSE" ] && MEMBERS+=(LICENSE)
tar_det "$SPK" -C "$STAGE" "${MEMBERS[@]}"

echo "==> Built: $SPK"
echo "    sha256: $(sha256sum "$SPK" | cut -d' ' -f1)"
