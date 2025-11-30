import SwiftUI

struct CommunityFeedView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CommunityFeedViewModel()
    @State private var viewAppeared = false
    private let topID = "top"
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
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

                ScrollViewReader { scrollProxy in
                    ScrollView(showsIndicators: false) {
                        content
                            .padding(.top, 4)
                    }
                    .refreshable { await viewModel.refreshPosts() }
                    .onChange(of: viewModel.shouldScrollToTop) { _, newValue in
                        if newValue {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                scrollProxy.scrollTo(topID, anchor: .top)
                            }
                            viewModel.resetScrollToTop()
                        }
                    }
                }

                FloatingActionButton {
                    viewModel.showCreatePost.toggle()
                }
                .padding(.trailing, 20)
                .padding(.bottom, 30)
        }
        .toolbar { toolbarContent }
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color.black.opacity(0.3), for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if viewAppeared {
                Task { await viewModel.refreshPosts() }
            }
            viewAppeared = true
        }
        .sheet(isPresented: $viewModel.showCreatePost) {
            CreatePostView { newPost in
                withAnimation { viewModel.addPost(newPost) }
                viewModel.showCreatePost = false
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button(action: { dismiss() }) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                    Text("Hub")
                }
                .foregroundColor(.white)
            }
        }
        ToolbarItem(placement: .principal) {
            Text("Feed")
                .font(.headline)
                .foregroundColor(.white)
        }
    }

    // MARK: - Content
    private var content: some View {
        VStack(spacing: 12) {
            searchBar

            FilterPillsView(
                selectedFilter: viewModel.selectedFilter,
                onFilterChange: { filter in
                    Task { await viewModel.onFilterChanged(filter) }
                }
            )

            if viewModel.selectedFilter == .mood {
                MoodChipsView(
                    selectedMood: viewModel.moodFilter,
                    onMoodChange: { mood in
                        Task { await viewModel.onMoodChanged(mood) }
                    }
                )
            }

            // Anchor for scroll-to-top
            Color.clear.frame(height: 0).id(topID)

            LazyVStack(spacing: 16, pinnedViews: []) {
                ForEach(Array(viewModel.filteredPosts().enumerated()), id: \.element.id) { index, post in
                    VStack(spacing: 16) {
                        NavigationLink(destination: PostDetailView(post: post)) {
                            PostCardView(post: post) {
                                Task { await viewModel.toggleLike(for: post) }
                            } onShareToggle: {
                                // Share handled internally by PostCardView
                            }
                            .padding(.horizontal, 16)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .onAppear { Task { await viewModel.loadMoreIfNeeded(currentPost: post) } }

                        if (index + 1) % 3 == 0 && index < viewModel.filteredPosts().count - 1 {
                            AIHighlightCarousel(
                                title: index % 2 == 0 ? "Matching your mood" : "Trending among friends",
                                posts: Array(viewModel.posts.prefix(3))
                            )
                            .padding(.vertical, 8)
                        }
                    }
                }

                if viewModel.isLoading {
                    ProgressView().padding()
                }
            }
            .padding(.bottom, 100)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.6))
            TextField("Search posts...", text: $viewModel.searchText)
                .foregroundColor(.white)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }

}

struct CommunityFeedView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            CommunityFeedView()
                .previewDevice("iPhone 14")
        }
    }
}
