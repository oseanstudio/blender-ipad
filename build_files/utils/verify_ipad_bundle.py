# SPDX-License-Identifier: GPL-2.0-or-later

import plistlib
import re
import subprocess
import sys
from pathlib import Path


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def verify_signable_file(path):
    require(path.suffix.lower() not in {".o", ".obj", ".a"}, f"Build-only file in app: {path}")
    with path.open("rb") as file:
        header = file.read(16)
    require(not header.startswith((b"!<arch>\n", b"!<thin>\n")), f"Static archive in app: {path}")

    magic = header[:4]
    if magic in {b"\xcf\xfa\xed\xfe", b"\xce\xfa\xed\xfe", b"\xfe\xed\xfa\xcf", b"\xfe\xed\xfa\xce"}:
        byte_order = "little" if magic[0] in {0xCE, 0xCF} else "big"
        file_type = int.from_bytes(header[12:16], byte_order)
        # Mach-O executables, dynamic libraries and loadable bundles can be signed.
        require(file_type in {2, 6, 8}, f"Unsupported Mach-O file type {file_type} in app: {path}")


def verify_device_binary(path, *, main_executable=False):
    archs = subprocess.check_output(["xcrun", "lipo", "-archs", str(path)], text=True)
    require(archs.split() == ["arm64"], f"{path} must have exactly one ARM64 slice")
    build = subprocess.check_output(["xcrun", "vtool", "-show-build", str(path)], text=True)
    platform = re.search(r"^\s*platform\s+(\S+)", build, re.MULTILINE)
    require(platform and platform[1].upper() == "IOS", f"{path} must target iPhoneOS")
    minimum = re.search(r"^\s*minos\s+([0-9.]+)", build, re.MULTILINE)
    require(minimum is not None, f"{path} is missing its deployment version")
    version = tuple(int(part) for part in minimum[1].split("."))
    version = (version + (0, 0))[:3]
    if main_executable:
        require(version == (17, 0, 0), f"{path} must use an iPadOS 17.0 deployment target")
    else:
        require(version <= (17, 0, 0), f"{path} requires a later OS than iPadOS 17.0")


def main(app, bundle_identifier):
    with (app / "Info.plist").open("rb") as file:
        info = plistlib.load(file)
    require(info.get("CFBundleIdentifier") == bundle_identifier, "Unexpected bundle identifier")
    require(info.get("MinimumOSVersion") == "17.0", "Expected MinimumOSVersion 17.0")
    require(info.get("UIDeviceFamily") == [2], "Expected iPad-only device family")
    manifest = info.get("UIApplicationSceneManifest", {})
    roles = manifest.get("UISceneConfigurations", {})
    configurations = roles.get("UIWindowSceneSessionRoleApplication", [])
    require(
        len(configurations) == 1 and configurations[0].get("UISceneDelegateClassName") == "IOSSceneDelegate",
        "Missing Blender window scene configuration",
    )
    launch = info.get("UILaunchStoryboardName")
    require(launch and any(app.rglob(f"{launch}.storyboardc")), "Missing compiled launch storyboard")
    require(any((app / "Assets").glob("*/scripts/startup")), "Missing Blender startup scripts")
    require(any((app / "Assets").glob("*/python/lib/python*/encodings")), "Missing Python standard library")
    libraries = []
    for path in app.rglob("*"):
        if path.is_symlink() or not path.is_file():
            continue
        verify_signable_file(path)
        if path.suffix in {".dylib", ".so"}:
            libraries.append(path)
    require(libraries, "Missing bundled runtime libraries")
    verify_device_binary(app / info["CFBundleExecutable"], main_executable=True)
    for library in sorted(libraries):
        verify_device_binary(library)
    print(f"Verified iPadOS 17.0 ARM64 app and {len(libraries)} bundled libraries")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(f"Usage: {sys.argv[0]} APP_PATH BUNDLE_IDENTIFIER")
    main(Path(sys.argv[1]), sys.argv[2])
