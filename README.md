# Blender iOS

An iPad-first effort to bring Blender to iOS using Blender's open-source codebase and a native iPad interface.

> **Unofficial project notice:** This is an independent, community-made attempt to bring Blender to iOS. It is **not an official Blender project, product, or iOS port**, and it is not endorsed by or affiliated with the Blender Foundation or the Blender developers. Blender and its logo remain the property of their respective rights holders.

> **Status: early development.** This repository still contains a working SceneKit-based 3D editing prototype with JSON scene save/open. It is not yet running Blender's engine. The official Blender source now includes an iOS port and native iPad interface; this repository is preparing a reproducible build of that upstream app.

## Project goals

- Build and validate a native iPad app foundation.
- Build Blender's actual engine and iOS app from the official upstream source.
- Replace the SceneKit prototype with the real Blender viewport and runtime.
- Support real `.blend` documents through Blender's file operators.
- Adapt touch, Apple Pencil, hardware keyboard, and pointer workflows for iPad.
- Measure memory, performance, and stability on supported iPad hardware.

## Current implementation

- SwiftUI iPad prototype target.
- Interactive SceneKit 3D viewport with orbit and zoom controls.
- Add cube, sphere, cylinder, and cone primitives.
- Object outliner with selection, duplication, and deletion.
- Basic move, rotate, scale, and reset controls.
- Save and reopen the prototype scene as a JSON project.
- CI packages both an iPad Simulator app and an unsigned iPad device IPA for testing/re-signing.
- Manual GitHub Actions workflow that checks out the official Blender source, builds its iOS runtime dependencies, configures the native iPad app, and attempts to package an unsigned IPA.

## Build

Open `BlenderIOS.xcodeproj` in Xcode to build the current SceneKit prototype.

The GitHub Actions workflow builds the prototype for Simulator and device. The device IPA is unsigned and must be re-signed before installing on a physical iPad. The native Blender workflow has not yet completed a Blender engine build. Its latest run passed tool installation and dependency configuration, but failed because the selected upstream `main` revision did not define the `apple_runtime_dependencies` target required by the iOS build baseline. The workflow now pins the known iOS-enabled Blender source revision `a32d29f414569e980240b12e66bd272181bd7432` by default, fetches refs in a way that supports both branches and commit hashes, and checks for the required target before configuring dependencies. The earlier TIFF HTTPS and missing build-tool issues are also addressed. The new run must verify this baseline before any native build success can be claimed.

To attempt a build of the real Blender app, open the repository's Actions tab and run **Blender Upstream iOS Build**. By default it checks out the known iOS-enabled upstream baseline commit `a32d29f414569e980240b12e66bd272181bd7432`; a branch, tag, or commit can be supplied through `upstream_ref`. It prepares host/runtime dependencies and attempts a native iPad build. This is a large experimental build and may take several hours or fail if upstream build requirements change. The workflow records the exact Blender source revision used and uploads an unsigned IPA only if packaging succeeds.

## Roadmap

| Stage | Work | Status |
|---|---|---|
| 1 | Native iPad prototype and CI build | Complete |
| 2 | SceneKit 3D editor prototype and JSON project save/open | Complete (prototype only) |
| 3 | Identify and audit Blender's upstream iOS implementation | Complete |
| 4 | Reproduce a native Blender iOS arm64 build from upstream source | In progress |
| 5 | Replace the SceneKit prototype with Blender's actual runtime | Planned |
| 6 | Validate real `.blend` open/save and recovery | Planned |
| 7 | iPad touch, Pencil, keyboard, and pointer validation | Planned |
| 8 | A14 performance, memory, and stability testing | Planned |

## Project file compatibility

The current SceneKit prototype's `.json` format stores only its supported primitive objects and transforms. It cannot open or save Blender `.blend` files. Real `.blend` support requires the upstream Blender runtime, which the new native build workflow is intended to prepare.

## Native Blender engine integration

The official Blender repository has merged the iOS port and native iPad interface into its main development line. The upstream work includes Blender-backed native controls, Pencil/touch interaction, and native document pickers. This project remains separate and unofficial; the upstream engine has not yet been built and integrated into this repository's app target.

See [ENGINE_PORTING.md](ENGINE_PORTING.md) for the build baseline, dependencies, and integration plan.

## Blender source and licensing

Blender is free and open-source software distributed under the GNU General Public License. Any build that includes Blender code or linked components must preserve applicable license notices and comply with the licenses of Blender and every dependency.

Upstream project: https://projects.blender.org/blender/blender

## Important limitations

A native iOS build requires matching iOS runtime libraries and macOS host tools, not just the SwiftUI project. Device and Simulator libraries are separate and cannot be interchanged. A successful CI build is not proof of successful installation or operation on a physical iPad. Features will only be marked complete after they build and are tested on-device.
