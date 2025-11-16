import SwiftUI

struct CommunityFeedView: View {
    @StateObject private var viewModel = CommunityFeedViewModel()
    @State private var viewAppeared = false
    
    init() {
        UINavigationBar.appearance().setBackgroundImage(UIImage(), for: .default)
        UINavigationBar.appearance().shadowImage = UIImage()
        UINavigationBar.appearance().isTranslucent = true
        UINavigationBar.appearance().backgroundColor = .clear
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()
                VStack(spacing: 0) {
                    FeedHeaderView(
                        searchText: $viewModel.searchText,
                        showFilterMenu: $viewModel.showFilterMenu
                    )
                    
                    FilterPillsView(
                        selectedFilter: viewModel.selectedFilter,
                        onFilterChange: { filter in
                            Task {
                                await viewModel.onFilterChanged(filter)
                            }
                        }
                    )
                    
                    // Show mood chips when mood filter is selected
                    if viewModel.selectedFilter == .mood {
                        MoodChipsView(
                            selectedMood: viewModel.moodFilter,
                            onMoodChange: { mood in
                                Task {
                                    await viewModel.onMoodChanged(mood)
                                }
                            }
                        )
                    }

                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 16, pinnedViews: []) {
                            ForEach(Array(viewModel.filteredPosts().enumerated()), id: \.element.id) { index, post in
                                VStack(spacing: 16) {
                                    NavigationLink(destination: PostDetailView(post: post)) {
                                        PostCardView(post: post) {
                                            Task {
                                                await viewModel.toggleLike(for: post)
                                            }
                                        } onShareToggle: {
                                            // TODO: Implement share functionality
                                            print("Share post: \(post.id)")
                                        }
                                        .padding(.horizontal, 16)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .onAppear {
                                        Task {
                                            await viewModel.loadMoreIfNeeded(currentPost: post)
                                        }
                                    }
                                    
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
                                ProgressView()
                                    .padding()
                            }
                        }
                        .padding(.vertical, 16)
                        .padding(.bottom, 100)
                    }
                    .refreshable {
                        await viewModel.refreshPosts()
                    }
                }
                
                FloatingActionButton {
                    viewModel.showCreatePost.toggle()
                }
                .padding(.trailing, 20)
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
            .onAppear {
                // Refresh the feed when view appears (after returning from detail)
                if viewAppeared {
                    Task {
                        await viewModel.refreshPosts()
                    }
                }
                viewAppeared = true
            }
        }
        .sheet(isPresented: $viewModel.showCreatePost) {
            CreatePostView { newPost in
                withAnimation {
                    viewModel.addPost(newPost)
                }
                viewModel.showCreatePost = false
            }
        }
        .background()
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

