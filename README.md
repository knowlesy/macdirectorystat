# MacDirectoryStat

A lightning-fast, native macOS disk usage analyzer built entirely in Swift. Think of it as a sleek, modern, Mac version of WinDirStat!

## Features
- **Two-Pane Layout**: An intuitive Finder-like interface with a hierarchical directory tree on the left and folder contents on the right.
- **High-Performance Scanning**: Leverages Swift Concurrency (`withThrowingTaskGroup`) for true parallel background scanning of your hard drive.
- **Dynamic Updates**: Safely delete files or move them to the Trash directly from the app. Storage sizes update instantly across the entire directory tree without needing to rescan.
- **Multi-Selection**: Use standard macOS keyboard shortcuts (`Cmd+Click`, `Shift+Click`, `Cmd+A`) to select and manage multiple files at once.
- **Theming System**: Includes built-in support for multiple beautiful color palettes, including Catppuccin and Antigravity themes.
- **Privacy First**: Fully local. No files are ever uploaded, read into memory, or transmitted. It simply scans your local filesystem's metadata to help you clear up storage space.

## Installation & Running
1. Clone this repository to your local machine.
2. Open the project in Xcode (macOS 14+ required).
3. OR run the following commands from your terminal:
   ```bash
   swift build
   swift run
   ```

Enjoy your beautifully organized disk space!
