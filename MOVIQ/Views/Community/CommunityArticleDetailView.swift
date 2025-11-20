import SwiftUI

struct CommunityArticleDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CommunityArticleDetailViewModel()
    
    let link: String
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            content
        }
        .toolbar { toolbarContent }
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color.black.opacity(0.3), for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load(link: link)
        }
    }
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button(action: { dismiss() }) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .foregroundColor(.white)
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
        } else if let error = viewModel.error {
            Text(error)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding()
        } else if let detail = viewModel.detail {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Text(detail.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    if let sub = detail.subheadline, !sub.isEmpty {
                        Text(sub)
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    
                    if let author = detail.author, !author.isEmpty || (detail.publishDate?.isEmpty == false) {
                        VStack(alignment: .leading, spacing: 4) {
                            if !author.isEmpty {
                                Text("By \(author)")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            if let date = detail.publishDate, !date.isEmpty {
                                Text(date)
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                    }
                    
                    let paragraphs = detail.content
                        .components(separatedBy: "\n\n")
                        .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                    
                    ForEach(paragraphs, id: \.self) { paragraph in
                        Text(paragraph.trimmingCharacters(in: .whitespacesAndNewlines))
                            .font(.system(size: 15))
                            .foregroundColor(.white)
                            .lineSpacing(4)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        } else {
            Text("No article data available")
                .foregroundColor(.white)
        }
    }
    
    private var isLoading: Bool { viewModel.isLoading }
}

#Preview {
    NavigationStack {
        CommunityArticleDetailView(link: "https://example.com")
    }
}
