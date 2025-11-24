import SwiftUI

struct CountryOverlayView: View {
    let country: String
    @Binding var isPresented: Bool
    var onMovieSelected: (Movie) -> Void
    var onDismiss: (() -> Void)? = nil
    
    @StateObject private var viewModel = CountryMoviesViewModel()
    @State private var offset: CGFloat = UIScreen.main.bounds.height
    
    var body: some View {
        ZStack {
            // Blur background - More transparent to see globe animation
            Color.black.opacity(0.2)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        isPresented = false
                    }
                    onDismiss?()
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
                        HStack(spacing: 8) {
                            Text(getCountryFlag(country))
                                .font(.system(size: 24))
                        Text(country)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        }
                        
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
                        onDismiss?()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.7))
                            .frame(width: 32, height: 32)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                // Top Movie Highlight (if available) - Like Android
                if !viewModel.isLoading && !viewModel.movies.isEmpty {
                    let topMovie = viewModel.movies.first!
                    Button(action: {
                        onMovieSelected(topMovie)
                    }) {
                        HStack(spacing: 12) {
                            // Poster
                            AsyncImage(url: URL(string: topMovie.posterUrl ?? "")) { image in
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
                            .frame(width: 80, height: 120)
                            .cornerRadius(12)
                            
                            // Info
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 4) {
                                    Text("⭐ TOP FILM")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(Color(hex: "FFD700"))
                                }
                                
                                Text(topMovie.title)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                
                                HStack(spacing: 8) {
                                    HStack(spacing: 4) {
                                        Text("⭐")
                                            .font(.system(size: 14))
                                        Text(String(format: "%.1f", topMovie.rating))
                                            .font(.system(size: 14))
                                            .foregroundColor(.white)
                                    }
                                    
                                    if let releaseDate = topMovie.releaseDate {
                                        Text("• \(releaseDate)")
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                }
                            }
                            
                            Spacer()
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#FFD700").opacity(0.2))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "#FFD700").opacity(0.3), lineWidth: 1)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                }
                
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
                            // Skip first movie if it's shown as Top Film
                            ForEach(Array(viewModel.movies.enumerated()), id: \.element.id) { index, movie in
                                if index > 0 {
                                MovieRowView(movie: movie) {
                                    onMovieSelected(movie)
                                    }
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
                    // Blur effect - More transparent
                    VisualEffectView(effect: UIBlurEffect(style: .dark))
                        .opacity(0.7)
                    
                    // Gradient overlay - More transparent to see globe
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.6),
                            Color.black.opacity(0.75)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
            )
            .clipShape(
                UnevenRoundedRectangle(
                    cornerRadii: .init(
                        topLeading: 20,
                        bottomLeading: 0,
                        bottomTrailing: 0,
                        topTrailing: 20
                    )
                )
            )
            .offset(y: offset)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                offset = 0
            }
            viewModel.loadMovies(for: country)
        }
        .onChange(of: country) { newCountry in
            // Reload movies when country changes
            viewModel.loadMovies(for: newCountry)
        }
        .onChange(of: isPresented) { newValue in
            if !newValue {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    offset = UIScreen.main.bounds.height
                }
            }
        }
    }
    
    private func getCountryFlag(_ country: String) -> String {
        let flagMap: [String: String] = [
            "United States": "🇺🇸",
            "USA": "🇺🇸",
            "France": "🇫🇷",
            "United Kingdom": "🇬🇧",
            "UK": "🇬🇧",
            "Germany": "🇩🇪",
            "Italy": "🇮🇹",
            "Spain": "🇪🇸",
            "Japan": "🇯🇵",
            "South Korea": "🇰🇷",
            "China": "🇨🇳",
            "India": "🇮🇳",
            "Canada": "🇨🇦",
            "Australia": "🇦🇺",
            "Brazil": "🇧🇷",
            "Mexico": "🇲🇽",
            "Russia": "🇷🇺",
            "South Africa": "🇿🇦",
            "Nigeria": "🇳🇬",
            "Egypt": "🇪🇬",
            "Turkey": "🇹🇷",
            "Poland": "🇵🇱",
            "Netherlands": "🇳🇱",
            "Belgium": "🇧🇪",
            "Sweden": "🇸🇪",
            "Norway": "🇳🇴",
            "Denmark": "🇩🇰",
            "Finland": "🇫🇮",
            "Greece": "🇬🇷",
            "Portugal": "🇵🇹",
            "Argentina": "🇦🇷",
            "Chile": "🇨🇱",
            "Colombia": "🇨🇴",
            "Thailand": "🇹🇭",
            "Indonesia": "🇮🇩",
            "Philippines": "🇵🇭",
            "Vietnam": "🇻🇳",
            "Singapore": "🇸🇬",
            "New Zealand": "🇳🇿",
            "Ireland": "🇮🇪",
            "Switzerland": "🇨🇭",
            "Austria": "🇦🇹",
            "Israel": "🇮🇱",
            "Morocco": "🇲🇦",
            "Algeria": "🇩🇿",
            "Tunisia": "🇹🇳"
        ]
        return flagMap[country] ?? "🌍"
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

