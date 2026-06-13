import SwiftUI

@main
struct MacDirectoryStatApp: App {
    @State private var themeManager = ThemeManager()
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .environment(themeManager)
                .preferredColorScheme(themeManager.selectedTheme == .latte ? .light : .dark)
        }
        .windowStyle(.titleBar)
    }
}
