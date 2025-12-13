import SwiftUI

struct CommunityNewsListView: View {
    @StateObject private var viewModel = CommunityNewsViewModel()
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .navigationTitle("News")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadArticles()
        }
    }
    
    @ViewBuilder
    private var content: some View {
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
                        NavigationLink(destination: CommunityArticleDetailView(articleId: article.id)) {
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
    
    private func articleCard(_ article: CommunityArticle) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            AsyncImage(url: article.image.flatMap { URL(string: $0) }) { phase in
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
                            .foregroundColor(.white.opacity(0.5))
                            .font(.system(size: 40))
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
