import SwiftUI

struct DirectoryTreeView: View {
    let rootNode: FileNode?
    @Binding var selectedNode: FileNode?
    @Environment(ThemeManager.self) private var themeManager
    @State private var showingPropertiesFor: FileNode?
    
    var body: some View {
        if let rootNode = rootNode {
            List(selection: $selectedNode) {
                OutlineGroup([rootNode], children: \.children) { node in
                    HStack {
                        Image(systemName: node.isDirectory ? "folder.fill" : "doc.fill")
                            .foregroundColor(node.isDirectory ? themeManager.accent : themeManager.subtextPrimary)
                        Text(node.name)
                            .foregroundColor(themeManager.text)
                        Spacer()
                        Text(node.formattedSize)
                            .font(.caption)
                            .foregroundColor(themeManager.subtextSecondary)
                    }
                    .tag(node)
                    .contextMenu {
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.writeObjects([node.url as NSURL])
                        } label: {
                            Label(node.isDirectory ? "Copy Folder" : "Copy File", systemImage: "doc.on.clipboard")
                        }
                        
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(node.url.path, forType: .string)
                        } label: {
                            Label("Copy Path", systemImage: "doc.on.doc")
                        }
                        
                        Button {
                            NSWorkspace.shared.activateFileViewerSelecting([node.url])
                        } label: {
                            Label("Reveal in Finder", systemImage: "magnifyingglass")
                        }
                        
                        Button {
                            showingPropertiesFor = node
                        } label: {
                            Label("Properties", systemImage: "info.circle")
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            .alert(item: $showingPropertiesFor) { node in
                Alert(
                    title: Text("Properties: \(node.name)"),
                    message: Text("Path: \(node.url.path)\nSize: \(node.formattedSize)\nType: \(node.isDirectory ? "Folder" : "File")"),
                    dismissButton: .default(Text("OK"))
                )
            }
        } else {
            Text("No data")
                .foregroundColor(themeManager.subtextSecondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
