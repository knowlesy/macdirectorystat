import SwiftUI
import AppKit

struct FolderDetailView: View {
    var folder: FileNode
    @Environment(ThemeManager.self) private var themeManager
    @State private var selectedItems = Set<UUID>()
    
    var body: some View {
        VStack(spacing: 0) {
            if let children = folder.children, !children.isEmpty {
                List(selection: $selectedItems) {
                    ForEach(children) { child in
                        HStack {
                            Image(systemName: child.isDirectory ? "folder.fill" : "doc.fill")
                                .foregroundColor(child.isDirectory ? themeManager.accent : themeManager.subtextPrimary)
                            Text(child.name)
                                .foregroundColor(themeManager.text)
                            Spacer()
                            Text(child.formattedSize)
                                .foregroundColor(themeManager.subtextSecondary)
                        }
                        .padding(.vertical, 4)
                        .tag(child.id)
                        .contextMenu {
                            Button(role: .destructive) {
                                let itemsToDelete = selectedItems.contains(child.id) ? 
                                    children.filter { selectedItems.contains($0.id) } : 
                                    [child]
                                deleteItems(itemsToDelete)
                            } label: {
                                let count = selectedItems.contains(child.id) && selectedItems.count > 1 ? selectedItems.count : 1
                                Label(count > 1 ? "Move \(count) Items to Trash" : "Move to Trash", systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                deleteItems([child])
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            .tint(themeManager.error)
                        }
                    }
                }
                .listStyle(.inset)
                .scrollContentBackground(.hidden)
                .onDeleteCommand {
                    let itemsToDelete = children.filter { selectedItems.contains($0.id) }
                    deleteItems(itemsToDelete)
                }
            } else {
                Text("Folder is empty")
                    .foregroundColor(themeManager.subtextSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            // Bottom Storage Panel
            HStack {
                Text("\(folder.children?.count ?? 0) items")
                    .foregroundColor(themeManager.subtextPrimary)
                Spacer()
                Text(volumeStats)
                    .foregroundColor(themeManager.subtextPrimary)
                Spacer()
                Text("Folder Size: \(folder.formattedSize)")
                    .bold()
                    .foregroundColor(themeManager.text)
            }
            .padding()
            .background(themeManager.surfaceAlt)
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(themeManager.subtextSecondary.opacity(0.3)),
                alignment: .top
            )
        }
        .background(
            Button("") {
                if let children = folder.children {
                    selectedItems = Set(children.map { $0.id })
                }
            }
            .keyboardShortcut("a", modifiers: .command)
            .hidden()
        )
        .onChange(of: folder.id) {
            selectedItems.removeAll()
        }
    }
    
    private var volumeStats: String {
        guard let values = try? folder.url.resourceValues(forKeys: [.volumeAvailableCapacityKey, .volumeTotalCapacityKey]),
              let available = values.volumeAvailableCapacity,
              let total = values.volumeTotalCapacity else { return "" }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return "Disk: \(formatter.string(fromByteCount: Int64(available))) free of \(formatter.string(fromByteCount: Int64(total)))"
    }
    
    private func deleteItems(_ items: [FileNode]) {
        guard !items.isEmpty else { return }
        let urls = items.map { $0.url }
        NSWorkspace.shared.recycle(urls) { newURLs, error in
            if error == nil {
                DispatchQueue.main.async {
                    for item in items {
                        folder.removeChild(withId: item.id)
                    }
                    selectedItems.removeAll()
                }
            } else {
                print("Failed to delete items: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
    }
}
