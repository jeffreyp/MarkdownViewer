//
//  ContentView.swift
//  MarkdownViewer
//
//  Created by Pratt, Jeffrey on 2/6/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var markdownText: String = ""
    @State private var isImporting = false
    @State private var currentFileURL: URL?
    
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                Button {
                    isImporting = true
                } label: {
                    Label("Open Markdown File", systemImage: "doc.text")
                }
                .buttonStyle(.bordered)
                
                Spacer()
                
                if !markdownText.isEmpty {
                    Button {
                        markdownText = ""
                    } label: {
                        Label("Clear", systemImage: "xmark.circle")
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding()
            .background(.bar)
            
            Divider()
            
            // Content area
            if markdownText.isEmpty {
                ContentUnavailableView {
                    Label("No Markdown File Loaded", systemImage: "doc.text")
                } description: {
                    Text("Click 'Open Markdown File' to select a .md file to view")
                }
            } else {
                MarkdownWebView(markdownText: markdownText)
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
        .frame(minWidth: 600, minHeight: 400)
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
