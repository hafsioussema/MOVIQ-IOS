import SwiftUI

struct MovieListCard: View {
    let movie: Movie
    
    var body: some View {
        HStack(spacing: 16) {
            
            // Poster
            AsyncImage(url: URL(string: movie.posterUrl ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.cyan.opacity(0.2))
                    .overlay(
                        Image(systemName: "film")
                            .font(.system(size: 30))
                            .foregroundColor(.cyan.opacity(0.8))
                    )
            }
            .frame(width: 90, height: 130)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // Textes
            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Text(movie.overview)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(3)
                
                Spacer()
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.white.opacity(0.06).cornerRadius(16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
        )
    }
}

struct MovieListView: View {
    @ObservedObject var viewModel: SuggestionViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            AnimatedBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .foregroundColor(.cyan)
                    }
                    
                    Spacer()
                    
                    Text("Available Movies")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("\(viewModel.suggestions.count)")
                        .font(.subheadline)
                        .foregroundColor(.cyan)
                }
                .padding()
                .background(Color.white.opacity(0.08))
                
                // Movies List
                if !viewModel.suggestions.isEmpty {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(viewModel.suggestions, id: \.id) { movie in
                                MovieListCard(movie: movie)
                            }
                            
                            // Load More Button
                            if viewModel.suggestions.count < 20 {
                                Button(action: {
                                    viewModel.loadNextPage()
                                }) {
                                    HStack {
                                        Image(systemName: "arrow.down")
                                        Text("Load More")
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(12)
                                    .background(Color.cyan.opacity(0.2))
                                    .foregroundColor(.cyan)
                                    .cornerRadius(10)
                                }
                                .padding()
                            }
                        }
                        .padding()
                    }
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "film")
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.4))
                        
                        Text("No movies available")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .frame(maxHeight: .infinity)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    MovieListView(viewModel: SuggestionViewModel())
}
