#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later

set -euo pipefail

fail() {
  echo "$*" >&2
  exit 1
}

if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  fail "An Apple Silicon Mac with Xcode is required for the iPad device build."
fi

source_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$source_dir"
build_dir="$source_dir/../build_ios"
bundle_identifier="${BLENDER_IOS_BUNDLE_IDENTIFIER:-studio.osean.blender.ipad}"

case "${1:-build}" in
  configure|build|compile) action="${1:-build}" ;;
  *) fail "Usage: bash build_files/utils/build_ipad.sh [configure|build|compile]" ;;
esac

command -v cmake >/dev/null || fail "Install CMake and add it to PATH."
git lfs version
xcodebuild -version
sdk_version="$(xcrun --sdk iphoneos --show-sdk-version)"
echo "iPhoneOS SDK $sdk_version"
[[ "${sdk_version%%.*}" -ge 26 ]] || fail "Use Xcode with the iPhoneOS 26 SDK or later."
xcrun --sdk iphoneos --find metal
df -h "$source_dir"
git log -1 --format='Blender source %H'

for library in lib/ios_arm64 lib/macos_arm64; do
  GIT_LFS_SKIP_SMUDGE=1 git submodule update --init --checkout --depth=1 -- "$library"
  [[ "$(git -C "$library" rev-parse HEAD)" == "$(git rev-parse "HEAD:$library")" ]] ||
    fail "$library is at a different revision from the source gitlink."
done
git submodule status -- lib/ios_arm64 lib/macos_arm64

python_version="$(sed -nE 's/^set\(PYTHON_VERSION ([0-9]+\.[0-9]+)\..*/\1/p' \
  build_files/build_environment/cmake/versions.cmake)"
[[ -n "$python_version" ]] || fail "Could not determine Blender's Python version."
[[ -f "lib/ios_arm64/python/lib/libpython$python_version.a" ]] ||
  fail "The pinned iOS library pack does not contain Python $python_version."
[[ -f "lib/macos_arm64/python/bin/python$python_version" ]] ||
  fail "The pinned macOS library pack does not contain the Python $python_version build tool."

upstream_url="https://projects.blender.org/blender/blender.git"
git -c remote.blender-assets.url="$upstream_url" lfs pull blender-assets --exclude='tests/**'
[[ "$(wc -c < release/datafiles/startup.blend)" -gt 1024 ]] ||
  fail "Blender's startup.blend is still a Git LFS pointer."
for library in lib/macos_arm64 lib/ios_arm64; do
  git -C "$library" lfs pull origin
done

sign_install=OFF
if [[ "$action" != configure ]]; then
  sign_install=ON
fi
# Blender's pinned iOS library pack contains a macOS NumPy build.
cmake -S "$source_dir" -B "$build_dir" -G Xcode \
  -DAPPLE_TARGET_DEVICE=ios \
  -DCMAKE_BUILD_TYPE=Release \
  -DWITH_GTESTS=OFF \
  -DWITH_PYTHON_INSTALL_NUMPY=OFF \
  -DCMAKE_INSTALL_PREFIX="$build_dir/package" \
  -DBLENDER_IOS_BUNDLE_IDENTIFIER="$bundle_identifier" \
  -DBLENDER_IOS_SKIP_INSTALL_SIGNING="$sign_install" \
  -DWITH_IOS_INCREASED_MEMORY_LIMIT="${WITH_IOS_INCREASED_MEMORY_LIMIT:-OFF}"

project="$build_dir/Blender.xcodeproj"
if [[ "$action" == configure ]]; then
  echo "Open $project in Xcode to sign and run the iPad app."
  exit 0
fi

# The install target builds the macOS cross tools, the iPad executable and its runtime assets.
xcodebuild -project "$project" -target install -configuration Release -sdk iphoneos \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO

app="$build_dir/package/Blender.app"
if [[ "$action" == build ]]; then
  python3 build_files/utils/verify_ipad_bundle.py "$app" "$bundle_identifier"
fi
echo "Unsigned iPad build: $app"
