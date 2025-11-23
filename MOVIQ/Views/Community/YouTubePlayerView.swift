import SwiftUI
import YouTubePlayerKit

struct YouTubePlayerView: View {
    let videoId: String
    @State private var player: YouTubePlayer
    
    init(videoId: String) {
        self.videoId = videoId
        _player = State(initialValue: YouTubePlayer(
            source: .video(id: videoId),
            configuration: .init()
        ))
    }
    
    var body: some View {
        YouTubePlayerKit.YouTubePlayerView(self.player)
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

// MARK: - WebView Fallback (if YouTubePlayerKit has issues)

import WebKit

struct YouTubeWebViewPlayer: UIViewRepresentable {
    let videoId: String
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        // Add custom user agent to avoid restrictions
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true
        configuration.defaultWebpagePreferences = preferences
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .clear
        webView.isOpaque = false
        
        // Set custom user agent
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.0 Mobile/15E148 Safari/604.1"
        
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        // Use youtube-nocookie.com domain
        let embedURL = "https://www.youtube-nocookie.com/embed/\(videoId)?playsinline=1&rel=0&modestbranding=1&enablejsapi=1"
        
        guard let url = URL(string: embedURL) else { return }
        
        var request = URLRequest(url: url)
        // Set empty referrer to avoid restrictions
        request.setValue("", forHTTPHeaderField: "Referer")
        
        if webView.url?.absoluteString != embedURL {
            webView.load(request)
        }
    }
}
