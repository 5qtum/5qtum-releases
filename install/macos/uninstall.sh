#!/bin/sh
# Removes only 5QTUM package-managed CLI files; never removes user databases/backups.
set -eu
[ "$(uname -s)" = "Darwin" ] || { echo "uninstall: this script is for macOS" >&2; exit 1; }
UNINSTALLER=/usr/local/share/5qtum/uninstall.sh
[ -x "$UNINSTALLER" ] || { echo "uninstall: 5QTUM is not installed at /usr/local/share/5qtum" >&2; exit 1; }
sudo "$UNINSTALLER"
echo "User databases and backups were not touched."
