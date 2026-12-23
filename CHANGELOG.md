# Changelog

## v0.1.0-devpreview.1 — 2026-12-23

Developer preview, prerelease.

### Distribution

- Created the official GitHub Release distribution structure for 5QTUM CLI.
- Added install/uninstall scripts for macOS ARM64 and Linux x86_64.
- Added automated validation for manifests, checksums and release assets.
- Published the website download center against GitHub Release assets.

### macOS ARM64

- Rebuilt the Apple Silicon package with post-install payload verification.
- Package remains **unsigned and not notarized**. Gatekeeper may reject it.
- The install script verifies SHA-256, requires explicit unsigned acceptance and does not bypass
  macOS protections.

### Linux x86_64

- Corrected the Debian package paths to `/usr/bin/5qtum`, `/usr/share/doc/5qtum` and
  `/usr/share/5qtum`.
- Added `postinst` verification of mandatory payload.
- Fixed the `postinst` to tolerate Ubuntu base-image exclusion of `/usr/share/doc`.
- Verified DEB install, update, uninstall, data preservation and reinstall in a clean Ubuntu 24.04
  x86_64 rootfs with apt-installed `libc6`/`libgcc-s1`.
- Verified the portable `.tar.gz` natively.

### Windows x86_64

- **Not available.** The native engine is Unix-only and the x86_64 Windows cross-build fails in
  `fiveqtum-db`. No installer artifact, Authenticode signature or release asset is published.

### Package hashes

```text
f3cefe3c6d191bb48bf76cf888ca8efa7215f4c0f29648b39aefbef2fb667a3b  macOS ARM64
8a95b88c3c996cf3b3af5707b9ce45a45cce0b38c11b34faa221c0cd0bdbcc67  Linux portable
29bf3f9ab9aecd5b1a8271f195115f9a08c1ed56e931523b99fc23eb5bdabb48  Linux DEB
```
