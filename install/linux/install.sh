#!/bin/sh
# 5QTUM CLI Linux x86_64 installer. Downloads the official GitHub Release asset,
# verifies SHA-256, checks prerequisites, installs, and preserves user data.
set -eu

TAG='v0.1.0-devpreview.1'
PRODUCT='0.1.0-devpreview.1'
TAR='5qtum-0.1.0-devpreview.1-linux-x86_64.tar.gz'
DEB='5qtum_0.1.0-devpreview.1_amd64.deb'
TAR_SHA='8a95b88c3c996cf3b3af5707b9ce45a45cce0b38c11b34faa221c0cd0bdbcc67'
DEB_SHA='29bf3f9ab9aecd5b1a8271f195115f9a08c1ed56e931523b99fc23eb5bdabb48'
BASE="https://github.com/5qtum/5qtum-releases/releases/download/${TAG}"
METHOD=auto

usage() {
  cat <<'USAGE'
Usage: install.sh [--method deb|tar|auto]
Installs 5QTUM CLI from the official GitHub Release. It verifies SHA-256 before
installing. The .deb path uses apt-get or dpkg and requires root or sudo; the
portable .tar.gz path installs under $HOME/.local (or FIVEQTUM_PREFIX) and needs no root.
No user data, database or backup is removed; no remote pipe-to-shell or forced package install is used.
USAGE
}
while [ "$#" -gt 0 ]; do
  case "$1" in
    --method) [ "$#" -ge 2 ] || { echo "--method requires deb, tar or auto" >&2; exit 2; }; METHOD=$2; shift 2 ;;
    --method=*) METHOD=${1#*=}; shift ;;
    --help|-h) usage; exit 0 ;;
    *) echo "install: unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done
case "$METHOD" in deb|tar|auto) ;; *) echo "install: --method must be deb, tar or auto" >&2; exit 2 ;; esac

die() { echo "install: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "missing required command: $1"; }
download() {
  if command -v curl >/dev/null 2>&1; then
    curl -fL --proto '=https' --tlsv1.2 --retry 3 "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget --https-only -O "$2" "$1"
  else
    die "curl or wget is required"
  fi
}
run_root() {
  if [ "$(id -u)" -eq 0 ]; then "$@"
  elif command -v sudo >/dev/null 2>&1; then sudo "$@"
  else die "root or sudo is required for the .deb method"; fi
}

[ "$(uname -s)" = "Linux" ] || die "this package is for Linux"
[ "$(uname -m)" = "x86_64" ] || die "this package requires x86_64 Linux"
for command in sha256sum awk; do need "$command"; done
if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then die "curl or wget is required"; fi
command -v getconf >/dev/null 2>&1 || die "getconf is required to check glibc"
GLIBC=$(getconf GNU_LIBC_VERSION 2>/dev/null | awk '{print $2}')
[ -n "$GLIBC" ] || die "unable to determine glibc version"
if [ "$(printf '%s\n%s\n' 2.38 "$GLIBC" | sort -V | head -n 1)" != "2.38" ]; then
  die "glibc >= 2.38 is required (found $GLIBC)"
fi
if [ "$METHOD" = "auto" ]; then
  if command -v apt-get >/dev/null 2>&1 || command -v dpkg >/dev/null 2>&1; then METHOD=deb; else METHOD=tar; fi
fi
if [ "$METHOD" = "deb" ]; then
  command -v apt-get >/dev/null 2>&1 || command -v dpkg >/dev/null 2>&1 || die "the .deb method requires apt-get or dpkg"
elif [ "$METHOD" = "tar" ]; then
  for command in tar install; do need "$command"; done
fi

TMP=$(mktemp -d "${TMPDIR:-/tmp}/5qtum-install.XXXXXX")
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT HUP INT TERM

if [ "$METHOD" = "deb" ]; then
  FILE="$TMP/$DEB"
  echo "Downloading 5QTUM CLI ${PRODUCT} Debian package..."
  download "$BASE/$DEB" "$FILE"
  printf '%s  %s\n' "$DEB_SHA" "$FILE" | sha256sum -c - >/dev/null || die "SHA-256 verification failed"
  echo "SHA-256 OK: $DEB_SHA"
  if command -v apt-get >/dev/null 2>&1; then
    DEBIAN_FRONTEND=noninteractive run_root apt-get install -y "$FILE"
  else
    run_root dpkg -i "$FILE"
  fi
  echo "Installed 5qtum. Checking version:"
  /usr/bin/5qtum version || true
  echo "Uninstall with: sudo apt remove 5qtum (or sudo dpkg -r 5qtum)"
else
  FILE="$TMP/$TAR"
  echo "Downloading 5QTUM CLI ${PRODUCT} portable package..."
  download "$BASE/$TAR" "$FILE"
  printf '%s  %s\n' "$TAR_SHA" "$FILE" | sha256sum -c - >/dev/null || die "SHA-256 verification failed"
  echo "SHA-256 OK: $TAR_SHA"
  mkdir -p "$TMP/extract"
  tar -xzf "$FILE" -C "$TMP/extract"
  PKGROOT=$(find "$TMP/extract" -mindepth 1 -maxdepth 1 -type d -name '5qtum-*-linux-x86_64' | head -n 1)
  [ -n "$PKGROOT" ] || die "unexpected tarball layout"
  PREFIX="${FIVEQTUM_PREFIX:-$HOME/.local}"
  FIVEQTUM_PREFIX="$PREFIX" sh "$PKGROOT/install.sh"
  echo "Installed under $PREFIX. Ensure $PREFIX/bin is on PATH."
fi
echo "User databases and backups were not touched."
