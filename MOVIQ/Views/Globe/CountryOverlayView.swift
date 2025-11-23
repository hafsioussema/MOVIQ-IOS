import SwiftUI

struct CountryOverlayView: View {
    let country: String
    @Binding var isPresented: Bool
    var onMovieSelected: (String) -> Void
    
    @StateObject private var viewModel = CountryMoviesViewModel()
    @State private var offset: CGFloat = UIScreen.main.bounds.height
    
    var body: some View {
        ZStack {
            // Blur background
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        isPresented = false
                    }
                }
            
            // Content overlay
            VStack(spacing: 0) {
                // Handle bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 40, height: 5)
                    .padding(.top, 8)
                
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(country)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        
                        if viewModel.isLoading {
                            Text("Loading movies...")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        } else {
                            Text("\(viewModel.movies.count) movies")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isPresented = false
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                // Movies list
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .padding(.top, 40)
                } else if viewModel.movies.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "film")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.5))
                        Text("No movies found")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.top, 40)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.movies) { movie in
                                MovieRowView(movie: movie) {
                                    onMovieSelected(movie.id)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                }
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .frame(height: UIScreen.main.bounds.height * 0.7)
            .background(
                ZStack {
                    // Blur effect
                    VisualEffectView(effect: UIBlurEffect(style: .dark))
                    
                    // Gradient overlay
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.8),
                            Color.black.opacity(0.9)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
            )
            .cornerRadius(20, corners: [.topLeft, .topRight])
            .offset(y: offset)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                offset = 0
            }
            viewModel.loadMovies(for: country)
        }
        .onChange(of: isPresented) { newValue in
            if !newValue {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    offset = UIScreen.main.bounds.height
                }
            }
        }
    }
}

// MARK: - Movie Row View
struct MovieRowView: View {
    let movie: Movie
    var onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Poster
                AsyncImage(url: URL(string: movie.posterUrl ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "film")
                                .foregroundColor(.white.opacity(0.5))
                        )
                }
                .frame(width: 60, height: 90)
                .cornerRadius(8)
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(movie.title)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    if let releaseDate = movie.releaseDate {
                        Text(releaseDate)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    HStack(spacing: 8) {
                        if !movie.genre.isEmpty {
                            Text(movie.genre.prefix(2).joined(separator: ", "))
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.caption)
                                .foregroundColor(.yellow)
                            Text(String(format: "%.1f", movie.rating))
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - View Model
class CountryMoviesViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var isLoading = false
    
    func loadMovies(for country: String) {
        isLoading = true
        
        Task {
            do {
                let baseURL = "http://localhost:3000/api"
                let countryCode = country.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? country
                let urlString = "\(baseURL)/recommendations/movies/by-country?country=\(countryCode)&limit=10"
                
                guard let url = URL(string: urlString) else {
                    await MainActor.run {
                        isLoading = false
                    }
                    return
                }
                
                var request = URLRequest(url: url)
                request.httpMethod = "GET"
                
                let (data, response) = try await URLSession.shared.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    throw NSError(domain: "APIError", code: -1)
                }
                
                let decoded = try JSONDecoder().decode([Movie].self, from: data)
                
                await MainActor.run {
                    movies = decoded
                    isLoading = false
                }
            } catch {
                print("Error loading movies for country \(country): \(error)")
                await MainActor.run {
                    isLoading = false
                    movies = []
                }
            }
        }
    }
}

