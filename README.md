# Blender iOS

An iPad-first effort to bring Blender to iOS using Blender's open-source codebase and a native iPad interface.

> **Unofficial project notice:** This is an independent, community-made attempt to bring Blender to iOS. It is **not an official Blender project, product, or iOS port**, and it is not endorsed by or affiliated with the Blender Foundation or the Blender developers. Blender and its logo remain the property of their respective rights holders.

> **Status: early development.** The current app is a native SwiftUI shell. It does not yet contain or run Blender's 3D engine.

## Project goals

- Build and validate a native iPad app foundation.
- Port the Blender engine and its required dependencies to iOS.
- Add touch-first viewport navigation and editing controls.
- Support Apple Pencil, hardware keyboards, and pointer input where practical.
- Add project import/export and rendering as the port matures.
- Consider an iPhone-adapted interface after the iPad foundation is stable.

## Current implementation

- SwiftUI iPad app target.
- Initial workspace layout with a viewport area and tool panels.
- GitHub Actions workflow that builds the iOS Simulator target.

## Build

Open `BlenderIOS.xcodeproj` in Xcode, select the `BlenderIOS` scheme, and build for an iPad simulator.

The GitHub Actions workflow runs the same simulator build on pushes and pull requests.

## Roadmap

| Stage | Work | Status |
|---|---|---|
| 1 | Native iPad app shell and CI build | In progress |
| 2 | Audit Blender platform dependencies and iOS restrictions | Planned |
| 3 | Compile a minimal subset of Blender's core for iOS | Planned |
| 4 | Connect the engine to the app and display a real 3D scene | Planned |
| 5 | Touch navigation, selection, and transform tools | Planned |
| 6 | Materials, modifiers, sculpting, animation, and import/export | Planned |
| 7 | Performance, memory, and device compatibility testing | Planned |

## Blender source and licensing

Blender is free and open-source software distributed under the GNU General Public License. This project intends to build on Blender's upstream source rather than recreate its engine. Before distributing a build that includes Blender code or linked components, we must preserve the applicable license notices and comply with the licenses of Blender and every dependency.

Upstream project: https://www.blender.org/

## Important limitations

An iOS port is not a simple recompilation of the desktop app. Platform-specific windowing, input, filesystem access, Python, GPU backends, and third-party libraries need to be audited and adapted. macOS support does not automatically imply iOS support. Features will only be marked complete after they build and are tested on-device.
