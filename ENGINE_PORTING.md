# Blender Engine Port Research

## Recommended engine baseline

The strongest available starting point found so far is the experimental iOS/iPadOS branch of [HoloMoto/Blender_for_AppleVisionPro](https://github.com/HoloMoto/Blender_for_AppleVisionPro/tree/ios).

- Branch: `ios`
- Inspected revision: `b81cff2af3ba018899d4f6d695a54d4e4e6c0908`
- Last inspected branch update: 2026-08-24
- Project status reported by its maintainer: experimental, intended for device development/testing, not a release build.
- This is an independent porting effort, not an official Blender Foundation iOS release.

This branch contains real Blender source changes rather than a mock UI. The inspected tree includes:

- iOS-specific GHOST system, window, and Metal context implementations.
- UIKit touch, Pencil, keyboard, pointer, and gesture input handling.
- Apple cross-platform CMake configuration for iOS arm64.
- iOS dependency patches and a Blender.app bundle template.
- iOS file-opening registration for `.blend` documents.

The branch is a research baseline, not a dependency we have integrated or verified ourselves. We must preserve its authorship and applicable Blender GPL notices if any of its code is reused.

## Why the current app is not the Blender engine

The current `BlenderIOS` target is a SwiftUI + SceneKit prototype. It creates simple primitives and stores its own scene format as JSON. It does not load Blender's C/C++ runtime, does not read or write `.blend` files, and does not run Blender's viewport or render engines.

The intended direction is to use Blender's native iOS platform layer and keep SwiftUI only for native iPad integration where it makes sense. SceneKit should not be presented as a substitute for Blender's renderer.

## Requirements discovered in the iOS engine branch

The branch's own setup notes require:

1. macOS with Xcode, CMake, and Ninja.
2. Prebuilt dependency libraries in `lib/ios_arm64` and `lib/macos_arm64`; its README estimates roughly 2 GB combined and says they are not included in the source repository.
3. Git LFS/source data files such as startup and preview blend files.
4. macOS host build tools including `makesdna`, `makesrna`, `datatoc`, and `glsl_preprocess`.
5. An iOS device build configured with `APPLE_TARGET_DEVICE=ios`.
6. A valid Apple development signing identity to install on a physical iPad.

The branch's Apple CMake configuration disables or limits some desktop-only features and uses Metal for the Cycles GPU backend. Its platform file also describes an iOS Simulator target, but the branch README specifically documents device builds; simulator support must be verified independently.

## Integration plan

### Phase A — establish a reproducible native Blender build

- Pin the inspected iOS source branch to a known commit.
- Build the macOS host tools.
- Obtain dependency libraries matching that exact Blender revision.
- Configure the iOS arm64 target with the branch's CMake settings.
- Produce an unsigned device app bundle in CI where possible.
- Record every missing library, signing requirement, and unsupported feature.

### Phase B — replace the prototype runtime

- Integrate the native Blender app target and its iOS GHOST/Metal platform code.
- Preserve the upstream Blender startup and resource layout.
- Add document-picker integration for opening and saving real `.blend` files.
- Verify launch, touch input, viewport drawing, and memory use on a physical iPad.

### Phase C — iPad adaptation

- Improve viewport navigation for touch and Apple Pencil.
- Make menus, editors, and property panels usable on an iPad display.
- Test keyboard and pointer workflows.
- Measure performance and memory on the A14 iPad before enabling expensive features.

### Phase D — feature validation

Only mark a Blender feature complete after it works in the native app. Validate file compatibility, modeling, materials, modifiers, animation, rendering, and project recovery separately.

## Current limitations

- No Blender engine source is vendored in this repository yet.
- No matching prebuilt Blender iOS dependency bundle is available here.
- No native Blender build has been produced by this repository's CI.
- The SceneKit JSON prototype remains separate and is not compatible with `.blend` files.
- The iOS port branch may change; always re-check its commit and dependency versions before using it.
