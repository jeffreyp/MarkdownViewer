//
//  MarkdownWebView.swift
//  MarkdownViewer
//
//  Created by Pratt, Jeffrey on 2/6/26.
//

import SwiftUI
import AppKit
import Down

struct MarkdownWebView: NSViewRepresentable {
    let markdownText: String
    
    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        
        if let textView = scrollView.documentView as? NSTextView {
            textView.isEditable = false
            textView.isSelectable = true
            textView.backgroundColor = .textBackgroundColor
            textView.drawsBackground = true
            textView.textContainerInset = NSSize(width: 20, height: 20)
            
            // Set up link handling
            textView.isAutomaticLinkDetectionEnabled = true
            textView.delegate = context.coordinator
        }
        
        return scrollView
    }
    
    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }
        
        do {
            let down = Down(markdownString: markdownText)
            
            // Use Down's styling configuration - this renders properly
            let styler = DownStyler()
            let attributedString = try down.toAttributedString(.default, styler: styler)
            
            textView.textStorage?.setAttributedString(attributedString)
            
        } catch {
            // Fallback
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 15),
                .foregroundColor: NSColor.labelColor
            ]
            let fallbackString = NSAttributedString(string: markdownText, attributes: attrs)
            textView.textStorage?.setAttributedString(fallbackString)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, NSTextViewDelegate {
        func textView(_ textView: NSTextView, clickedOnLink link: Any, at charIndex: Int) -> Bool {
            if let url = link as? URL {
                NSWorkspace.shared.open(url)
                return true
            } else if let urlString = link as? String, let url = URL(string: urlString) {
                NSWorkspace.shared.open(url)
                return true
            }
            return false
        }
    }
}
