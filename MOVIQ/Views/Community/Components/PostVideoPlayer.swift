import SwiftUI
import AVKit

struct PostVideoPlayer: View {
    let url: URL
    let height: CGFloat
    let cornerRadius: CGFloat
    let showControls: Bool
    
    @State private var player: AVPlayer?
    
    init(url: URL, height: CGFloat = 250, cornerRadius: CGFloat = 20, showControls: Bool = true) {
        self.url = url
        self.height = height
        self.cornerRadius = cornerRadius
        self.showControls = showControls
    }
    
    var body: some View {
        ZStack {
            if showControls {
                // Full video player with controls for detail view
                VideoPlayer(player: player)
                    .frame(height: height)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                    .onAppear {
                        player = AVPlayer(url: url)
                    }
                    .onDisappear {
                        player?.pause()
                        player = nil
                    }
            } else {
                // Simple video player without controls for feed view
                VideoPlayer(player: player)
                    .frame(height: height)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                    .disabled(true)
                    .onAppear {
                        player = AVPlayer(url: url)
                        player?.isMuted = true
                    }
                    .onDisappear {
                        player?.pause()
                        player = nil
                    }
            }
            
            // Video badge overlay
            VStack {
                HStack {
                    Spacer()
                    Text("VIDEO")
                        .font(.system(size: showControls ? 12 : 10, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, showControls ? 10 : 8)
                        .padding(.vertical, showControls ? 5 : 4)
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(showControls ? 6 : 4)
                        .padding(showControls ? 12 : 8)
                }
                Spacer()
            }
        }
    }
}
