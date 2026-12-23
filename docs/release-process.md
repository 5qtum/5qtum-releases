# Release validation and publication

The repository root is the distribution source. Packages at the root are the same verified files
attached to the GitHub Release.

1. Verify package files against `SHA256SUMS`.
2. Run `python3 scripts/validate_distribution.py`.
3. Check that `release-manifest.json`, `INDEX.json` and `latest.json` agree on tag, platform
   statuses and asset URLs.
4. Confirm no Windows asset exists and macOS remains labelled unsigned/not notarized.
5. Commit and push to `main` without force.
6. Push the tag and create the GitHub Release as a prerelease with the packages, manifests and
   documentation attached.
7. Wait for the `release` validation workflow to verify the published assets.
8. Verify the package hashes from the release asset URLs, then update the website.

The `validate` workflow runs on pushes and pull requests against repository files. On a published
release event it downloads the release assets and validates them as well.
