import SwiftUI

struct CommunityArticleDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CommunityArticleDetailViewModel()
    
    let articleId: String
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            content
        }
        .navigationBarBackButtonHidden(true)
        .toolbar { toolbarContent }
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color.black.opacity(0.3), for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load(articleId: articleId)
        }
        .navigationBarBackButtonHidden(true)
    }
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
        }
        ToolbarItem(placement: .principal) {
            Text("Article")
                .font(.headline)
                .foregroundColor(.white)
        }
    }
    
    @ViewBuilder
    private var content: some View {
        if isLoading {
            ProgressView()
                .tint(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let error = viewModel.error {
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundColor(.white.opacity(0.6))
                Text(error)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding()
                Button("Retry") {
                    Task { await viewModel.load(articleId: articleId) }
                }
                .buttonStyle(.bordered)
                .tint(.white)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let detail = viewModel.detail {
            GeometryReader { geometry in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Featured Image (use first content image as fallback)
                        if let headerImage = detail.contentImages.first {
                            AsyncImage(url: URL(string: headerImage)) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: geometry.size.width, height: 280)
                                        .clipped()
                                default:
                                    Color.gray.opacity(0.2)
                                        .frame(width: geometry.size.width, height: 280)
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 20) {
                            // Title & Meta
                            VStack(alignment: .leading, spacing: 12) {
                                Text(detail.title)
                                    .font(.system(size: 28, weight: .bold, design: .serif))
                                    .foregroundColor(.white)
                                    .lineSpacing(4)
                                
                                if let sub = detail.subheadline, !sub.isEmpty {
                                    Text(sub)
                                        .font(.system(size: 18, weight: .medium, design: .serif))
                                        .foregroundColor(.white.opacity(0.85))
                                        .lineSpacing(4)
                                }
                                
                                // Author Row
                                HStack(spacing: 12) {
                                    if let avatarUrl = detail.authorAvatar, let url = URL(string: avatarUrl) {
                                        AsyncImage(url: url) { image in
                                            image.resizable().scaledToFill()
                                        } placeholder: {
                                            Color.gray.opacity(0.3)
                                        }
                                        .frame(width: 40, height: 40)
                                        .clipShape(Circle())
                                    } else {
                                        Image(systemName: "person.circle.fill")
                                            .resizable()
                                            .frame(width: 40, height: 40)
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        if let author = detail.author {
                                            Text(author)
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(.white)
                                        }
                                        
                                        if let date = detail.publishDateFormatted ?? detail.publishDate {
                                            Text(date)
                                                .font(.system(size: 12))
                                                .foregroundColor(.white.opacity(0.6))
                                        }
                                    }
                                }
                                .padding(.top, 8)
                            }
                            
                            Divider().background(Color.white.opacity(0.2))
                            
                            // Content - just paragraphs, no interspersed images
                            let paragraphs = detail.content
                                .components(separatedBy: "\n\n")
                                .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                            
                            VStack(alignment: .leading, spacing: 20) {
                                ForEach(paragraphs, id: \.self) { paragraph in
                                    Text(paragraph.trimmingCharacters(in: .whitespacesAndNewlines))
                                        .font(.system(size: 17, weight: .regular, design: .serif))
                                        .lineSpacing(8)
                                        .foregroundColor(.white.opacity(0.9))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding(.horizontal, 28)
                        .padding(.bottom, 40)
                        .padding(.top, 20)
                        .frame(width: geometry.size.width)
                    }
                }
                .ignoresSafeArea(edges: .top)
            }
        } else {
            Text("No article data available")
                .foregroundColor(.white)
        }
    }
    
    private var isLoading: Bool { viewModel.isLoading }
}
/*
#Preview {
    NavigationStack {
        CommunityArticleDetailView(link: "https://example.com")
    }
}*/
