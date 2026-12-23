#!/usr/bin/env python3
"""Validate the 5QTUM release repository before and after GitHub publication."""
from __future__ import annotations
import hashlib
import json
import pathlib
import re
import shutil
import subprocess
import sys
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
TAG = "v0.1.0-devpreview.1"
VERSION = "0.1.0-devpreview.1"
BASE = f"https://github.com/5qtum/5qtum-releases/releases/download/{TAG}"
RELEASE = f"https://github.com/5qtum/5qtum-releases/releases/tag/{TAG}"
PACKAGES = {
    "5qtum-0.1.0-devpreview.1-macos-arm64.pkg": "f3cefe3c6d191bb48bf76cf888ca8efa7215f4c0f29648b39aefbef2fb667a3b",
    "5qtum-0.1.0-devpreview.1-linux-x86_64.tar.gz": "8a95b88c3c996cf3b3af5707b9ce45a45cce0b38c11b34faa221c0cd0bdbcc67",
    "5qtum_0.1.0-devpreview.1_amd64.deb": "29bf3f9ab9aecd5b1a8271f195115f9a08c1ed56e931523b99fc23eb5bdabb48",
}
REQUIRED = [
    "README.md", "INSTALL.md", "SECURITY.md", "CHANGELOG.md", "NOTICE.md", "COPYRIGHT.md",
    "SHA256SUMS", "release-manifest.json", "INDEX.json", "latest.json",
    "install/macos/install.sh", "install/macos/uninstall.sh",
    "install/linux/install.sh", "install/linux/uninstall.sh",
    "install/windows/README.md", "install/windows/install.ps1",
    "docs/verification.md", "docs/linux.md", "docs/macos-signing.md", "docs/windows.md",
    "docs/release-process.md", ".github/workflows/validate.yml", "scripts/validate_distribution.py",
]
PRIVATE_PATTERNS = [
    r"ghp_[A-Za-z0-9]{30,}", r"github_pat_[A-Za-z0-9_]{20,}",
    r"-----BEGIN [A-Z ]*PRIVATE KEY-----", r"AKIA[0-9A-Z]{16}", r"xox[baprs]-[A-Za-z0-9-]{10,}",
]
SECURITY_BYPASS = [
    "spctl --master-disable", "spctl --global-disable", "csrutil disable",
    "installer -allowUntrusted", "installer --allowUntrusted", "xattr -d com.apple.quarantine",
]

def fail(msg: str) -> None:
    print(f"FAIL: {msg}", file=sys.stderr)
    raise SystemExit(1)

