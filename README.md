# 5QTUM Releases

Official distribution repository for 5QTUM CLI installers. This repository is the source of the
public package assets; `https://5qtum.com/downloads` links to the GitHub Release assets defined here.

## Current release

- Tag: **v0.1.0-devpreview.1**
- Package version: **0.1.0-devpreview.1**
- Channel: **Developer Preview** — prerelease
- [GitHub Release](https://github.com/5qtum/5qtum-releases/releases/tag/v0.1.0-devpreview.1)
- [Release manifest](release-manifest.json) · [Index](INDEX.json) · [Latest pointer](latest.json)

| Platform | Package | State |
|---|---|---|
| macOS ARM64 (Apple Silicon) | `5qtum-0.1.0-devpreview.1-macos-arm64.pkg` | **Available — UNSIGNED / NOT NOTARIZED** |
| Linux x86_64 | `5qtum-0.1.0-devpreview.1-linux-x86_64.tar.gz` | **Available — verified** |
| Linux Debian/Ubuntu x86_64 | `5qtum_0.1.0-devpreview.1_amd64.deb` | **Available — verified** |
| Windows x86_64 | none | **Not available** — no native working build |

The macOS package is a development preview. It is not signed with an Apple Developer ID and has
no notarization ticket. Gatekeeper may reject it. Do not disable Gatekeeper, SIP or other system
protections. The release is a prerelease and is not a commercial or production release.

Linux packages are unsigned as well; integrity is provided by SHA-256 and the package's installed
payload verification. The Linux DEB was tested in a clean Ubuntu 24.04 x86_64 rootfs with real
dependencies; the portable tarball was tested natively. Windows has no installer and no download.

Source deployment: **20261223T105923Z**.

## SHA-256

```text
f3cefe3c6d191bb48bf76cf888ca8efa7215f4c0f29648b39aefbef2fb667a3b  macOS ARM64 .pkg
8a95b88c3c996cf3b3af5707b9ce45a45cce0b38c11b34faa221c0cd0bdbcc67  Linux x86_64 .tar.gz
29bf3f9ab9aecd5b1a8271f195115f9a08c1ed56e931523b99fc23eb5bdabb48  Linux x86_64 .deb
```

The machine-readable list is [SHA256SUMS](SHA256SUMS). See [INSTALL.md](INSTALL.md) for installation
and verification commands, [SECURITY.md](SECURITY.md) for the trust model, and `docs/` for
verification and signing status.

## Install

Use the scripts under `install/`; they download the package from the GitHub Release, verify its
SHA-256, detect the operating system and architecture, check prerequisites and preserve user data.
They do not pipe a remote response into a shell.

```sh
# Linux DEB (Debian/Ubuntu x86_64)
sh install/linux/install.sh --method deb

# Linux portable (no root)
sh install/linux/install.sh --method tar
```

macOS installation of the developer-preview package requires `--accept-unsigned` because the
package is unsigned and not notarized. The script does not bypass Gatekeeper and does not pass
`-allowUntrusted` to `installer`.

```sh
sh install/macos/install.sh --accept-unsigned
```

Windows is not available. `install/windows/install.ps1` intentionally fails closed.

## Repository contents

- `SHA256SUMS`, `release-manifest.json`, `INDEX.json`, `latest.json` — package and release metadata.
- `install/` — installation and uninstallation scripts for supported platforms.
- `docs/` — verification, signing constraints and release process.
- `.github/workflows/validate.yml` — CI validation of manifests, checksums and release assets.
- Package files at the repository root — the same verified files attached to the GitHub Release.

## License

Proprietary. No open-source license is granted by this repository. See [COPYRIGHT.md](COPYRIGHT.md)
and [NOTICE.md](NOTICE.md).
