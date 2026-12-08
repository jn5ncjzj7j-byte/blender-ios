import SwiftUI
import SceneKit
import UIKit
import Combine
import UniformTypeIdentifiers

struct SceneObjectRecord: Codable {
    var id: UUID
    var name: String
    var primitive: String
    var px: Float
    var py: Float
    var pz: Float
    var rx: Float
    var ry: Float
    var rz: Float
    var sx: Float
    var sy: Float
    var sz: Float
}

struct SceneProjectDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data = Data()) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

final class SceneEditor: ObservableObject {
    let scene = SCNScene()
    @Published var objects: [UUID] = []
    @Published var selectedID: UUID?
    @Published var status = "Ready"

    private var nodes: [UUID: SCNNode] = [:]
    private var kinds: [UUID: Primitive] = [:]

    init() {
        scene.background.contents = UIColor(red: 0.075, green: 0.09, blue: 0.12, alpha: 1)
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(7, 6, 9)
        cameraNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(cameraNode)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 420
        scene.rootNode.addChildNode(ambient)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .omni
        key.light?.intensity = 900
        key.position = SCNVector3(3, 8, 5)
        scene.rootNode.addChildNode(key)

        let floor = SCNFloor()
        floor.reflectivity = 0
        floor.firstMaterial?.diffuse.contents = UIColor(white: 0.13, alpha: 1)
        let floorNode = SCNNode(geometry: floor)
        floorNode.position.y = -1.55
        scene.rootNode.addChildNode(floorNode)

        addObject(.cube)
    }

    enum Primitive: String {
        case cube
        case sphere
        case cylinder
        case cone
    }

    func addObject(_ primitive: Primitive) {
        let geometry: SCNGeometry
        let label: String
        switch primitive {
        case .cube:
            geometry = SCNBox(width: 1.6, height: 1.6, length: 1.6, chamferRadius: 0.04)
            label = "Cube"
        case .sphere:
            geometry = SCNSphere(radius: 0.9)
            label = "Sphere"
        case .cylinder:
            geometry = SCNCylinder(radius: 0.75, height: 1.7)
            label = "Cylinder"
        case .cone:
            geometry = SCNCone(topRadius: 0, bottomRadius: 0.85, height: 1.8)
            label = "Cone"
        }
        geometry.firstMaterial?.diffuse.contents = UIColor(red: 0.25, green: 0.55, blue: 0.95, alpha: 1)
        geometry.firstMaterial?.metalness.contents = 0.12
        geometry.firstMaterial?.roughness.contents = 0.42
        let node = SCNNode(geometry: geometry)
        let id = UUID()
        node.name = label
        node.position = SCNVector3(Float(objects.count % 3) * 0.35, 0, Float(objects.count % 2) * 0.35)
        scene.rootNode.addChildNode(node)
        nodes[id] = node
        kinds[id] = primitive
        objects.append(id)
        selectedID = id
        status = "Added \(label)"
    }

    var selectedNode: SCNNode? {
        selectedID.flatMap { nodes[$0] }
    }

    var selectedName: String {
        selectedNode?.name ?? "Nothing selected"
    }

    func move(_ axis: Int, _ amount: Float) {
        guard let node = selectedNode else { return }
        if axis == 0 { node.position.x += amount }
        if axis == 1 { node.position.y += amount }
        if axis == 2 { node.position.z += amount }
        status = "Moved \(node.name ?? "object")"
        objectWillChange.send()
    }

    func rotate(_ axis: Int, _ degrees: Float) {
        guard let node = selectedNode else { return }
        let radians = degrees * .pi / 180
        if axis == 0 { node.eulerAngles.x += radians }
        if axis == 1 { node.eulerAngles.y += radians }
        if axis == 2 { node.eulerAngles.z += radians }
        status = "Rotated \(node.name ?? "object")"
        objectWillChange.send()
    }

    func scale(_ amount: Float) {
        guard let node = selectedNode else { return }
        node.scale = SCNVector3(node.scale.x + amount, node.scale.y + amount, node.scale.z + amount)
        node.scale = SCNVector3(max(0.1, node.scale.x), max(0.1, node.scale.y), max(0.1, node.scale.z))
        status = "Scaled \(node.name ?? "object")"
        objectWillChange.send()
    }

    func duplicate() {
        guard let node = selectedNode else { return }
        let copy = node.clone()
        let id = UUID()
        copy.position.x += 1
        copy.name = "\(node.name ?? "Object") Copy"
        scene.rootNode.addChildNode(copy)
        nodes[id] = copy
        kinds[id] = kinds[selectedID ?? id] ?? .cube
        objects.append(id)
        selectedID = id
        status = "Duplicated object"
    }

    func deleteSelected() {
        guard let id = selectedID, let node = nodes.removeValue(forKey: id) else { return }
        kinds.removeValue(forKey: id)
        node.removeFromParentNode()
        objects.removeAll { $0 == id }
        selectedID = objects.last
        status = "Object deleted"
    }

