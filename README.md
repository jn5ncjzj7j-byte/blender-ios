# Blender iOS

An iPad-first effort to bring Blender to iOS using Blender's open-source codebase and a native iPad interface.

> **Unofficial project notice:** This is an independent, community-made attempt to bring Blender to iOS. It is **not an official Blender project, product, or iOS port**, and it is not endorsed by or affiliated with the Blender Foundation or the Blender developers. Blender and its logo remain the property of their respective rights holders.

> **Status: early development.** The app contains a working SceneKit-based 3D editing prototype with JSON scene save/open. It is not yet running Blender's own engine and its JSON projects are not `.blend` files.

## Project goals

- Build and validate a native iPad app foundation.
- Port the Blender engine and its required dependencies to iOS.
- Add touch-first viewport navigation and editing controls.
- Support Apple Pencil, hardware keyboards, and pointer input where practical.
- Add project import/export and rendering as the port matures.
- Consider an iPhone-adapted interface after the iPad foundation is stable.

## Current implementation

- SwiftUI iPad app target.
- Interactive 3D viewport with orbit and zoom controls.
- Add cube, sphere, cylinder, and cone primitives.
- Object outliner with selection, duplication, and deletion.
- Basic move, rotate, scale, and reset controls.
- SceneKit-based rendering with lighting and a ground plane.
- Save and reopen the prototype scene as a JSON project, including primitive types and object transforms.
- CI packages both an iPad Simulator app and an unsigned iPad device IPA for testing/re-signing.
- GitHub Actions workflow that builds the iOS Simulator target.

## Build

Open `BlenderIOS.xcodeproj` in Xcode, select the `BlenderIOS` scheme, and build for an iPad simulator or a connected iPad.

The GitHub Actions workflow builds the Simulator target and an unsigned device package. The device IPA is not signed and is not directly installable; it must be re-signed with a valid Apple development identity. Workflow artifacts are available for 14 days.

The upstream Blender source now includes native iOS/iPadOS platform work. The engine build is a separate, large C/C++ task and is not yet integrated into this app target. See [ENGINE_PORTING.md](ENGINE_PORTING.md) for the updated upstream-first plan.

## Roadmap

| Stage | Work | Status |
|---|---|---|
| 1 | Native iPad app shell and CI build | In progress |
| 2 | Functional SceneKit 3D editor prototype, including JSON project save/open | In progress |
| 3 | Audit Blender platform dependencies and iOS restrictions; use the upstream iOS platform implementation | Complete |
| 4 | Reproduce a native Blender iOS arm64 build using upstream source and dependencies | In progress |
| 5 | Connect Blender's engine to the app and display a real Blender scene | Planned |
| 6 | Touch navigation, selection, and transform tools | In progress (prototype) |
| 7 | Materials, modifiers, sculpting, animation, and import/export | Planned |
| 8 | Performance, memory, and device compatibility testing | Planned |

## Project file compatibility

The current `.json` project format stores only this prototype editor's supported primitive objects and transforms. It cannot open or save Blender `.blend` files. Real `.blend` compatibility depends on integrating Blender's actual file-format and runtime code.

## Native Blender engine integration

The official Blender source now contains iOS/iPadOS platform support. This repository is still a separate prototype until the upstream engine is built and integrated. See [ENGINE_PORTING.md](ENGINE_PORTING.md) for the current status and next steps.

## Blender source and licensing

Blender is free and open-source software distributed under the GNU General Public License. This project intends to build on Blender's upstream source rather than recreate its engine. Before distributing a build that includes Blender code or linked components, we must preserve the applicable license notices and comply with the licenses of Blender and every dependency.

Upstream project: https://www.blender.org/

## Important limitations

An iOS port is not a simple recompilation of the desktop app. Platform-specific windowing, input, filesystem access, Python, GPU backends, and third-party libraries need to be audited and adapted. macOS support does not automatically imply iOS support. Features will only be marked complete after they build and are tested on-device.
