# Installation

Official packages are GitHub Release assets. The scripts in this repository download the package
from the release, verify the SHA-256 below, then install it. Do not use `curl … | bash` or
`curl … | sh`; save the file, inspect it and execute it explicitly.

Release: https://github.com/5qtum/5qtum-releases/releases/tag/v0.1.0-devpreview.1

## Linux x86_64

### Debian / Ubuntu (.deb)

```sh
git clone https://github.com/5qtum/5qtum-releases.git
cd 5qtum-releases
sh install/linux/install.sh --method deb
```

The script verifies the package, checks for `apt-get`/`dpkg` and root or `sudo`, installs the
package, and preserves user data. It does not use `--force` options. The package depends on
`libc6 (>= 2.38)` and `libgcc-s1`; a Debian package manager resolves those dependencies.

### Portable tarball (no root)

```sh
git clone https://github.com/5qtum/5qtum-releases.git
cd 5qtum-releases
sh install/linux/install.sh --method tar
```

The default prefix is `$HOME/.local`. Override it with `FIVEQTUM_PREFIX=/path` if needed. The
portable installer verifies its payload and does not remove any user database or backup.

### Uninstall

```sh
sh install/linux/uninstall.sh
```

The script removes only the installed CLI and its documentation. It does not delete
`$HOME/5qtum-demo`, databases, backups or user-created directories.

## macOS ARM64 (Apple Silicon)

The package is the **unsigned, not notarized** developer-preview `.pkg`. It is not a signed or
Gatekeeper-approved release. The script obeys macOS protections and does not pass
`-allowUntrusted`; macOS may reject installation until the publisher provides a Developer ID
signature and notarization.

```sh
git clone https://github.com/5qtum/5qtum-releases.git
cd 5qtum-releases
sh install/macos/install.sh --accept-unsigned
```

If the package is signed and notarized in a future release, the explicit unsigned acceptance flag
is not required.

```sh
sh install/macos/uninstall.sh
```

This runs the installed uninstaller. It does not delete databases or backups.

## Direct package verification

Download a package plus `SHA256SUMS` from the release and run, in the download directory:

```sh
# macOS
shasum -a 256 -c SHA256SUMS

# Linux
sha256sum -c SHA256SUMS
```

Expected package hashes:

```text
f3cefe3c6d191bb48bf76cf888ca8efa7215f4c0f29648b39aefbef2fb667a3b  macOS .pkg
8a95b88c3c996cf3b3af5707b9ce45a45cce0b38c11b34faa221c0cd0bdbcc67  Linux .tar.gz
29bf3f9ab9aecd5b1a8271f195115f9a08c1ed56e931523b99fc23eb5bdabb48  Linux .deb
```

## Windows

**Not available.** The engine storage layer is Unix-only and no Windows native build exists.
There is no Windows installer and no Windows asset in this release. Do not install an
unofficial Windows package.
