import SwiftUI

struct VideoReviewsListView: View {
    @StateObject private var viewModel = VideoReviewsViewModel()
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                searchSection
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .navigationTitle("Movie Reviews")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var searchSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack(alignment: .topLeading) {
                VStack(spacing: 0) {
                    TextField("Search movie title...", text: Binding(
                        get: { viewModel.movieName },
                        set: { viewModel.searchMovies(query: $0) }
                    ))
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.white.opacity(0.12))
                    .cornerRadius(16)
                    .submitLabel(.search)
                    .onSubmit {
                        Task { await viewModel.search() }
                    }
                    
                    if !viewModel.movieSearchResults.isEmpty {
                        ScrollView {
                            VStack(spacing: 0) {
                                ForEach(viewModel.movieSearchResults) { movie in
                                    Button {
                                        viewModel.selectMovie(movie)
                                    } label: {
                                        HStack(spacing: 12) {
                                            if let poster = movie.poster, let url = URL(string: poster) {
                                                AsyncImage(url: url) { image in
                                                    image
                                                        .resizable()
                                                        .scaledToFill()
                                                } placeholder: {
                                                    Color.white.opacity(0.1)
                                                }
                                                .frame(width: 40, height: 60)
                                                .cornerRadius(8)
                                            } else {
                                                Color.white.opacity(0.1)
                                                    .frame(width: 40, height: 60)
                                                    .cornerRadius(8)
                                            }
                                            
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(movie.name)
                                                    .foregroundColor(.white)
                                                    .font(.system(size: 14, weight: .medium))
                                            }
                                            Spacer()
                                        }
                                        .padding()
                                        .background(Color.white.opacity(0.05))
                                    }
                                    Divider().background(Color.white.opacity(0.1))
                                }
                            }
                        }
                        .frame(maxHeight: 200)
                        .background(Color.black.opacity(0.9))
                        .cornerRadius(12)
                        .padding(.top, 4)
                    }
                }
            }
            .zIndex(1)
            
            Button {
                Task { await viewModel.search() }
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
            .disabled(viewModel.selectedMovie == nil)
            .opacity(viewModel.selectedMovie == nil ? 0.5 : 1.0)
        }
    }
    
    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            VStack {
                Spacer()
                ProgressView().tint(.white)
                Spacer()
            }
        } else if let error = viewModel.errorMessage {
            VStack(spacing: 12) {
                Spacer()
                Text(error)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    Task { await viewModel.search() }
                }
                .buttonStyle(.borderedProminent)
                Spacer()
            }
        } else if viewModel.videos.isEmpty {
            Spacer()
            Text("Search for a movie to see curated video reviews.")
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            Spacer()
        } else {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.videos) { video in
                        YouTubeVideoCardView(video: video)
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
}
