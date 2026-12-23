# macOS signing and notarization

The current release is **unsigned and not notarized**. No Apple Developer ID identity or
notarization ticket is claimed. Gatekeeper may reject the package. Do not disable Gatekeeper,
SIP or other macOS protections.

To produce a signed/notarized successor release, the publisher must provide out of band:

- a Developer ID Application certificate;
- a Developer ID Installer certificate;
- an Apple notarization keychain profile.

The owner-run build pipeline in the 5QTUM source repository signs the executable with hardened
runtime, signs the package, submits it with `xcrun notarytool --wait`, staples the ticket and
verifies with `pkgutil --check-signature`, `spctl --assess --type install` and
`xcrun stapler validate`.

The install script in this repository does not and cannot perform signing. Its
`--accept-unsigned` flag only acknowledges the current unsigned state; it does not bypass
Gatekeeper or pass `-allowUntrusted` to `installer`.
