# Windows status

**Not available.** No Windows installer, executable, Authenticode signature or release asset is
published.

The x86_64 Windows build fails in `fiveqtum-db` because the native storage layer uses Unix-only
APIs: `std::os::unix`, `rustix::fs`, Unix `pread`, inode/device checks and descriptor-confined
POSIX operations. This is an engine portability workstream, not an installer configuration fix.

A future Windows release requires:

1. A Windows storage backend that preserves confinement, locking and integrity guarantees.
2. A Windows x86_64 build and clean install/update/uninstall/reinstall tests.
3. An Authenticode certificate with RFC 3161 timestamping.
4. Windows Defender validation.

The website lists Windows as not available and has no Windows download button.
