//
//  ContentView.swift
//  MarkdownViewer
//
//  Created by Pratt, Jeffrey on 2/6/26.
//

import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct ContentView: View {
    @State private var markdownText: String = ""
    @State private var isImporting = false
    @State private var currentFileURL: URL?
    
    var body: some View {
        Group {
            if markdownText.isEmpty {
                ContentUnavailableView {
                    Label("No Markdown File Loaded", systemImage: "doc.text")
                } description: {
                    Text("Choose File > Open to select a Markdown file")
                } actions: {
                    Button("Open File…") {
                        isImporting = true
                    }
                }
            } else {
                MarkdownWebView(markdownText: markdownText)
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigation) {
                if let url = currentFileURL {
                    Button {
                        isImporting = true
                    } label: {
                        Label("Open Different File", systemImage: "doc")
                    }
                    .help("Open a different Markdown file")
                }
            }
            
            ToolbarItem(placement: .primaryAction) {
                if !markdownText.isEmpty {
                    Button {
                        closeDocument()
                    } label: {
                        Label("Close Document", systemImage: "xmark.circle")
                    }
                    .help("Close the current document")
                }
            }
        }
        .fileImporter(
            isPresented: $isImporting,
            allowedContentTypes: [.plainText],
            allowsMultipleSelection: false
        ) { result in
            handleFileImport(result: result)
        }
        .onOpenURL { url in
            loadFile(from: url)
        }
        .background(CommandHandler(isImporting: $isImporting, closeAction: closeDocument))
        .frame(minWidth: 600, minHeight: 400)
    }
    
    private func closeDocument() {
        markdownText = ""
        currentFileURL = nil
    }
    
    private func loadFile(from url: URL) {
        guard url.startAccessingSecurityScopedResource() else {
            print("Failed to access file")
            return
        }
        
        defer {
            url.stopAccessingSecurityScopedResource()
        }
        
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            markdownText = content
            currentFileURL = url
        } catch {
            print("Error reading file: \(error.localizedDescription)")
        }
    }
    
    private func handleFileImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            loadFile(from: url)
            
        case .failure(let error):
            print("Error selecting file: \(error.localizedDescription)")
        }
    }
}

#Preview {
    ContentView()
}
// Helper to respond to menu commands
struct CommandHandler: NSViewRepresentable {
    @Binding var isImporting: Bool
    let closeAction: () -> Void
    
    func makeNSView(context: Context) -> NSView {
        let view = CommandResponderView()
        view.openAction = { isImporting = true }
        view.closeAction = closeAction
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        if let view = nsView as? CommandResponderView {
            view.openAction = { isImporting = true }
            view.closeAction = closeAction
        }
    }
}

class CommandResponderView: NSView, MarkdownCommands {
    var openAction: (() -> Void)?
    var closeAction: (() -> Void)?
    
    override var acceptsFirstResponder: Bool { true }
    
    @objc func openDocument() {
        openAction?()
    }
    
    @objc func closeDocument() {
        closeAction?()
    }
}