    func resetTransforms() {
        guard let node = selectedNode else { return }
        node.position = SCNVector3Zero
        node.eulerAngles = SCNVector3Zero
        node.scale = SCNVector3(1, 1, 1)
        status = "Transforms reset"
    }

    func title(for id: UUID) -> String {
        nodes[id]?.name ?? "Object"
    }

    func exportProject() -> Data {
        let records = objects.compactMap { id -> SceneObjectRecord? in
            guard let node = nodes[id] else { return nil }
            return SceneObjectRecord(id: id, name: node.name ?? "Object", primitive: kinds[id]?.rawValue ?? "cube", px: node.position.x, py: node.position.y, pz: node.position.z, rx: node.eulerAngles.x, ry: node.eulerAngles.y, rz: node.eulerAngles.z, sx: node.scale.x, sy: node.scale.y, sz: node.scale.z)
        }
        return (try? JSONEncoder().encode(records)) ?? Data("[]".utf8)
    }

    func importProject(_ data: Data) throws {
        let records = try JSONDecoder().decode([SceneObjectRecord].self, from: data)
        for node in nodes.values { node.removeFromParentNode() }
        nodes.removeAll()
        kinds.removeAll()
        objects.removeAll()
        selectedID = nil
        for record in records {
            let primitive = Primitive(rawValue: record.primitive) ?? .cube
            let geometry: SCNGeometry
            switch primitive {
            case .cube: geometry = SCNBox(width: 1.6, height: 1.6, length: 1.6, chamferRadius: 0.04)
            case .sphere: geometry = SCNSphere(radius: 0.9)
            case .cylinder: geometry = SCNCylinder(radius: 0.75, height: 1.7)
            case .cone: geometry = SCNCone(topRadius: 0, bottomRadius: 0.85, height: 1.8)
            }
            geometry.firstMaterial?.diffuse.contents = UIColor(red: 0.25, green: 0.55, blue: 0.95, alpha: 1)
            geometry.firstMaterial?.metalness.contents = 0.12
            geometry.firstMaterial?.roughness.contents = 0.42
            let node = SCNNode(geometry: geometry)
            node.name = record.name
            node.position = SCNVector3(record.px, record.py, record.pz)
            node.eulerAngles = SCNVector3(record.rx, record.ry, record.rz)
            node.scale = SCNVector3(record.sx, record.sy, record.sz)
            scene.rootNode.addChildNode(node)
            nodes[record.id] = node
            kinds[record.id] = primitive
            objects.append(record.id)
        }
        selectedID = objects.first
        status = "Opened project - \(objects.count) objects"
        objectWillChange.send()
    }
}

