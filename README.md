# Blender iOS

An iPad-first effort to bring Blender to iOS using Blender's open-source codebase and a native iPad interface.

> **Unofficial project notice:** This is an independent, community-made attempt to bring Blender to iOS. It is **not an official Blender project, product, or iOS port**, and it is not endorsed by or affiliated with the Blender Foundation or the Blender developers. Blender and its logo remain the property of their respective rights holders.

> **Status: early development.** The app now contains a working SceneKit-based 3D editing prototype. It is not yet running Blender's own engine or supporting Blender project files.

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
- GitHub Actions workflow that builds the iOS Simulator target.

## Build

Open `BlenderIOS.xcodeproj` in Xcode, select the `BlenderIOS` scheme, and build for an iPad simulator.

The GitHub Actions workflow runs the same simulator build on pushes and pull requests.

## Roadmap

| Stage | Work | Status |
|---|---|---|
| 1 | Native iPad app shell and CI build | In progress |
| 2 | Functional SceneKit 3D editor prototype | In progress |
| 3 | Audit Blender platform dependencies and iOS restrictions | Planned |
| 4 | Compile a minimal subset of Blender's core for iOS | Planned |
| 5 | Connect Blender's engine to the app and display a real Blender scene | Planned |
| 6 | Touch navigation, selection, and transform tools | In progress (prototype) |
| 7 | Materials, modifiers, sculpting, animation, and import/export | Planned |
| 8 | Performance, memory, and device compatibility testing | Planned |

## Blender source and licensing

Blender is free and open-source software distributed under the GNU General Public License. This project intends to build on Blender's upstream source rather than recreate its engine. Before distributing a build that includes Blender code or linked components, we must preserve the applicable license notices and comply with the licenses of Blender and every dependency.

Upstream project: https://www.blender.org/

## Important limitations

An iOS port is not a simple recompilation of the desktop app. Platform-specific windowing, input, filesystem access, Python, GPU backends, and third-party libraries need to be audited and adapted. macOS support does not automatically imply iOS support. Features will only be marked complete after they build and are tested on-device.
