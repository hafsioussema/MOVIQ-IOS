import SwiftUI
import WebKit

struct SeriesRecapView: View {
    @StateObject private var viewModel = SeriesRecapViewModel()
    @State private var selectedSeason: Int = 1
    @State private var selectedEpisode: Int? = nil
    
    private let seasons = Array(1...20)
    private let episodes = Array(1...25)
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    filters
                    content
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        .navigationTitle("Series Reviews")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Search series title...")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
            
            TextField("", text: $viewModel.query)
                .foregroundColor(.white)
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(16)
                .submitLabel(.search)
                .onSubmit {
                    Task { await viewModel.search() }
                }
        }
    }
    
    private var filters: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Menu {
                    ForEach(seasons, id: \.self) { season in
                        Button("Season \(season)") {
                            selectedSeason = season
                            viewModel.season = season
                        }
                    }
                } label: {
                    filterLabel(title: "Season", value: "S\(selectedSeason)")
                }
                
                Menu {
                    Button("All episodes") {
                        selectedEpisode = nil
                        viewModel.episode = nil
                    }
                    ForEach(episodes, id: \.self) { episode in
                        Button("Episode \(episode)") {
                            selectedEpisode = episode
                            viewModel.episode = episode
                        }
                    }
                } label: {
                    filterLabel(
                        title: "Episode",
                        value: selectedEpisode != nil ? "E\(selectedEpisode!)" : "All"
                    )
                }
            }
            
            Button {
                Task { await viewModel.search() }
            } label: {
                Text("Search Recaps")
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
            }
        }
    }
    
    private var content: some View {
        Group {
            if viewModel.isLoading {
                VStack(alignment: .center) {
                    ProgressView()
                        .tint(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 40)
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Text(error)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Button("Try Again") {
                        Task { await viewModel.search() }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 40)
            } else if viewModel.videos.isEmpty {
                VStack(spacing: 12) {
                    Text("Search for a series and season to see curated recap videos.")
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 40)
            } else {
                LazyVStack(spacing: 20) {
                    ForEach(viewModel.videos) { video in
                        YouTubeVideoCardView(video: video)
                    }
                }
            }
        }
    }
    
    private func filterLabel(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.6))
            HStack {
                Text(value)
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(14)
        }
    }
}

struct YouTubeVideoCardView: View {
    let video: YouTubeVideo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Use YouTubePlayerView for in-app playback
            YouTubePlayerView(videoId: video.videoId)
            
            Text(video.title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Text("by \(video.channelName)")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
            
            Text(video.description)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.85))
                .lineLimit(4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

struct YouTubePlayerRepresentable: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        // Configure WKWebView BEFORE creating it
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        // Add user script to allow inline playback
        let userScript = WKUserScript(
            source: """
                var meta = document.createElement('meta');
                meta.name = 'viewport';
                meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
                document.getElementsByTagName('head')[0].appendChild(meta);
            """,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        configuration.userContentController.addUserScript(userScript)
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .clear
        webView.isOpaque = false
        webView.load(URLRequest(url: url))
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.url != url {
            webView.load(URLRequest(url: url))
        }
    }
}