def sha256(path: pathlib.Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()

def check_required() -> None:
    missing = [p for p in REQUIRED if not (ROOT / p).is_file()]
    if missing:
        fail(f"missing required files: {missing}")

def check_sha() -> None:
    lines = (ROOT / "SHA256SUMS").read_text().splitlines()
    seen: dict[str, str] = {}
    for line in lines:
        if not line.strip():
            continue
        if "  " not in line:
            fail(f"malformed SHA256SUMS line: {line!r}")
        digest, name = line.split("  ", 1)
        if not re.fullmatch(r"[0-9a-f]{64}", digest):
            fail(f"invalid digest: {name}")
        if name in seen:
            fail(f"duplicate checksum entry: {name}")
        seen[name] = digest
    if set(seen) != set(PACKAGES):
        fail(f"SHA256SUMS package set mismatch: {sorted(seen)}")
    for name, expected in PACKAGES.items():
        path = ROOT / name
        if not path.is_file():
            fail(f"missing package file: {name}")
        actual = sha256(path)
        if actual != expected or seen[name] != expected:
            fail(f"hash mismatch for {name}: {actual}")
    print("SHA256SUMS: OK")

def load_json(name: str) -> dict[str, Any]:
    try:
        data = json.loads((ROOT / name).read_text())
    except Exception as exc:
        fail(f"invalid JSON {name}: {exc}")
    return data

def check_metadata() -> None:
    manifest = load_json("release-manifest.json")
    index = load_json("INDEX.json")
    latest = load_json("latest.json")
    for label, data in (("manifest", manifest), ("index", index), ("latest", latest)):
        if data.get("tag") != TAG or data.get("package_version") != VERSION:
            fail(f"{label} tag/version mismatch")
        if label == "latest" and data.get("latest") is False:
            fail("unexpected latest flag")
    if manifest.get("release_url") != RELEASE or manifest.get("assets_base_url") != BASE:
        fail("manifest release URL mismatch")
    if latest.get("release_url") != RELEASE or latest.get("assets_base_url") != BASE:
        fail("latest release URL mismatch")
    if manifest.get("prerelease") is not True:
        fail("release must be marked prerelease")
    if manifest.get("release_status") != "PARTIAL":
        fail("expected release_status PARTIAL")
    platforms = {p["platform"]: p for p in manifest.get("platforms", [])}
    if set(platforms) != {"macos-arm64", "linux-x86_64", "windows-x86_64"}:
        fail("manifest platform set mismatch")
    mac = platforms["macos-arm64"]
    if mac.get("status") != "AVAILABLE — UNSIGNED" or mac.get("signature") != "none" or mac.get("notarization") != "none":
        fail("macOS must be labelled unsigned and not notarized")
    linux = platforms["linux-x86_64"]
    if linux.get("status") != "PREVIEW" or len(linux.get("artifacts", [])) != 2:
        fail("linux platform status/artifacts mismatch")
    windows = platforms["windows-x86_64"]
    if windows.get("status") != "NOT YET AVAILABLE" or windows.get("artifacts"):
        fail("Windows must not have an artifact")
    for p in manifest.get("platforms", []):
        for artifact in p.get("artifacts", []):
            if artifact.get("sha256") != PACKAGES.get(artifact.get("file")):
                fail(f"manifest artifact mismatch: {artifact}")
            if artifact.get("url") != f"{BASE}/{artifact['file']}":
                fail(f"manifest asset URL mismatch: {artifact}")
    index_platforms = {p["platform"]: p for p in index.get("platforms", [])}
    if set(index_platforms) != {"macos-arm64", "linux-x86_64", "windows-x86_64"}:
        fail("index platform set mismatch")
    if index_platforms["windows-x86_64"].get("artifacts"):
        fail("index contains Windows artifact")
    for name, digest in PACKAGES.items():
        if not any(a.get("file") == name and a.get("sha256") == digest for p in index_platforms.values() for a in p.get("artifacts", [])):
            fail(f"index missing artifact {name}")
    print("manifest/index/latest: OK")

def check_scripts() -> None:
    for rel in ("install/macos/install.sh", "install/macos/uninstall.sh", "install/linux/install.sh", "install/linux/uninstall.sh"):
        path = ROOT / rel
        text = path.read_text()
        if not path.stat().st_mode & 0o111:
            fail(f"not executable: {rel}")
        proc = subprocess.run(["sh", "-n", str(path)], capture_output=True, text=True)
        if proc.returncode != 0:
            fail(f"shell syntax error in {rel}: {proc.stderr}")
        for pattern in SECURITY_BYPASS:
            if pattern in text:
                fail(f"security bypass pattern {pattern!r} in {rel}")
        if re.search(r"curl[^\n]*\|\s*(?:ba)?sh", text) or re.search(r"wget[^\n]*\|\s*(?:ba)?sh", text):
            fail(f"remote pipe-to-shell pattern in {rel}")
    mac = (ROOT / "install/macos/install.sh").read_text()
    linux = (ROOT / "install/linux/install.sh").read_text()
    if "--accept-unsigned" not in mac:
        fail("macOS script must require explicit unsigned acknowledgement")
    release_prefix = "https://github.com/5qtum/5qtum-releases/releases/download/"
    if release_prefix not in mac or release_prefix not in linux:
        fail("install scripts must use the GitHub Release asset base")
    if TAG not in mac or TAG not in linux:
        fail("install scripts must pin the release tag")
    if "sudo installer -pkg" not in mac:
        fail("macOS installer invocation missing")
    if "apt-get install" not in linux or "tar -xzf" not in linux:
        fail("Linux package installation paths missing")
    print("install scripts: OK")

def check_secret_scan() -> None:
    patterns = [re.compile(p) for p in PRIVATE_PATTERNS]
    suffixes = {".md", ".json", ".sh", ".ps1", ".yml", ".yaml", ".py", ".txt", ""}
    for path in ROOT.rglob("*"):
        if not path.is_file() or ".git" in path.parts:
            continue
        if path.suffix.lower() not in suffixes:
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        for pattern in patterns:
            if pattern.search(text):
                fail(f"secret-like pattern in {path.relative_to(ROOT)}")
    print("secret scan: OK")

def expected_release_assets() -> dict[str, str]:
    assets = {name: name for name in PACKAGES}
    assets.update({n: n for n in ("SHA256SUMS", "release-manifest.json", "INDEX.json", "latest.json", "README.md", "INSTALL.md", "SECURITY.md", "CHANGELOG.md", "NOTICE.md", "COPYRIGHT.md")})
    for name in ("verification.md", "linux.md", "macos-signing.md", "windows.md", "release-process.md"):
        assets[name] = f"docs/{name}"
    return assets

def check_release_assets(directory: pathlib.Path) -> None:
    if not directory.is_dir():
        fail(f"release assets directory missing: {directory}")
    assets = expected_release_assets()
    for name, rel in assets.items():
        path = directory / name
        if not path.is_file():
            fail(f"release asset missing: {name}")
        if sha256(path) != sha256(ROOT / rel):
            fail(f"release asset differs from repository: {name}")
    for path in directory.iterdir():
        low = path.name.lower()
        if path.suffix.lower() in {".msi", ".exe"}:
            fail(f"unexpected Windows installer asset in release: {path.name}")
        if "windows" in low and path.suffix.lower() in {".pkg", ".deb", ".zip", ".msi", ".exe"}:
            fail(f"unexpected Windows package asset in release: {path.name}")
    print("release assets: OK")

def main() -> None:
    check_required()
    check_sha()
    check_metadata()
    check_scripts()
    check_secret_scan()
    if "--release-assets" in sys.argv:
        i = sys.argv.index("--release-assets")
        if i + 1 >= len(sys.argv):
            fail("--release-assets needs a directory")
        check_release_assets(pathlib.Path(sys.argv[i + 1]))
    print("DISTRIBUTION_VALIDATION_OK")

if __name__ == "__main__":
    main()
