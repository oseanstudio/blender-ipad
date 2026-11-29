# Build and test Blender on iPad

This project follows Blender's official `ios` branch at `a1de44dd54af75a4c8c4a29a5fed2a1334a87446` (5.1.2). It builds an iPad-only ARM64 app with an iPadOS 17.0 deployment target. The project uses UIKit scenes on every supported OS and reads scene geometry through the newer UIKit API on iPadOS 26 and later.

The official 5.1.2 source expects Python 3.13. The pinned iOS library pack currently contains Python 3.11. Use the [device-test branch](https://github.com/oseanstudio/blender-ipad/tree/ipad17-device-test) for the first iPadOS 17 build while the 5.1.2 library build is tracked.

[Implementation plan](PLAN.md) · [Upstream issue and design tracker](UPSTREAM.md)

## Build on an Apple Silicon Mac

Install Xcode with the iOS platform and Metal Toolchain components, CMake, Git LFS, and Python 3. Use Xcode 27 to test the SDK 27 build. Check `xcodebuild -version` and `xcrun --sdk iphoneos --find metal` before configuring.

```sh
GIT_LFS_SKIP_SMUDGE=1 git clone --branch ipad-native https://github.com/oseanstudio/blender-ipad.git
cd blender-ipad
bash build_files/utils/build_ipad.sh
```

The script pulls Blender assets from Blender Projects, checks out both library revisions recorded in Git, and builds the macOS cross tools and iPad app with Xcode. Its output is `../build_ios/package/Blender.app`. The same build is available on GitHub Actions as **Blender iPad device build**. The workflow uploads the build log and, after successful validation, an unsigned IPA.

## First iPadOS 17 test from Windows

Download the IPA from the successful GitHub Actions run. Use AltStore Classic and AltServer for Windows to provision and install the IPA with your Apple Account. Keep the iPad connected for the first install and enable Developer Mode when iPadOS prompts you. Then test the default cube, viewport, object editing, and a save/reopen cycle. This install path needs an on-device test with the full Blender bundle. [AltStore Windows instructions](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows) · [Apple Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)

## Install a development build

1. Run `bash build_files/utils/build_ipad.sh configure` and open `../build_ios/Blender.xcodeproj`.
2. Pair the unlocked iPad in Xcode and enable Developer Mode when prompted. In the `blender` and `zstd_compress` targets, choose your Apple development team. If you need a different app identifier, configure again with `BLENDER_IOS_BUNDLE_IDENTIFIER` set before selecting a team.
3. Select the physical iPad and build **install** to stage runtime resources. Use the packaged app at `../build_ios/package/Blender.app` as the executable for the **install** scheme, or install the signed bundle using Xcode's device tools. Xcode regenerates the project during a new configure, so set the signing team afterwards.
4. Launch the app and record the iPad model, OS build, Xcode version, source SHA, and outcome. Check the default cube and viewport, orbit and edit, save a copy under **On My iPad**, quit, relaunch and reopen. Next check rotation, background and foreground, and available mouse, keyboard, and Pencil input.

The default build script leaves the increased-memory capability off so users can start with ordinary development signing. If your profile supports it, configure with `WITH_IOS_INCREASED_MEMORY_LIMIT=ON` and compare memory behavior on the same iPad. TestFlight is tracked as a separate milestone.

## Prepare an upstream contribution

```sh
git remote add upstream https://projects.blender.org/blender/blender.git
git fetch upstream ios
git log --oneline a1de44dd54af75a4c8c4a29a5fed2a1334a87446..ipad-native
```

Keep platform patches focused. Create a topic branch from the current Blender Projects `ios` tip for iPad-specific changes and cherry-pick the relevant tested commits. Discuss shared UI or input changes with the Blender team before targeting `main`. Report tests and link the associated tracker entry in the Blender Projects pull request. [Blender pull request guide](https://developer.blender.org/docs/handbook/contributing/pull_requests/)
