# Blender iPad upstream tracker

Reviewed the complete [Apple iPad / iOS issue](https://projects.blender.org/blender/blender/issues/142346), [all 19 comments](https://projects.blender.org/api/v1/repos/blender/blender/issues/142346/comments?limit=50), and its [timeline](https://projects.blender.org/api/v1/repos/blender/blender/issues/142346/timeline?limit=100) on November 29, 2026. Keep these checkboxes open until independently verified on our baseline. Blender's project is on hold. The original timeline includes [SIGGRAPH 2025](https://s2025.siggraph.org/), the [August 18–22 design workshop](https://devtalk.blender.org/t/2025-08-18-ipad-tablet-design-workshop/42014), and a canceled [Blender Conference 2025](https://conference.blender.org/2025/) milestone. TestFlight and App Store dates were left open. The February maintainer reply cites funding and notes that Android work can benefit the port. [January hold notice](https://projects.blender.org/blender/blender/issues/142346#issuecomment-1808180) · [February explanation](https://projects.blender.org/blender/blender/issues/142346#issuecomment-1858283)

## 1. TestFlight baseline

- [ ] Reproduce the iPad CMake/Xcode build and simplify the command-line path. [#142345](https://projects.blender.org/blender/blender/issues/142345) · [official build instructions](https://projects.blender.org/blender/blender/issues/142345#issuecomment-1643375) · [simulator dependencies and build](https://projects.blender.org/blender/blender/pulls/143389) · [host-tools follow-up](https://projects.blender.org/blender/blender/pulls/144022)
- [ ] Audit disabled USD, Audaspace, Hydra, Python zstandard, and Cycles OSL. [#144018](https://projects.blender.org/blender/blender/issues/144018)
- [ ] Integrate with a build bot. Prove the GitHub build separately from upstream build-bot integration.
- [ ] Rebuild and validate the 5.1.2 iOS library pack. The official source requires Python 3.13 and its pinned iOS pack contains Python 3.11. The device-test branch uses the preceding official 5.0-alpha snapshot with its matching library pair.
- [ ] Replace hardcoded 2× UI scaling with validated behavior across sizes and scales.
- [ ] Avoid the save prompt when opening a file on a cold launch.
- [ ] Guard Save when the original location cannot be safely written. Explain why and expose Save As.
- [ ] Expose Downloads and check user-granted access to document-provider folders.

## 2. iPad as a laptop

- [ ] Implement the editor dock and ensure workspace templates respect the iPad Pro default. [Design #144813](https://projects.blender.org/blender/blender/issues/144813) · [experiment !144945](https://projects.blender.org/blender/blender/pulls/144945)
- [ ] Open temporary editors as maximized areas.
- [ ] Restore hardware keyboard shortcuts. [!145484](https://projects.blender.org/blender/blender/pulls/145484)
- [ ] Validate regular trackpad events and mouse input.
- [ ] Ensure the Info Editor opened by an error can be exited.
- [ ] Provide discoverable ways to confirm and cancel Knife.

## 3. Pencil and touch

- [ ] Keep tap-dragging value sliders from triggering the on-screen keyboard. [#144152](https://projects.blender.org/blender/blender/issues/144152)
- [ ] Add useful feedback while editing multiple fields such as XYZ.
- [ ] Timebox momentum scrolling and bounce across editors.
- [ ] Deliver touch events and verify the gesture map. [#142344](https://projects.blender.org/blender/blender/issues/142344)
- [ ] Select tools on the first finger tap.
- [ ] Retain the starting header's scroll routing when dragging outside it.
- [ ] Support one-finger scrolling in 2D editors without expanding every panel.
- [ ] Accept locale decimal separators in numeric input, verify full preselection, and reproduce the UIKit overlay/event glitch. The issue's description of the glitch ends mid-sentence.
- [ ] Correct initial Pencil pressure and misplaced stroke starts. [#144151](https://projects.blender.org/blender/blender/issues/144151) · [#144153](https://projects.blender.org/blender/blender/issues/144153)
- [ ] Verify tablet defaults for neighboring-menu behavior. [!144838](https://projects.blender.org/blender/blender/pulls/144838)

## 4. Native integration

- [ ] Use native menus and support background processing, drag and drop, and copy/paste including images from the framebuffer. [Clipboard !145702](https://projects.blender.org/blender/blender/pulls/145702)
- [ ] Validate Files, security-scoped access, iCloud, and AirDrop with sandbox and lifecycle tests.

## 5. iPad mini

- [ ] Add a tablet workspace mode and prototype from a bare viewport.
- [ ] Build up the navigation and controls incrementally. Test portrait with touch as the primary input.

## Technical and shared Blender work

- [ ] Verify the Extensions Platform. [#143045](https://projects.blender.org/blender/blender/issues/143045)
- [ ] Track invalid viewport coordinates on menu open and UIKit constraint warnings from toolbars and keyboards.
- [ ] Reproduce the Cycles Classroom GPU argument-size mismatch (28 versus 32 bytes), the intermittent invalid UIView with CPU rendering, and slow node dragging after loading a complex asset.
- [ ] Migrate to UIKit scenes and validate launch, external documents, and resizing on the minimum OS and SDK 27. [TN3187](https://developer.apple.com/documentation/technotes/tn3187-migrating-to-the-uikit-scene-based-life-cycle) · [legacy open-URL API](https://developer.apple.com/documentation/uikit/uiapplicationdelegate/application(_:open:options:)?language=objc)
- [ ] Follow the editor dock work, keep the shader compilation message visible with overlays, and improve Join Areas drop behavior through the center of a target editor.
- [ ] Keep the Blender logo menu visible when the other top-bar menus collapse. Add and verify the tablet preference to keep menus open when the pointer leaves.
- [ ] Make Alt snap to an axis during trackpad orbit. Bring Cycles vector packing to `main`.

Upstream marks Pencil double-tap context menu, HDR support, and gesture disambiguation complete. Regress these locally, including material dragging in Cube Diorama. [Pencil !144102](https://projects.blender.org/blender/blender/pulls/144102) · [HDR !144609](https://projects.blender.org/blender/blender/pulls/144609)

The timeline also links the [initial iOS build commit](https://projects.blender.org/blender/blender/commit/dff9c1c75ac4373eb633609fd3e784ec5bc79fe7), [OpenSubdiv #143445](https://projects.blender.org/blender/blender/issues/143445), and CMake discussion about [viewport refresh](https://projects.blender.org/blender/blender/issues/142345#issuecomment-1646359) and [input](https://projects.blender.org/blender/blender/issues/142345#issuecomment-1770243). The pinned official branch incorporates the [5.1.2 update](https://projects.blender.org/blender/blender/pulls/161073). The open [5.4 iOS proposal](https://projects.blender.org/blender/blender/pulls/166755) is a reference for overlapping platform work.

## Design and primary links

- [Beyond Mouse & Keyboard](https://code.blender.org/2025/07/beyond-mouse-keyboard/) prioritizes object manipulation and sculpting, followed by Grease Pencil and [Story Tools #135058](https://projects.blender.org/blender/blender/issues/135058). Track one main workspace with temporary floating panels, wheel modifiers and Quick Favorites, icon tabs, and access to the Outliner/Properties for kit-bashing. For sculpting, track collapsed menus, a shortcut overlay, a floating tool panel, and mode controls in the sidebar. Consider the desktop-reusable Quick Favorites editor and sidebar support alongside tablet events, regions, wheel controls, and a touchable status bar. [App templates](https://docs.blender.org/manual/en/latest/advanced/app_templates.html) · [Interface guidelines](https://developer.blender.org/docs/features/interface/human_interface_guidelines/paradigms/#non-overlapping)
- [iOS branch](https://projects.blender.org/blender/blender/src/branch/ios/) · [Official GitHub mirror](https://github.com/blender/blender/tree/ios) · [Blender development chat #ios-tablet](https://chat.blender.org/#/room/#ios-tablet:blender.org) · [Blender and tablets discussion](https://devtalk.blender.org/t/blender-and-tablets/41558) · [Development Fund](https://fund.blender.org/?utm_campaign=multitouch&utm_source=code.blender.org)
- [Prototype photo](https://code.blender.org/wp-content/uploads/2026/04/telegram-cloud-photo-size-4-6039607763987975044-y.jpg) · [Kit-bashing video](https://code.blender.org/wp-content/uploads/2025/07/v3.webm) · [Sculpting video](https://code.blender.org/wp-content/uploads/2025/04/blender_tablet.webm) · [Interactive Penpot](https://design.penpot.app/#/view?file-id=1379938b-a15b-8002-8005-fa3ce91867ad&page-id=b32dfc23-737c-8054-8006-088498bce3ca&section=interactions&index=0&share-id=9f31952d-2d54-8169-8006-09cd3145a0f1)
- [Tablet mockup PR !139190](https://projects.blender.org/blender/blender/pulls/139190) · [Screenshot](https://projects.blender.org/attachments/ffa444fb-ee87-4d55-b2a7-a2410d2bc21a) · [Recording](https://projects.blender.org/attachments/92a9cfbd-574f-4d33-ad33-28f5b36fe614) · [Past desktop build job](https://builder.blender.org/download/patch/PR139190)

The blog photo and both WebM videos, the mockup PR screenshot and MP4, the public Penpot design data, and the workshop thread returned their expected content. The chat link identifies the coordination room. Room history requires separate access.

[Official stable downloads](https://www.blender.org/download/) and [daily builds](https://builder.blender.org/download/daily/) list macOS Apple Silicon and Windows ARM64 builds. The device build uses the pinned source and the pinned [iOS libraries](https://projects.blender.org/blender/lib-ios_arm64). [nxnative](https://github.com/seedds/nxnative) gives examples of separating unsigned packaging from signing and recording device-specific failures. Blender can use its own compiled UIKit and Metal integrations.
