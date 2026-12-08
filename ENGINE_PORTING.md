# Blender Engine Port

## Preferred engine baseline

Use the official Blender repository's `main` development branch rather than the older standalone experimental iOS fork.

The upstream main line merged the iOS port based on Blender 5.1.2 in October 2026. The merged work includes:

- Native iPad interface and Blender-backed UI controls.
- Touch and Apple Pencil interaction.
- Native document pickers connected to Blender's file operators.
- iOS viewport and Metal platform work.
- Separate device and Simulator build configurations.
- Native UI and viewport regression tests.

Useful upstream references:

- [Official Blender source](https://projects.blender.org/blender/blender)
- [iOS port merge](https://projects.blender.org/blender/blender/commit/a32d29f414569e980240b12e66bd272181bd7432)
- [Native iPad UI and file picker work](https://projects.blender.org/blender/blender/commit/8471ec613a)
- [Runtime-only Apple dependency target](https://projects.blender.org/blender/blender/commit/ca405a2146843a699a7790ac1ffd59441e8c99cd)
- [iOS build baseline notes](https://projects.blender.org/blender/blender/commit/f38b6005f8e4c88618c5344cce6fa42001660578)

The earlier `HoloMoto/Blender_for_AppleVisionPro` iOS branch is no longer the preferred baseline. It remains useful historical research, but this project should follow the official upstream source.

## Current app versus the real engine

The current `BlenderIOS` target in this repository is a SwiftUI + SceneKit prototype. It creates simple primitives and stores its own scene format as JSON. It does not load Blender's C/C++ runtime, does not read or write `.blend` files, and does not run Blender's viewport or render engines.

The official upstream repository contains the real iOS implementation. The new workflow in `.github/workflows/blender-upstream-ios-build.yml` attempts to build that app separately and package an unsigned device IPA. It does not yet merge the upstream source into this repository's SwiftUI prototype.

## Build requirements

A real Blender iOS build needs matching versions of the application, runtime libraries, and macOS code generators.

The upstream iOS build notes identify these requirements:

1. macOS with a compatible Xcode/iOS SDK, CMake, and Ninja.
2. The official Blender source tree, its Git submodules, and Git LFS assets.
3. Matching macOS host libraries and Python 3.13 with Cython and Meson.
4. iOS runtime libraries built from the same Blender source baseline.
5. Host tools generated from the same source: `makesdna`, `makesrna`, `datatoc`, `msgfmt`, and `shader_tool`.
6. Separate device and Simulator library/build directories. Both use ARM64, but their binaries are not interchangeable.
7. A valid Apple development identity for installing on a physical iPad.

For an iOS-configured dependency build, upstream provides the `apple_runtime_dependencies` target. The iOS app configuration uses `WITH_APPLE_CROSSPLATFORM=ON`, `APPLE_TARGET_DEVICE=ios`, `LIBDIR` for the rebuilt iOS libraries, and `CROSSCOMPILE_TOOLDIR` for matching host tools. CMake 4 builds may need `CMAKE_POLICY_VERSION_MINIMUM=3.5` for older dependency projects.

The upstream notes also specify Python 3.13, NumPy 2.3, fmt 12, and updated image, geometry, and rendering dependencies. Older precompiled iOS library bundles are not sufficient for this newer source baseline.

## Reproducible build workflow

Run **Blender Upstream iOS Build** from this repository's GitHub Actions page.

The workflow:

1. Clones the official Blender `main` branch from projects.blender.org.
2. Retrieves Git LFS assets and source submodules.
3. Checks for the matching macOS host Python and LLVM libraries.
4. Builds the iOS runtime dependency target.
5. Configures Blender's native iPad app with Xcode.
6. Builds the Blender target and attempts to package an unsigned IPA.
7. Uploads the IPA, app bundle archive, and exact upstream source revision when successful.

This workflow is experimental and has not yet completed a native Blender build in this repository. If it fails, the Actions log is the source of truth for the next fix. Do not mark engine integration complete until the native app builds, installs, launches, opens and saves a real `.blend` file, and is tested on a physical iPad.

## Integration plan

### Phase A — reproduce upstream build

- Run the manual native build workflow.
- Fix dependency, CMake, host-tool, and packaging errors based on actual logs.
- Keep the upstream source revision and dependency state recorded.
- Produce a repeatable unsigned iPad artifact.

### Phase B — replace the prototype runtime

- Bring the upstream Blender app target and required source into this repository, or establish a documented upstream build pipeline as the canonical app.
- Retire the SceneKit prototype once the native engine app is usable.
- Preserve Blender's startup resources and Python/runtime layout.
- Verify real `.blend` document open/save.

### Phase C — iPad validation

- Test touch navigation and Apple Pencil interactions.
- Test hardware keyboard and pointer workflows.
- Validate file provider access and save coordination.
- Measure memory, thermal behavior, and performance on the target A14 iPad.

### Phase D — feature validation

Only mark a Blender feature complete after it works in the native app. Validate modeling, materials, modifiers, sculpting, animation, rendering, file compatibility, and project recovery separately.

## Current limitations

- This repository still builds the SceneKit prototype by default.
- The upstream native Blender build workflow has been added but has not yet been run successfully here.
- No native Blender IPA has been produced by this repository yet.
- The current JSON project format is not compatible with Blender `.blend` files.
- A successful unsigned build is not proof of successful installation or operation on the physical iPad.
- The Blender project and this independent iOS effort are not the same project; preserve upstream attribution and all applicable GPL and dependency license notices.
