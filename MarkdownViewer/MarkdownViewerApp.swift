//
//  MarkdownViewerApp.swift
//  MarkdownViewer
//
//  Created by Pratt, Jeffrey on 2/6/26.
//

import SwiftUI

@main
struct MarkdownViewerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open…") {
                    NSApp.sendAction(#selector(MarkdownCommands.openDocument), to: nil, from: nil)
                }
                .keyboardShortcut("o", modifiers: .command)
            }
            
            CommandGroup(after: .importExport) {
                Button("Close Document") {
                    NSApp.sendAction(#selector(MarkdownCommands.closeDocument), to: nil, from: nil)
                }
                .keyboardShortcut("w", modifiers: [.command, .shift])
                .disabled(NSApp.keyWindow?.contentView?.subviews.isEmpty ?? true)
            }
        }
    }
}

@objc protocol MarkdownCommands {
    func openDocument()
    func closeDocument()
}

