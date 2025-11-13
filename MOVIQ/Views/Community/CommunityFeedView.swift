import SwiftUI

struct CommunityFeedView: View {
    @StateObject private var viewModel = CommunityFeedViewModel()
    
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
                    // Header with search and filters
                    FeedHeaderView(
                        searchText: $viewModel.searchText,
                        showFilterMenu: $viewModel.showFilterMenu
                    )
                    
                    // Filter pills
                    FilterPillsView(selectedFilter: $viewModel.selectedFilter)

                    // Feed content
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 16, pinnedViews: []) {
                            ForEach(Array(viewModel.filteredPosts().enumerated()), id: \.element.id) { index, post in
                                VStack(spacing: 16) {
                                    NavigationLink(destination: PostDetailView(post: post)) {
                                        PostCardView(post: post)
                                            .padding(.horizontal, 16)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    
                                    // AI Highlight Carousel every 3 posts
                                    if (index + 1) % 3 == 0 && index < viewModel.filteredPosts().count - 1 {
                                        AIHighlightCarousel(
                                            title: index % 2 == 0 ? "Matching your mood" : "Trending among friends",
                                            posts: Array(viewModel.posts.prefix(3))
                                        )
                                        .padding(.vertical, 8)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 16)
                        .padding(.bottom, 100)
                    }
                }
                
                // Floating Action Button
                FloatingActionButton {
                    viewModel.showCreatePost.toggle()
                }
                .padding(.trailing, 20)
                .padding(.bottom, 100)
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $viewModel.showCreatePost) {
            CreatePostView { newPost in
                withAnimation {
                    viewModel.addPost(newPost)
                }
                viewModel.showCreatePost = false
            }
        }.background()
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

