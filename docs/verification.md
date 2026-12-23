# Release verification

- Product: 5QTUM CLI
- Release: `v0.1.0-devpreview.1` (prerelease)
- Package version: `0.1.0-devpreview.1`
- CLI version: `0.1.0`
- Source deployment: `20261223T105923Z`
- Repository: https://github.com/5qtum/5qtum-releases

## Required package hashes

```text
f3cefe3c6d191bb48bf76cf888ca8efa7215f4c0f29648b39aefbef2fb667a3b  macOS ARM64 .pkg
8a95b88c3c996cf3b3af5707b9ce45a45cce0b38c11b34faa221c0cd0bdbcc67  Linux .tar.gz
29bf3f9ab9aecd5b1a8271f195115f9a08c1ed56e931523b99fc23eb5bdabb48  Linux .deb
```

The files were retrieved from the public deployment 20261223T105923Z and matched these
hashes before being committed or attached to the release.

## Verified

- Linux portable package: native x86_64 install, synthetic encrypted database, SQL operations,
  update, uninstall, data preservation and reinstall.
- Linux DEB: clean Ubuntu 24.04 x86_64 rootfs, apt-installed `libc6`/`libgcc-s1`; install,
  update, uninstall, reinstall and data preservation. The test is a clean chroot userland, not a
  booted VM.
- macOS package payload: package expansion, preinstall/postinstall, CLI, encrypted database and
  payload uninstaller. The package is unsigned; Installer.app system installation and Gatekeeper
  acceptance were not verified.
- Windows: no functional native build; see `docs/windows.md`.

## Not claimed

- macOS signing, notarization or Gatekeeper approval.
- Windows availability.
- Commercial or production support.
