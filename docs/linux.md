# Linux package verification

The release includes two x86_64 Linux artifacts:

- `5qtum-0.1.0-devpreview.1-linux-x86_64.tar.gz` — portable, user-level installer.
- `5qtum_0.1.0-devpreview.1_amd64.deb` — Debian/Ubuntu package.

The DEB installs `/usr/bin/5qtum`, documentation under `/usr/share/doc/5qtum` and metadata under
`/usr/share/5qtum`. Its `postinst` verifies mandatory installed files. Ubuntu base images may
exclude `/usr/share/doc`; the verifier treats excluded documentation as optional and still checks
the executable and metadata.

The clean test used Ubuntu 24.04.3 x86_64 base rootfs with apt-installed `libc6`/`libgcc-s1`. It
passed install, encrypted synthetic database creation, SQL operations, update to
`0.1.0-devpreview.2`, uninstall with data preservation, reinstall and query. The test was a clean
chroot userland, not a booted VM/systemd environment.

The portable tarball was tested natively on Ubuntu 26.04.1 x86_64. Both packages are unsigned;
verify SHA-256 before installation.
