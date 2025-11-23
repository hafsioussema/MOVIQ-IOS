import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
import ImageIO

// UIKit wrapper for animated GIF display
struct AnimatedGIFView: UIViewRepresentable {
    let data: Data
    
    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        
        if let source = CGImageSourceCreateWithData(data as CFData, nil) {
            let count = CGImageSourceGetCount(source)
            var images: [UIImage] = []
            var totalDuration: TimeInterval = 0
            
            for i in 0..<count {
                if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                    let image = UIImage(cgImage: cgImage)
                    images.append(image)
                    
                    // Get frame duration
                    if let properties = CGImageSourceCopyPropertiesAtIndex(source, i, nil) as? [String: Any],
                       let gifInfo = properties[kCGImagePropertyGIFDictionary as String] as? [String: Any],
                       let frameDuration = gifInfo[kCGImagePropertyGIFDelayTime as String] as? Double {
                        totalDuration += frameDuration
                    } else {
                        totalDuration += 0.1 // Default 100ms per frame
                    }
                }
            }
            
            if !images.isEmpty {
                imageView.animationImages = images
                imageView.animationDuration = totalDuration
                imageView.animationRepeatCount = 0 // Infinite loop
                imageView.startAnimating()
            }
        }
        
        return imageView
    }
    
    func updateUIView(_ uiView: UIImageView, context: Context) {
        // No update needed
    }
}

// SwiftUI wrapper for animated GIF from URL
struct AnimatedGIFFromURL: View {
    let url: URL
    @State private var gifData: Data?
    @State private var isLoading = true
    
    var body: some View {
        Group {
            if let data = gifData {
                AnimatedGIFView(data: data)
            } else if isLoading {
                ProgressView()
            } else {
                Color.gray.opacity(0.3)
            }
        }
        .onAppear {
            loadGIF()
        }
    }
    
    private func loadGIF() {
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                await MainActor.run {
                    self.gifData = data
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                }
                print("Error loading GIF: \(error)")
            }
        }
    }
}
