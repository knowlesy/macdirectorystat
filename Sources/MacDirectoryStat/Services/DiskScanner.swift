import Foundation

actor ProgressTracker {
    private var count = 0
    private var lastUpdate = Date()
    private let progressCallback: @Sendable (URL) -> Void
    
    init(progressCallback: @escaping @Sendable (URL) -> Void) {
        self.progressCallback = progressCallback
    }
    
    func report(url: URL) {
        count += 1
        if count % 50 == 0 {
            let now = Date()
            if now.timeIntervalSince(lastUpdate) > 0.05 {
                lastUpdate = now
                progressCallback(url)
            }
        }
    }
}

func scanDirectory(url: URL, tracker: ProgressTracker) async throws -> FileNode {
    let fileManager = FileManager.default
    let resourceKeys: [URLResourceKey] = [.isDirectoryKey, .fileAllocatedSizeKey]
    
    let isDir = (try? url.resourceValues(forKeys: Set([.isDirectoryKey]))).map { $0.isDirectory ?? false } ?? false
    
    if !isDir {
        let size = try? url.resourceValues(forKeys: Set([.fileAllocatedSizeKey])).fileAllocatedSize
        let finalSize: Int64
        if let size = size {
            finalSize = Int64(size)
        } else {
            let attr = try? fileManager.attributesOfItem(atPath: url.path)
            finalSize = (attr?[.size] as? NSNumber)?.int64Value ?? 0
        }
        return FileNode(url: url, isDirectory: false, size: finalSize)
    }
    
    await tracker.report(url: url)
    
    var children: [FileNode] = []
    var totalSize: Int64 = 0
    
    do {
        let contents = try fileManager.contentsOfDirectory(at: url, includingPropertiesForKeys: resourceKeys, options: [.skipsHiddenFiles])
        
        try await withThrowingTaskGroup(of: FileNode.self) { group in
            for childURL in contents {
                group.addTask {
                    return try await scanDirectory(url: childURL, tracker: tracker)
                }
            }
            
            for try await childNode in group {
                children.append(childNode)
                totalSize += childNode.size
            }
        }
    } catch {
        // Ignored
    }
    
    children.sort { $0.size > $1.size }
    let node = FileNode(url: url, isDirectory: true, size: totalSize, children: children)
    return node
}
