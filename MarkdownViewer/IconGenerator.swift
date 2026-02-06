//
//  IconGenerator.swift
//  MarkdownViewer
//
//  Created by Pratt, Jeffrey on 2/6/26.
//

import SwiftUI
import AppKit

struct IconGenerator {
    static func generateIcon() -> NSImage {
        let size = CGSize(width: 1024, height: 1024)
        let renderer = ImageRenderer(content: IconView())
        renderer.scale = 1.0
        
        let nsImage = NSImage(size: size)
        nsImage.lockFocus()
        
        let view = IconView()
        let hostingController = NSHostingController(rootView: view)
        hostingController.view.frame = CGRect(origin: .zero, size: size)
        
        if let bitmap = hostingController.view.bitmapImageRepForCachingDisplay(in: hostingController.view.bounds) {
            hostingController.view.cacheDisplay(in: hostingController.view.bounds, to: bitmap)
            bitmap.draw(in: CGRect(origin: .zero, size: size))
        }
        
        nsImage.unlockFocus()
        return nsImage
    }
    
    static func saveIconToDesktop() {
        let icon = generateIcon()
        
        if let tiffData = icon.tiffRepresentation,
           let bitmap = NSBitmapImageRep(data: tiffData),
           let pngData = bitmap.representation(using: .png, properties: [:]) {
            
            let desktopURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first!
            let fileURL = desktopURL.appendingPathComponent("MarkdownViewerIcon.png")
            
            try? pngData.write(to: fileURL)
            print("Icon saved to: \(fileURL.path)")
        }
    }
}

struct IconView: View {
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [Color(red: 0.2, green: 0.4, blue: 0.9), Color(red: 0.1, green: 0.3, blue: 0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // White rounded rectangle (document shape)
            RoundedRectangle(cornerRadius: 120)
                .fill(.white)
                .frame(width: 700, height: 850)
                .shadow(color: .black.opacity(0.3), radius: 30, x: 0, y: 20)
            
            // "MD" text
            Text("MD")
                .font(.system(size: 280, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 0.2, green: 0.4, blue: 0.9), Color(red: 0.1, green: 0.3, blue: 0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .frame(width: 1024, height: 1024)
    }
}

#Preview {
    IconView()
        .frame(width: 256, height: 256)
}
