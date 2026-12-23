#!/bin/sh
# 5QTUM CLI macOS ARM64 installer. Downloads the official GitHub Release asset,
# verifies SHA-256, checks the package signature/notarization state and installs.
# It does not disable Gatekeeper, SIP or use an untrusted-installer override.
set -eu

TAG='v0.1.0-devpreview.1'
ASSET='5qtum-0.1.0-devpreview.1-macos-arm64.pkg'
SHA='f3cefe3c6d191bb48bf76cf888ca8efa7215f4c0f29648b39aefbef2fb667a3b'
BASE="https://github.com/5qtum/5qtum-releases/releases/download/${TAG}"
ACCEPT_UNSIGNED=0

usage() {
  cat <<'USAGE'
Usage: install.sh [--accept-unsigned]
Downloads the official 5QTUM macOS ARM64 developer-preview .pkg, verifies its SHA-256
and installs it with Apple Installer. This release is unsigned and not notarized, so
--accept-unsigned is required. The script never disables Gatekeeper or uses
an untrusted-installer override. User data and databases are not touched.
USAGE
}
while [ "$#" -gt 0 ]; do
  case "$1" in
    --accept-unsigned) ACCEPT_UNSIGNED=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) echo "install: unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

die() { echo "install: $*" >&2; exit 1; }
download() {
  if command -v curl >/dev/null 2>&1; then
    curl -fL --proto '=https' --tlsv1.2 --retry 3 "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget --https-only -O "$2" "$1"
  else
    die "curl or wget is required"
  fi
}

[ "$(uname -s)" = "Darwin" ] || die "this package is for macOS"
[ "$(uname -m)" = "arm64" ] || die "this package requires Apple Silicon (arm64)"
for command in shasum installer pkgutil spctl sudo; do
  command -v "$command" >/dev/null 2>&1 || die "missing required command: $command"
done
if command -v xcrun >/dev/null 2>&1 && command -v stapler >/dev/null 2>&1; then :; fi

TMP=$(mktemp -d "${TMPDIR:-/tmp}/5qtum-install.XXXXXX")
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT HUP INT TERM
PKG="$TMP/$ASSET"
echo "Downloading 5QTUM CLI ${TAG} for macOS ARM64..."
download "$BASE/$ASSET" "$PKG"
printf '%s  %s\n' "$SHA" "$PKG" | shasum -a 256 -c - >/dev/null || die "SHA-256 verification failed"
echo "SHA-256 OK: $SHA"

SIGNED=0; NOTARIZED=0
if pkgutil --check-signature "$PKG" >"$TMP/signature.txt" 2>&1; then SIGNED=1; fi
if command -v xcrun >/dev/null 2>&1; then
  if xcrun stapler validate "$PKG" >"$TMP/stapler.txt" 2>&1; then NOTARIZED=1; fi
fi
if spctl --assess --type install --verbose "$PKG" >"$TMP/spctl.txt" 2>&1; then
  SPCTL=1
else
  SPCTL=0
fi
echo "Package signature: $([ "$SIGNED" -eq 1 ] && echo signed || echo UNSIGNED)"
echo "Notarization ticket: $([ "$NOTARIZED" -eq 1 ] && echo present || echo ABSENT)"
if [ "$SPCTL" -ne 1 ]; then
  echo "Gatekeeper assessment: not approved (or not available)."
fi
if [ "$SIGNED" -ne 1 ] || [ "$NOTARIZED" -ne 1 ]; then
  cat >&2 <<'WARN'
WARNING: this 5QTUM developer-preview package is unsigned and/or not notarized.
Gatekeeper may reject it. The installer will not disable Gatekeeper, SIP or other
macOS protections or use an untrusted-installer override. If your organization requires
Gatekeeper approval, wait for a signed/notarized release.
WARN
  if [ "$ACCEPT_UNSIGNED" -ne 1 ]; then
    die "re-run with --accept-unsigned to acknowledge this unsigned developer-preview package"
  fi
fi
sudo installer -pkg "$PKG" -target /
echo "Installed. Checking version:"
/usr/local/bin/5qtum version || true
echo "Uninstall with: sudo /usr/local/share/5qtum/uninstall.sh"
echo "User databases and backups were not touched."
