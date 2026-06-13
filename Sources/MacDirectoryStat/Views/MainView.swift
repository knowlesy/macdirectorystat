import SwiftUI

struct MainView: View {
    @Environment(ThemeManager.self) private var themeManager
    @State private var rootNode: FileNode?
    @State private var selectedNode: FileNode?
    @State private var isScanning = false
    @State private var currentlyScanningURL: URL?
    
    var body: some View {
        NavigationSplitView {
            DirectoryTreeView(rootNode: rootNode, selectedNode: $selectedNode)
                .navigationSplitViewColumnWidth(min: 250, ideal: 300, max: 400)
                .background(themeManager.surface.ignoresSafeArea())
        } detail: {
            if isScanning {
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(themeManager.accent)
                        .scaleEffect(1.5)
                    
                    Text("Scanning Directory...")
                        .font(.headline)
                        .foregroundColor(themeManager.text)
                    
                    if let currentURL = currentlyScanningURL {
                        Text(currentURL.path)
                            .font(.caption)
                            .foregroundColor(themeManager.subtextSecondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .padding(.horizontal, 40)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(themeManager.background.ignoresSafeArea())
            } else if rootNode == nil {
                VStack {
                    Image(systemName: "folder.magnifyingglass")
                        .font(.system(size: 64))
                        .foregroundColor(themeManager.subtextPrimary)
                    Text("Select a directory to scan")
                        .font(.title2)
                        .foregroundColor(themeManager.text)
                        .padding()
                    Button("Open Directory") {
                        selectDirectory()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(themeManager.accent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(themeManager.background.ignoresSafeArea())
            } else if let selected = selectedNode {
                if selected.isDirectory {
                    FolderDetailView(folder: selected)
                        .background(themeManager.background.ignoresSafeArea())
                } else {
                    VStack {
                        Image(systemName: "doc.fill")
                            .font(.system(size: 64))
                            .foregroundColor(themeManager.subtextPrimary)
                        Text(selected.name)
                            .font(.title2)
                            .foregroundColor(themeManager.text)
                            .padding()
                        Text("File size: \(selected.formattedSize)")
                            .foregroundColor(themeManager.subtextSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(themeManager.background.ignoresSafeArea())
                }
            } else {
                Text("Select an item in the sidebar")
                    .foregroundColor(themeManager.subtextSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(themeManager.background.ignoresSafeArea())
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    selectDirectory()
                } label: {
                    Label("Scan Directory", systemImage: "folder")
                }
            }
            
            ToolbarItem(placement: .automatic) {
                Picker("Theme", selection: Bindable(themeManager).selectedTheme) {
                    ForEach(AppTheme.allCases) { theme in
                        Text("\(theme.emoji) \(theme.displayName)").tag(theme)
                    }
                }
            }
        }
        .onAppear {
            if rootNode == nil && !isScanning {
                scan(url: URL(fileURLWithPath: "/"))
            }
        }
    }
    
    private func selectDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK, let url = panel.url {
            scan(url: url)
        }
    }
    
    private func scan(url: URL) {
        isScanning = true
        rootNode = nil
        selectedNode = nil
        currentlyScanningURL = url
        
        Task {
            let tracker = ProgressTracker { currentUrl in
                DispatchQueue.main.async {
                    self.currentlyScanningURL = currentUrl
                }
            }
            if let result = try? await scanDirectory(url: url, tracker: tracker) {
                await MainActor.run {
                    self.rootNode = result
                    self.isScanning = false
                }
            } else {
                await MainActor.run {
                    self.isScanning = false
                }
            }
        }
    }
}