struct ContentView: View {
    @StateObject private var editor = SceneEditor()
    @State private var showingAddMenu = false
    @State private var activePanel = "Object"
    @State private var showingImporter = false
    @State private var showingExporter = false
    @State private var projectDocument = SceneProjectDocument()

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().overlay(Color.white.opacity(0.08))
            HStack(spacing: 8) {
                toolButton("Select", "cursorarrow", selected: activePanel == "Object") { activePanel = "Object" }
                toolButton("Move", "move.3d", selected: activePanel == "Move") { activePanel = "Move" }
                toolButton("Rotate", "rotate.3d", selected: activePanel == "Rotate") { activePanel = "Rotate" }
                toolButton("Scale", "arrow.up.left.and.arrow.down.right", selected: activePanel == "Scale") { activePanel = "Scale" }
                Spacer()
                Menu {
                    Button("Add Cube", systemImage: "cube") { editor.addObject(.cube) }
                    Button("Add Sphere", systemImage: "circle") { editor.addObject(.sphere) }
                    Button("Add Cylinder", systemImage: "cylinder") { editor.addObject(.cylinder) }
                    Button("Add Cone", systemImage: "cone") { editor.addObject(.cone) }
                } label: {
                    Label("Add", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Color.orange, in: Capsule())
                        .foregroundStyle(.black)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(red: 0.10, green: 0.12, blue: 0.15))

            SceneView(scene: editor.scene, options: [.allowsCameraControl, .autoenablesDefaultLighting])
                .background(Color(red: 0.075, green: 0.09, blue: 0.12))
                .overlay(alignment: .topLeading) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("USER PERSPECTIVE")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.65))
                        Text("Drag to orbit · Pinch to zoom")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.45))
                    }
                    .padding(12)
                }
                .overlay(alignment: .bottomLeading) {
                    Text(editor.status)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.75))
                        .padding(10)
                        .background(.black.opacity(0.35), in: Capsule())
                        .padding(12)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            inspector
        }
        .background(Color(red: 0.09, green: 0.105, blue: 0.13))
        .preferredColorScheme(.dark)
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json]) { result in
            do {
                let url = try result.get()
                let didStartAccessing = url.startAccessingSecurityScopedResource()
                defer {
                    if didStartAccessing {
                        url.stopAccessingSecurityScopedResource()
                    }
                }
                let data = try Data(contentsOf: url)
                try editor.importProject(data)
            } catch {
                editor.status = "Open failed: \(error.localizedDescription)"
            }
        }
        .fileExporter(isPresented: $showingExporter, document: projectDocument, contentType: .json, defaultFilename: "Untitled-Scene") { result in
            switch result {
            case .success: editor.status = "Project saved"
            case .failure(let error): editor.status = "Save failed: \(error.localizedDescription)"
            }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "cube.transparent")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text("Blender iOS")
                    .font(.headline)
                Text("3D WORKSPACE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.3)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Menu {
                Button("Open Project", systemImage: "folder") { showingImporter = true }
                Button("Save Project", systemImage: "square.and.arrow.down") {
                    projectDocument = SceneProjectDocument(data: editor.exportProject())
                    showingExporter = true
                }
            } label: {
                Image(systemName: "folder")
                    .font(.title3)
            }
            Button {
                editor.duplicate()
            } label: {
                Image(systemName: "plus.square.on.square")
                    .font(.title3)
            }
            .disabled(editor.selectedNode == nil)
            Button {
                editor.deleteSelected()
            } label: {
                Image(systemName: "trash")
                    .font(.title3)
                    .foregroundStyle(.red)
            }
            .disabled(editor.selectedNode == nil)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(red: 0.10, green: 0.12, blue: 0.15))
    }

    private var inspector: some View {
        VStack(spacing: 10) {
            HStack {
                Text("OUTLINER")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(editor.objects.count) OBJECTS")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(editor.objects, id: \.self) { id in
                        Button {
                            editor.selectedID = id
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "cube")
                                Text(editor.title(for: id))
                            }
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 8)
                            .background(editor.selectedID == id ? Color.orange.opacity(0.22) : Color.white.opacity(0.06), in: Capsule())
                            .overlay(Capsule().stroke(editor.selectedID == id ? Color.orange : Color.white.opacity(0.08), lineWidth: 1))
                            .foregroundStyle(editor.selectedID == id ? .orange : .white.opacity(0.8))
                        }
                    }
                }
            }
            Divider().overlay(Color.white.opacity(0.08))
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("TRANSFORM")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(.secondary)
                    Text(editor.selectedName)
                        .font(.subheadline.weight(.semibold))
                }
                Spacer()
                Button("Reset") { editor.resetTransforms() }
                    .font(.caption.weight(.semibold))
                    .disabled(editor.selectedNode == nil)
            }
            if activePanel == "Move" {
                transformRow("Move", symbol: "move.3d", actions: [("X−", { editor.move(0, -0.25) }), ("X+", { editor.move(0, 0.25) }), ("Y−", { editor.move(1, -0.25) }), ("Y+", { editor.move(1, 0.25) }), ("Z−", { editor.move(2, -0.25) }), ("Z+", { editor.move(2, 0.25) })])
            } else if activePanel == "Rotate" {
                transformRow("Rotate", symbol: "rotate.3d", actions: [("X−", { editor.rotate(0, -15) }), ("X+", { editor.rotate(0, 15) }), ("Y−", { editor.rotate(1, -15) }), ("Y+", { editor.rotate(1, 15) }), ("Z−", { editor.rotate(2, -15) }), ("Z+", { editor.rotate(2, 15) })])
            } else if activePanel == "Scale" {
                transformRow("Scale", symbol: "arrow.up.left.and.arrow.down.right", actions: [("−", { editor.scale(-0.1) }), ("+", { editor.scale(0.1) })])
            } else {
                HStack(spacing: 8) {
                    Label("Orbit", systemImage: "hand.draw")
                    Spacer()
                    Label("Pinch zoom", systemImage: "arrow.up.left.and.arrow.down.right")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.vertical, 8)
            }
        }
        .padding(14)
        .background(Color(red: 0.10, green: 0.12, blue: 0.15))
    }

    private func toolButton(_ title: String, _ symbol: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 16, weight: .medium))
                Text(title).font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(selected ? .orange : .white.opacity(0.7))
            .frame(minWidth: 55)
            .padding(.vertical, 5)
            .background(selected ? Color.orange.opacity(0.12) : Color.clear, in: RoundedRectangle(cornerRadius: 9))
        }
    }

    private func transformRow(_ title: String, symbol: String, actions: [(String, () -> Void)]) -> some View {
        HStack(spacing: 7) {
            ForEach(actions.indices, id: \.self) { index in
                Button(actions[index].0, action: actions[index].1)
                    .font(.caption.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))
                    .disabled(editor.selectedNode == nil)
            }
        }
    }
}
