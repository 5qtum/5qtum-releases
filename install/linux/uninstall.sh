#!/bin/sh
# Removes only package-managed 5QTUM CLI files; never user databases or backups.
set -eu
run_root() {
  if [ "$(id -u)" -eq 0 ]; then "$@"
  elif command -v sudo >/dev/null 2>&1; then sudo "$@"
  else echo "uninstall: root or sudo is required" >&2; exit 1; fi
}
if command -v dpkg >/dev/null 2>&1 && dpkg -s 5qtum >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    run_root apt-get remove -y 5qtum
  else
    run_root dpkg -r 5qtum
  fi
  echo "5QTUM CLI package removed. User data and backups were not touched."
  exit 0
fi
if [ -x "$HOME/.local/share/5qtum/uninstall.sh" ]; then
  "$HOME/.local/share/5qtum/uninstall.sh"
  echo "5QTUM CLI portable install removed. User data and backups were not touched."
  exit 0
fi
if [ -x /usr/local/share/5qtum/uninstall.sh ]; then
  run_root /usr/local/share/5qtum/uninstall.sh
  echo "5QTUM CLI removed. User data and backups were not touched."
  exit 0
fi
echo "uninstall: no installed 5QTUM CLI was found" >&2
exit 1
