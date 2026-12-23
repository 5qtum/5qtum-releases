# Security and trust

## Platform status

- **macOS ARM64:** the package is a development preview, **unsigned** and **not notarized**.
  Gatekeeper can reject it. No Apple Developer ID Application/Installer identity or notarization
  ticket is claimed. The installer scripts do not disable Gatekeeper, SIP or other protections and
  do not pass `-allowUntrusted`.
- **Linux x86_64:** packages are unsigned. Integrity is checked by published SHA-256 and the
  installed `postinst` verifies the executable and mandatory metadata. The DEB was tested in a
  clean Ubuntu 24.04 x86_64 rootfs with real dependencies; the portable tarball was tested natively.
- **Windows x86_64:** no installer is published. No Windows binary or Authenticode signature is
  claimed.

## What the scripts do

The install scripts download only the official GitHub Release asset over HTTPS, verify its
SHA-256, check the operating system and architecture, check required commands, and then install.
They never pipe a downloaded script into a shell. They do not modify firewall, SSH, PAM, sudoers,
TLS or other server security configuration.

The macOS package is installed with the normal `installer` tool. Because this release is unsigned,
the installing user must explicitly pass `--accept-unsigned`; that acknowledgement is not a
Gatekeeper bypass. If macOS refuses the package, obtain a signed/notarized release or use an
authorized administrative process.

## Data preservation

Installing or uninstalling the CLI must not remove user databases, backups or directories. The
Linux uninstaller removes only package-managed files and the portable uninstaller removes only its
prefix files. It leaves `$HOME/5qtum-demo` and other user data untouched.

## Reporting

Use the repository's private GitHub Security Advisory channel for vulnerability reports. Do not
include credentials, private keys, production database contents or personal data in issues or
release artifacts.

This repository does not contain source code, private signing keys, production data, credentials
or server configuration.
