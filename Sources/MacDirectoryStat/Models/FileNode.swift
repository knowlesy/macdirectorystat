import Foundation

@Observable
final class FileNode: Identifiable, Hashable, Equatable, @unchecked Sendable {
    static func == (lhs: FileNode, rhs: FileNode) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    let id: UUID
    let url: URL
    let isDirectory: Bool
    var children: [FileNode]?
    var size: Int64
    weak var parent: FileNode?
    
    init(url: URL, isDirectory: Bool, size: Int64 = 0, children: [FileNode]? = nil, parent: FileNode? = nil) {
        self.id = UUID()
        self.url = url
        self.isDirectory = isDirectory
        self.size = size
        self.children = children
        self.parent = parent
        
        self.children?.forEach { $0.parent = self }
    }
    
    var name: String {
        url.lastPathComponent
    }
    
    var formattedSize: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useBytes, .useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }
    
    func removeChild(withId childId: UUID) {
        if let index = children?.firstIndex(where: { $0.id == childId }) {
            let child = children![index]
            children?.remove(at: index)
            reduceSize(by: child.size)
        }
    }
    
    private func reduceSize(by amount: Int64) {
        size -= amount
        parent?.reduceSize(by: amount)
    }
}
