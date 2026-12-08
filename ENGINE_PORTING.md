# Blender Engine Port Research

## Updated direction: use Blender's upstream iOS port

The iOS/iPadOS platform work that this project originally planned to borrow from the experimental [HoloMoto fork](https://github.com/HoloMoto/Blender_for_AppleVisionPro/tree/ios) has since been merged into Blender's own source tree. The upstream Blender repository now contains Apple cross-platform build support, including an iOS target selected with `APPLE_TARGET_DEVICE=ios`.

Useful upstream references:

- [Official Blender source](https://projects.blender.org/blender/blender)
- [Upstream iOS CMake configuration](https://projects.blender.org/blender/blender/src/branch/ios/CMakeLists.txt)
- [Blender build handbook](https://developer.blender.org/docs/handbook/building_blender/)
- [Blender macOS build setup](https://developer.blender.org/docs/handbook/building_blender/mac/)

This is a significant improvement over maintaining a separate experimental fork. New work should track the upstream Blender repository and its matching dependency build scripts. The HoloMoto branch remains useful historical research, but it is no longer the preferred engine baseline.

## What upstream support establishes

The upstream source contains real Blender platform work, not a mock UI:

- Apple cross-platform CMake configuration for iOS.
- iOS platform support in Blender's source tree.
- A separate `ios-simulator` target is also present in the platform build history, with separate simulator dependencies.
- Native Blender app and UI work for Apple touch devices.

The CMake configuration identifies `ios` and `ios-simulator` as Apple cross-compilation targets. Device and simulator dependencies are not interchangeable.

## Current app versus the real engine

The current `BlenderIOS` target is still a SwiftUI + SceneKit prototype. It creates simple primitives and stores its own scene format as JSON. It does not load Blender's C/C++ runtime, does not read or write Blender `.blend` files, and does not run Blender's viewport or render engines.

The goal is now to bring the upstream Blender iOS app/build into this repository in a reproducible way, then adapt and validate it for the target iPad. We should not pretend that the existing SceneKit screen is already Blender.

## Build requirements and constraints

A real Blender build is a large native C/C++ build, not a small Swift app build. The official build process uses CMake and Blender's dependency setup. For Apple targets it additionally requires:

1. macOS with a compatible Xcode/iOS SDK toolchain.
2. The official Blender source tree and matching external dependencies.
3. Git LFS and Blender's dependency/build scripts.
4. iOS arm64 dependency libraries built for the device target.
5. A signing identity to install a build on a physical iPad.

The iOS Simulator requires its own dependency set and must be built separately. A simulator artifact cannot be installed on a physical iPad.

The iPad hardware in the target test setup is an A14 device. Memory and thermal limits need to be measured before enabling heavy workloads such as Cycles rendering, large scenes, or high-resolution textures.

## Integration plan

### Phase A — upstream build reproduction

- Track the official Blender source instead of the old experimental fork.
- Reproduce the upstream iOS dependency and CMake build on macOS CI.
- Pin the Blender source revision and dependency state for reproducibility.
- Capture complete logs and preserve the exact build configuration.

### Phase B — replace the prototype runtime

- Integrate the native Blender app target and its upstream iOS platform code.
- Preserve Blender's startup resources and Python/runtime layout.
- Open and save actual `.blend` documents.
- Verify launch, touch input, viewport drawing, and memory use on a physical iPad.

### Phase C — iPad adaptation

- Improve viewport navigation for touch and Apple Pencil.
- Make editors, menus, and property panels usable on an iPad display.
- Test keyboard and pointer workflows.
- Measure performance and memory on the A14 iPad before enabling expensive features.

### Phase D — feature validation

Only mark a Blender feature complete after it works in the native app. Validate file compatibility, modeling, materials, modifiers, animation, rendering, and project recovery separately.

## Current limitations

- The upstream iOS platform code has not yet been integrated into this repository's app target.
- No native Blender build has yet been produced by this repository's CI.
- The SceneKit JSON prototype remains separate and is not compatible with `.blend` files.
- A successful unsigned build is not proof of successful installation or operation on the user's iPad.
