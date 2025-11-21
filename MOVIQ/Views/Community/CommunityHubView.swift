import SwiftUI
import WebKit

struct CommunityHubView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [
                        Color(hex: "#1C0B2E"),
                        Color(hex: "#0A0514")
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image("moviq_logo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 60, height: 60)
                                
                                Spacer()
                                
                                Button(action: {
                                    // Settings action
                                }) {
                                    Image(systemName: "gearshape.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(.white.opacity(0.8))
                                        .padding(12)
                                        .background(
                                            Circle()
                                                .fill(Color.white.opacity(0.1))
                                        )
                                }
                            }
                            
                            Text("Community Hub")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Connect, share, and compete with friends")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // Main Grid
                        VStack(spacing: 16) {
                            // Row 1: Feed and Community Chat
                            HStack(spacing: 16) {
                                NavigationLink(destination: CommunityFeedView()) {
                                    CommunityHubCard(
                                        icon: "bubble.left.and.bubble.right.fill",
                                        title: "Feed",
                                        subtitle: "See what's trending",
                                        gradientColors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                                        size: .medium
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                NavigationLink(destination: CommunityChatView()) {
                                    CommunityHubCard(
                                        icon: "message.fill",
                                        title: "Community Chat",
                                        subtitle: "Discuss movies",
                                        gradientColors: [Color(hex: "#FF006E"), Color(hex: "#C0008B")],
                                        size: .medium
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            
                            // Row 2: AI Assistant and News
                            HStack(spacing: 16) {
                                NavigationLink(destination: AIAssistantView()) {
                                    CommunityHubCard(
                                        icon: "sparkles",
                                        title: "AI Assistant",
                                        subtitle: "Get recommendations",
                                        gradientColors: [Color(hex: "#8B5CF6"), Color(hex: "#6D28D9")],
                                        size: .medium
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                NavigationLink(destination: NewsReviewsView()) {
                                    CommunityHubCard(
                                        icon: "newspaper.fill",
                                        title: "News & Reviews",
                                        subtitle: "Latest updates",
                                        gradientColors: [Color(hex: "#3B82F6"), Color(hex: "#1E40AF")],
                                        size: .medium
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            
                            // Row 3: Recap Videos and Quote Detector
                            HStack(spacing: 16) {
                                NavigationLink(destination: SeriesRecapView()) {
                                    CommunityHubCard(
                                        icon: "play.rectangle.fill",
                                        title: "Series Recaps",
                                        subtitle: "Catch up quickly",
                                        gradientColors: [Color(hex: "#EC4899"), Color(hex: "#BE185D")],
                                        size: .medium
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                NavigationLink(destination: QuoteDetectorView()) {
                                    CommunityHubCard(
                                        icon: "text.quote",
                                        title: "Quote Detector",
                                        subtitle: "Find scene quotes",
                                        gradientColors: [Color(hex: "#10B981"), Color(hex: "#059669")],
                                        size: .medium
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                        Spacer(minLength: 100)
                    }
                    .padding(.bottom, 100)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct CommunityHubCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let gradientColors: [Color]
    let size: CardSize
    
    enum CardSize {
        case medium
        case large
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: size == .large ? 40 : 32))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: size == .large ? 22 : 18, weight: .bold))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: size == .large ? 15 : 13))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: size == .large ? 200 : 160)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .shadow(color: gradientColors[0].opacity(0.3), radius: 15, x: 0, y: 8)
    }
}

struct TrendingTopicCard: View {
    let icon: String
    let title: String
    let count: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "#A259FF"))
            
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
            
            Text(count)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(16)
        .frame(width: 180, height: 120)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

// Placeholder views for navigation destinations
struct CommunityChatView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                Text("Community Chat")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("Coming Soon")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AIAssistantView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                Text("MOVIQ AI Assistant")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("Coming Soon")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct NewsReviewsView: View {
    @StateObject private var viewModel = CommunityNewsViewModel()
    @StateObject private var videoReviewsViewModel = VideoReviewsViewModel()
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                tabBar
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .navigationTitle("Community Hub")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadArticles()
        }
    }
    
    // MARK: - Tab Bar
    private var tabBar: some View {
        HStack(spacing: 12) {
            tabButton(.news, label: "News")
            tabButton(.videoReviews, label: "Video Reviews")
        }
    }
    
    private func tabButton(_ tab: CommunityNewsViewModel.Tab, label: String) -> some View {
        Button {
            viewModel.selectTab(tab)
        } label: {
            Text(label)
                .font(.system(size: 14, weight: viewModel.selectedTab == tab ? .bold : .regular))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(viewModel.selectedTab == tab ? 1 : 0)
                )
        )
    }
    
    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        switch viewModel.selectedTab {
        case .news:
            newsContent
        case .videoReviews:
            videoReviewsContent
        }
    }
    
    @ViewBuilder
    private var newsContent: some View {
        if viewModel.isLoading {
            Spacer()
            ProgressView()
                .tint(.white)
                .frame(maxWidth: .infinity, alignment: .center)
            Spacer()
        } else if let error = viewModel.error {
            Spacer()
            VStack(spacing: 12) {
                Text(error)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    Task { await viewModel.loadArticles() }
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity)
            Spacer()
        } else if viewModel.articles.isEmpty {
            Spacer()
            Text("No articles available")
                .foregroundColor(.white.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .center)
            Spacer()
        } else {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.articles) { article in
                        NavigationLink(destination: CommunityArticleDetailView(link: article.link)) {
                            articleCard(article)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
        }
    }
    
    private var videoReviewsContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            TextField("Search movie title...", text: $videoReviewsViewModel.movieName)
                .foregroundColor(.white)
                .padding()
                .background(Color.white.opacity(0.12))
                .cornerRadius(16)
                .submitLabel(.search)
                .onSubmit {
                    Task { await videoReviewsViewModel.search() }
                }
            
            Button {
                Task { await videoReviewsViewModel.search() }
            } label: {
                Text("Search Reviews")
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
            
            Group {
                if videoReviewsViewModel.isLoading {
                    VStack {
                        Spacer()
                        ProgressView().tint(.white)
                        Spacer()
                    }
                } else if let error = videoReviewsViewModel.errorMessage {
                    VStack(spacing: 12) {
                        Spacer()
                        Text(error)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            Task { await videoReviewsViewModel.search() }
                        }
                        .buttonStyle(.borderedProminent)
                        Spacer()
                    }
                } else if videoReviewsViewModel.videos.isEmpty {
                    Spacer()
                    Text("Search for a movie to see curated video reviews.")
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 16) {
                            ForEach(videoReviewsViewModel.videos) { video in
                                YouTubeVideoCardView(video: video)
                            }
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    private func articleCard(_ article: CommunityArticle) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            AsyncImage(url: URL(string: article.image)) { phase in
                switch phase {
                case .empty:
                    ZStack {
                        Color.white.opacity(0.08)
                        ProgressView().tint(.white)
                    }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    ZStack {
                        Color.white.opacity(0.08)
                        Image(systemName: "photo")
                            .foregroundColor(.white.opacity(0.6))
                    }
                @unknown default:
                    Color.white.opacity(0.08)
                }
            }
            .frame(height: 180)
            .clipped()
            .cornerRadius(18)
            
            Text(source(from: article.link))
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
            
            Text(article.title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            
            HStack {
                Spacer()
                Text("Read More")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(
                        Capsule().fill(
                            LinearGradient(
                                colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
    
    private func source(from link: String) -> String {
        URL(string: link)?.host ?? ""
    }
}

struct RecapVideosView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                Text("Series Recaps")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("Coming Soon")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct QuoteDetectorView: View {
    @StateObject private var viewModel = QuoteDetectorViewModel()
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                searchBar
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .navigationTitle("Quote Finder")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.7))
            
            TextField("Search for a movie quote...", text: $viewModel.query)
                .foregroundColor(.white)
                .submitLabel(.search)
                .onSubmit {
                    viewModel.search()
                }
            
            Button(action: {
                viewModel.search()
            }) {
                Image(systemName: "paperplane.fill")
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Circle().fill(Color.white.opacity(0.2)))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.12))
        )
    }
    
    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            Spacer()
            ProgressView()
                .tint(.white)
            Spacer()
        } else if let error = viewModel.error {
            Spacer()
            VStack(spacing: 12) {
                Text(error)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    viewModel.search()
                }
            }
            Spacer()
        } else if viewModel.results.isEmpty {
            Spacer()
            Text("Start by searching for a quote from a scene.")
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            Spacer()
        } else {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.results) { quote in
                        resultCard(quote)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
        }
    }
    
    private func resultCard(_ quote: SceneQuote) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let url = URL(string: quote.videoUrl) {
                QuoteWebView(url: url)
                    .frame(height: 200)
                    .cornerRadius(16)
            }
            
            Text(quote.title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            
            if !quote.timestamp.isEmpty {
                Text(quote.timestamp)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

struct QuoteWebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let source = "var videos = document.getElementsByTagName('video'); for (var i = 0; i < videos.length; i++) { videos[i].setAttribute('playsinline', ''); videos[i].setAttribute('webkit-playsinline', ''); }"
        let userScript = WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
        let contentController = WKUserContentController()
        contentController.addUserScript(userScript)
        
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.userContentController = contentController
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .clear
        webView.isOpaque = false
        let request = URLRequest(url: url)
        webView.load(request)
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if uiView.url != url {
            let request = URLRequest(url: url)
            uiView.load(request)
        }
    }
}

#Preview {
    CommunityHubView()
}
