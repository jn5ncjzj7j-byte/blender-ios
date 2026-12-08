import SwiftUI

struct ContentView: View {
    @State private var selectedWorkspace = "Layout"

    private let workspaces = ["Layout", "Modeling", "Sculpting", "Animation"]

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(workspaces, id: \.self) { workspace in
                    Button {
                        selectedWorkspace = workspace
                    } label: {
                        HStack {
                            Text(workspace)
                            Spacer()
                            if selectedWorkspace == workspace {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.tint)
                            }
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
            .navigationTitle("Workspaces")
        } detail: {
            VStack(spacing: 0) {
                HStack {
                    Text("Blender")
                        .font(.headline)
                    Spacer()
                    Text("iPad Preview")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()

                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(uiColor: .secondarySystemBackground))
                    VStack(spacing: 12) {
                        Image(systemName: "cube.transparent")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("3D Viewport")
                            .font(.title3.weight(.semibold))
                        Text("The Blender engine is not connected yet.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                        Text("Engine integration is the next major milestone.")
                            .font(.footnote)
                            .foregroundStyle(.tertiary)
                    }
                    .multilineTextAlignment(.center)
                    .padding()
                }
                .padding(.horizontal)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                HStack {
                    Label("Tool", systemImage: "wrench.and.screwdriver")
                    Spacer()
                    Label("Object", systemImage: "cube")
                    Spacer()
                    Label("Scene", systemImage: "square.3.layers.3d")
                }
                .font(.caption)
                .padding()
                .background(.bar)
            }
            .navigationTitle(selectedWorkspace)
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationSplitViewStyle(.balanced)
    }
}
