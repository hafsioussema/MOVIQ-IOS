import SwiftUI
import AVKit
import WebKit

struct MovieDetailView: View {
    let movie: Movie
    @State private var isAnimating = false
    @State private var selectedTab = 0
    @State private var isFavorite = false
    @State private var offsetY: CGFloat = 0
    @Namespace private var tabNamespace
    @Environment(\.dismiss) private var dismiss
    @StateObject private var similarMoviesViewModel = SimilarMoviesViewModel()
    @StateObject private var movieDetailsViewModel = MovieDetailsViewModel()
    @StateObject private var watchlistViewModel = WatchlistViewModel()
    @State private var displayMovie: Movie
    @State private var showWatchlistSheet = false
    
    init(movie: Movie) {
        self.movie = movie
        _displayMovie = State(initialValue: movie)
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            // Dynamic gradient background
            backgroundGradient
                .ignoresSafeArea()
            
            // Back button
            backButton
                .zIndex(1)
            
            // Scrollable content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header with image
                    headerImage
                    
                    // Main content
                    VStack(alignment: .leading, spacing: 20) {
                        // Title and information
                        titleSection
                        
                        // Action buttons
                        actionButtons
                        
                        // Tabs
                        tabBar
                        
                        // Tab content
                        tabContent
                            .padding(.top, 10)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                    .background(Color.black)
                    .cornerRadius(30, corners: [.topLeft, .topRight])
                    .offset(y: -30)
                }
            }
            .ignoresSafeArea(.all, edges: .top)
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showWatchlistSheet) {
            AddToWatchlistSheet(
                movie: displayMovie,
                watchlistViewModel: watchlistViewModel,
                isPresented: $showWatchlistSheet
            )
        }
        .onAppear {
            withAnimation { isAnimating = true }
            Task {
                // Load full movie details with cast
                await movieDetailsViewModel.loadMovieDetails(movieId: movie.id)
                // Update displayMovie with full details if available
                if let fullMovie = movieDetailsViewModel.movie {
                    displayMovie = fullMovie
                }
                // Load watch providers
                await movieDetailsViewModel.loadWatchProviders(movieId: movie.id)
                // Load movie videos/trailers
                await movieDetailsViewModel.loadMovieVideos(movieId: movie.id)
                // Load Rotten Tomatoes reviews
                let year = extractYear(from: movie.releaseDate)
                await movieDetailsViewModel.loadRottenTomatoesReviews(movieTitle: movie.title, year: year)
                // Load similar movies
                await similarMoviesViewModel.loadSimilarMovies(for: movie.id, limit: 10)
            }
        }
    }
    
    private func extractYear(from dateString: String?) -> Int? {
        guard let date = dateString else { return nil }
        let components = date.split(separator: "-")
        return Int(components.first ?? "")
    }
    
    // MARK: - UI Components
    
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: movie.dominantColor ?? "1A1A2E"),
                .black
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    private var backButton: some View {
        Button(action: { dismiss() }) {
            Image(systemName: "chevron.left")
                .font(.title2)
                .foregroundColor(.white)
                .padding(10)
                .background(Circle().fill(Color.black.opacity(0.6)))
                .padding(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 50)
    }
    
    private var headerImage: some View {
        GeometryReader { geometry in
            let minY = geometry.frame(in: .global).minY
            
            AsyncImage(url: URL(string: movie.backdropUrl ?? "")) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: 500 + (minY > 0 ? minY : 0))
                        .offset(y: minY > 0 ? -minY : 0)
                        .opacity(Double(1) - min(1, max(0, minY / 200)))
                } else {
                    Color.gray.opacity(0.3)
                }
            }
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [.clear, .black.opacity(0.7), .black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .frame(height: 500)
    }
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
        Text(movie.title)
            .font(.headline)
            .foregroundColor(.white)
            .lineLimit(2)              // ⬅️ empêche le texte de dépasser
            .frame(height: 40)         // ⬅️ fixe la hauteur pour aligner les films

            
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text(String(format: "%.1f", movie.rating))
                        .fontWeight(.semibold)
                }
                
                Text("\(movie.duration) min")
                
                if let releaseDate = movie.releaseDate, let year = releaseDate.split(separator: "-").first {
                    Text(year)
                }
            }
            .foregroundColor(.white.opacity(0.9))
            .font(.subheadline)
            
            // Genres
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(movie.genres.prefix(5), id: \.self) { genre in
                        Text(genre)
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.2))
                            .foregroundColor(.white)
                            .cornerRadius(15)
                    }
                }
            }
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 20) {
            Button(action: { isFavorite.toggle() }) {
                VStack(spacing: 8) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.title2)
                        .foregroundColor(isFavorite ? .red : .white)
                    Text("Favorite")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            Button(action: {
                Task {
                    await watchlistViewModel.loadWatchlists()
                    showWatchlistSheet = true
                }
            }) {
                VStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.title2)
                    Text("My List")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            NavigationLink(destination: CineTalkView(movieId: movie.id, movieTitle: movie.title)) {
                VStack(spacing: 8) {
                    ZStack {
                        // Gradient background for chat icon
                        LinearGradient(
                            gradient: Gradient(colors: [Color(hex: "E50914"), Color(hex: "FF5A5F")]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                        .shadow(color: Color(hex: "E50914").opacity(0.3), radius: 6, x: 0, y: 3)
                        
                        Image(systemName: "message.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    
                    Text("Chat")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            NavigationLink(destination: CinematicUniverseView(movieId: movie.id)) {
                VStack(spacing: 8) {
                    ZStack {
                        // Gradient background for universe icon
                        LinearGradient(
                            gradient: Gradient(colors: [Color(hex: "6B4CE5"), Color(hex: "845EF7")]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                        .shadow(color: Color(hex: "6B4CE5").opacity(0.3), radius: 6, x: 0, y: 3)
                        
                        Image(systemName: "sparkles")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    
                    Text("Univers")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            Button(action: { /* Share */ }) {
                VStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title2)
                    Text("Share")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical)
        .background(Color.white.opacity(0.1))
        .cornerRadius(15)
    }
    
    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(["Synopsis", "Details", "Watch", "Reviews", "Similar"], id: \.self) { tab in
                Button(action: {
                    withAnimation { selectedTab = ["Synopsis", "Details", "Watch", "Reviews", "Similar"].firstIndex(of: tab) ?? 0 }
                }) {
                    VStack(spacing: 8) {
                        Text(tab)
                            .font(.subheadline)
                            .fontWeight(selectedTab == ["Synopsis", "Details", "Watch", "Reviews", "Similar"].firstIndex(of: tab) ? .semibold : .regular)
                            .foregroundColor(selectedTab == ["Synopsis", "Details", "Watch", "Reviews", "Similar"].firstIndex(of: tab) ? .white : .white.opacity(0.7))
                        
                        if selectedTab == ["Synopsis", "Details", "Watch", "Reviews", "Similar"].firstIndex(of: tab) {
                            Capsule()
                                .fill(Color.white)
                                .frame(height: 3)
                                .matchedGeometryEffect(id: "tab", in: tabNamespace)
                        } else {
                            Capsule()
                                .fill(Color.clear)
                                .frame(height: 3)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.vertical, 10)
    }
    
    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case 0: // Synopsis
            VStack(alignment: .leading, spacing: 15) {
                // Trailer section
                if let mainTrailer = movieDetailsViewModel.movieVideos?.mainTrailer {
                    TrailerPlayerView(trailer: mainTrailer)
                }
                
                Text("Synopsis")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text(displayMovie.overview)
                    .foregroundColor(.white.opacity(0.9))
                    .lineSpacing(6)
                
                // Cast
                VStack(alignment: .leading, spacing: 10) {
                    Text("Cast")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if let cast = displayMovie.cast, !cast.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(cast.prefix(6), id: \.id) { member in
                                    NavigationLink(destination: ActorDetailView(actor: member)) {
                                    VStack(alignment: .center, spacing: 12) {
                                        // Profile Image
                                        if let profileUrl = member.profileUrl, let url = URL(string: profileUrl) {
                                            AsyncImage(url: url) { phase in
                                                switch phase {
                                                case .success(let image):
                                                    image
                                                        .resizable()
                                                        .scaledToFill()
                                                        .frame(width: 90, height: 90)
                                                        .clipShape(Circle())
                                                        .overlay(
                                                            Circle()
                                                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                                                .frame(width: 90, height: 90)
                                                        )
                                                case .empty:
                                                    Circle()
                                                        .fill(Color(hex: member.backgroundColor))
                                                        .frame(width: 90, height: 90)
                                                        .overlay(
                                                            Text(member.initials)
                                                                .font(.system(size: 28, weight: .bold))
                                                                .foregroundColor(.white)
                                                        )
                                                        .overlay(
                                                            Circle()
                                                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                                                .frame(width: 90, height: 90)
                                                        )
                                                default:
                                                    Circle()
                                                        .fill(Color(hex: member.backgroundColor))
                                                        .frame(width: 90, height: 90)
                                                        .overlay(
                                                            Text(member.initials)
                                                                .font(.system(size: 28, weight: .bold))
                                                                .foregroundColor(.white)
                                                        )
                                                        .overlay(
                                                            Circle()
                                                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                                                .frame(width: 90, height: 90)
                                                        )
                                                }
                                            }
                                        } else {
                                            Circle()
                                                .fill(Color(hex: member.backgroundColor))
                                                .frame(width: 90, height: 90)
                                                .overlay(
                                                    Text(member.initials)
                                                        .font(.system(size: 28, weight: .bold))
                                                        .foregroundColor(.white)
                                                )
                                                .overlay(
                                                    Circle()
                                                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                                        .frame(width: 90, height: 90)
                                                )
                                        }
                                        
                                        // Actor Name
                                        Text(member.name)
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(.white)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.center)
                                            .frame(maxWidth: 130)
                                            .fixedSize(horizontal: false, vertical: true)
                                        
                                        // Character Name
                                        Text(member.character)
                                            .font(.system(size: 11, weight: .regular))
                                            .foregroundColor(.white.opacity(0.7))
                                            .lineLimit(2)
                                            .multilineTextAlignment(.center)
                                            .frame(maxWidth: 130)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .frame(minWidth: 140)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal, 5)
                            .padding(.vertical, 10)
                        }
                    } else {
                        Text("No cast information available")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.vertical, 10)
                    }
                }
                .padding(.top, 10)
            }
            .transition(.opacity)
            
        case 1: // Details
            VStack(alignment: .leading, spacing: 15) {
                if let releaseDate = movie.releaseDate {
                    DetailRow(icon: "calendar", title: "Release Date", value: releaseDate)
                }
                if let duration = movie.duration {
                    DetailRow(icon: "clock", title: "Duration", value: "\(duration) minutes")
                }
                DetailRow(icon: "film", title: "Genre", value: movie.genres.joined(separator: ", "))
                if let language = movie.originalLanguage {
                    DetailRow(icon: "globe", title: "Original Language", value: language.uppercased())
                }
                DetailRow(icon: "star.fill", title: "Average Rating", value: String(format: "%.1f/10", movie.rating))
                
                if let budget = movie.budget, budget > 0 {
                    DetailRow(icon: "dollarsign.circle", title: "Budget", value: "$\(budget.formatted())")
                }
                
                if let revenue = movie.revenue, revenue > 0 {
                    DetailRow(icon: "chart.bar", title: "Revenue", value: "$\(revenue.formatted())")
                }
            }
            .transition(.opacity)
            
        case 2: // Watch
            watchProvidersSection
            
        case 3: // Reviews (Rotten Tomatoes)
            if movieDetailsViewModel.isLoadingRottenTomatoes {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(.white)
                    Spacer()
                }
                .frame(height: 200)
            } else if let rtData = movieDetailsViewModel.rottenTomatoesData, rtData.rottenTomatoesScore > 0 || rtData.audienceScore > 0 || !rtData.reviews.isEmpty {
                RottenTomatoesView(rottenTomatoesData: rtData)
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.title)
                        .foregroundColor(.gray)
                    Text("Aucune critique disponible")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            
        case 4: // Similar
            VStack(alignment: .leading, spacing: 15) {
                Text("Similar Movies")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                if similarMoviesViewModel.isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                            .tint(.white)
                        Spacer()
                    }
                    .frame(height: 200)
                } else if let errorMessage = similarMoviesViewModel.errorMessage {
                    VStack(spacing: 10) {
                        Image(systemName: "exclamationmark.circle")
                            .font(.title)
                            .foregroundColor(.red)
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                } else if similarMoviesViewModel.similarMovies.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "film")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.5))
                        Text("No similar movies found")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(similarMoviesViewModel.similarMovies, id: \.id) { similarMovie in
                                NavigationLink(destination: MovieDetailView(movie: similarMovie)) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        if let posterUrl = similarMovie.posterUrl, let url = URL(string: posterUrl) {
                                            AsyncImage(url: url) { phase in
                                                switch phase {
                                                case .success(let image):
                                                    image
                                                        .resizable()
                                                        .scaledToFill()
                                                        .frame(width: 120, height: 180)
                                                        .cornerRadius(10)
                                                        .clipped()
                                                case .empty:
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .fill(Color.gray.opacity(0.3))
                                                        .frame(width: 120, height: 180)
                                                        .overlay(ProgressView().tint(.white.opacity(0.5)))
                                                default:
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .fill(Color.gray.opacity(0.3))
                                                        .frame(width: 120, height: 180)
                                                        .overlay(Image(systemName: "film").font(.title2).foregroundColor(.white.opacity(0.5)))
                                                }
                                            }
                                        }
                                        Text(similarMovie.title)
                                            .font(.caption2)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                            .lineLimit(2)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, -16)
                        .padding(.leading, 16)
                    }
                }
            }
            
        default:
            VStack(alignment: .leading, spacing: 15) {
                Text("Similar Movies")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                if similarMoviesViewModel.isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                            .tint(.white)
                        Spacer()
                    }
                    .frame(height: 200)
                } else if let errorMessage = similarMoviesViewModel.errorMessage {
                    VStack(spacing: 10) {
                        Image(systemName: "exclamationmark.circle")
                            .font(.title)
                            .foregroundColor(.red)
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                } else if similarMoviesViewModel.similarMovies.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "film")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.5))
                        Text("No similar movies found")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(similarMoviesViewModel.similarMovies, id: \.id) { similarMovie in
                                NavigationLink(destination: MovieDetailView(movie: similarMovie)) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        // Poster
                                        if let posterUrl = similarMovie.posterUrl, let url = URL(string: posterUrl) {
                                            AsyncImage(url: url) { phase in
                                                switch phase {
                                                case .success(let image):
                                                    image
                                                        .resizable()
                                                        .scaledToFill()
                                                        .frame(width: 120, height: 180)
                                                        .cornerRadius(10)
                                                        .clipped()
                                                case .empty:
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .fill(Color.gray.opacity(0.3))
                                                        .frame(width: 120, height: 180)
                                                        .overlay(
                                                            ProgressView()
                                                                .tint(.white.opacity(0.5))
                                                        )
                                                default:
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .fill(Color.gray.opacity(0.3))
                                                        .frame(width: 120, height: 180)
                                                        .overlay(
                                                            Image(systemName: "film")
                                                                .font(.title2)
                                                                .foregroundColor(.white.opacity(0.5))
                                                        )
                                                }
                                            }
                                        } else {
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color.gray.opacity(0.3))
                                                .frame(width: 120, height: 180)
                                                .overlay(
                                                    Image(systemName: "film")
                                                        .font(.title2)
                                                        .foregroundColor(.white.opacity(0.5))
                                                )
                                        }
                                        
                                        // Title
                                        Text(movie.title)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                            .lineLimit(2)              // ⬅️ empêche le texte de dépasser
                                            .frame(height: 40)         // ⬅️ fixe la hauteur pour aligner les films

                                        
                                        // Rating
                                        HStack(spacing: 4) {
                                            Image(systemName: "star.fill")
                                                .font(.caption2)
                                                .foregroundColor(.yellow)
                                            Text(String(format: "%.1f", similarMovie.rating))
                                                .font(.caption2)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.white.opacity(0.9))
                                        }
                                    }
                                    .frame(width: 120)
                                }
                            }
                        }
                    }
                }
            }
            .transition(.opacity)
        }
    }
    
    // MARK: - Watch Providers Section
    private var watchProvidersSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 10) {
                Image(systemName: "play.tv.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                
                Text("Où regarder")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            if movieDetailsViewModel.isLoadingProviders {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(.white)
                    Spacer()
                }
                .frame(height: 150)
            } else if let providers = movieDetailsViewModel.watchProviders {
                // Streaming (Flatrate)
                if !providers.flatrate.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 10) {
                            Image(systemName: "play.circle.fill")
                                .font(.title3)
                                .foregroundColor(.green)
                            Text("Streaming")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(providers.flatrate) { provider in
                                    WatchProviderCard(provider: provider)
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                }
                
                // Rent
                if !providers.rent.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 10) {
                            Image(systemName: "dollarsign.circle.fill")
                                .font(.title3)
                                .foregroundColor(.orange)
                            Text("Location")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(providers.rent) { provider in
                                    let isLowestPrice = isLowestPriceProvider(provider, in: providers.rent)
                                    WatchProviderCard(
                                        provider: provider,
                                        showPrice: true,
                                        priceType: "rent",
                                        isLowestPrice: isLowestPrice
                                    )
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                }
                
                // Buy
                if !providers.buy.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 10) {
                            Image(systemName: "cart.fill")
                                .font(.title3)
                                .foregroundColor(.blue)
                            Text("Achat")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(providers.buy) { provider in
                                    let isLowestPrice = isLowestPriceProvider(provider, in: providers.buy)
                                    WatchProviderCard(
                                        provider: provider,
                                        showPrice: true,
                                        priceType: "buy",
                                        isLowestPrice: isLowestPrice
                                    )
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                }
                
                if providers.flatrate.isEmpty && providers.rent.isEmpty && providers.buy.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "tv.slash")
                            .font(.system(size: 48))
                            .foregroundColor(.white.opacity(0.5))
                        Text("Aucune plateforme disponible")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundColor(.white.opacity(0.5))
                    Text("Impossible de charger les plateformes")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            }
        }
        .transition(.opacity)
    }
}

// MARK: - Watch Provider Card
struct WatchProviderCard: View {
    let provider: WatchProvider
    let showPrice: Bool
    let priceType: String?
    let isLowestPrice: Bool
    
    @State private var isAnimating = false
    
    init(provider: WatchProvider, showPrice: Bool = false, priceType: String? = nil, isLowestPrice: Bool = false) {
        self.provider = provider
        self.showPrice = showPrice
        self.priceType = priceType
        self.isLowestPrice = isLowestPrice
    }
    
    var body: some View {
        Button(action: {
            openProviderLink()
        }) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 10) {
                    // Logo container with fixed size for alignment
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 80, height: 80)
                        
                        if let logoUrl = provider.logoUrl, let url = URL(string: logoUrl) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 70, height: 70)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                case .empty:
                                    ProgressView()
                                        .tint(.white.opacity(0.5))
                                default:
                                    Image(systemName: "tv")
                                        .font(.system(size: 28))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                            }
                        } else {
                            Image(systemName: "tv")
                                .font(.system(size: 28))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                    
                    // Provider name with fixed height for perfect alignment
                    Text(provider.name)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .frame(width: 80, height: showPrice ? 24 : 32)
                        .fixedSize(horizontal: false, vertical: false)
                    
                    // Price display
                    if showPrice {
                        if let price = provider.displayPrice {
                            HStack(spacing: 4) {
                                Image(systemName: priceType == "rent" ? "dollarsign.circle.fill" : "cart.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(isLowestPrice ? .yellow : .green)
                                Text(price)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(isLowestPrice ? .yellow : .green)
                            }
                            .frame(height: 16)
                        } else {
                            HStack(spacing: 4) {
                                Image(systemName: priceType == "rent" ? "dollarsign.circle.fill" : "cart.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.orange)
                                Text("Voir prix")
                                    .font(.system(size: 9, weight: .medium))
                                    .foregroundColor(.orange.opacity(0.9))
                            }
                            .frame(height: 16)
                        }
                    }
                }
                .frame(width: 90, height: showPrice ? 130 : 130)
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
                
                // "Meilleur prix" badge with enhanced animation
                if isLowestPrice && showPrice {
                    VStack(spacing: 1) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text("Meilleur")
                            .font(.system(size: 8, weight: .bold))
                        Text("prix")
                            .font(.system(size: 8, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(width: 42, height: 42)
                    .background(
                        ZStack {
                            // Outer pulsing circle
                            Circle()
                                .stroke(Color.yellow.opacity(isAnimating ? 0.3 : 0.0), lineWidth: 2)
                                .scaleEffect(isAnimating ? 1.3 : 1.0)
                            
                            // Main circle with gradient
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [.yellow, .orange]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                        }
                    )
                    .offset(x: 15, y: -15)
                    .scaleEffect(isAnimating ? 1.15 : 1.0)
                    .shadow(color: .yellow.opacity(isAnimating ? 1.0 : 0.5), radius: isAnimating ? 12 : 6, x: 0, y: isAnimating ? 4 : 2)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            if isLowestPrice {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    isAnimating = true
                }
            }
        }
    }
    
    private func openProviderLink() {
        // Open the provider-specific link (not TMDB)
        if let platformLink = provider.platformLink, !platformLink.isEmpty {
            if let url = URL(string: platformLink) {
                UIApplication.shared.open(url)
                return
            }
        }
        
        // Fallback: Try deep link to app
        if let deepLink = provider.deepLinkUrl {
            if UIApplication.shared.canOpenURL(deepLink) {
                UIApplication.shared.open(deepLink)
                return
            }
        }
    }
}

// MARK: - Helper Functions
private func isLowestPriceProvider(_ provider: WatchProvider, in providers: [WatchProvider]) -> Bool {
    guard let providerPrice = provider.price else { return false }
    guard let providerValue = Double(providerPrice) else { return false }
    
    for otherProvider in providers {
        guard let otherPrice = otherProvider.price else { continue }
        guard let otherValue = Double(otherPrice) else { continue }
        
        if otherValue < providerValue {
            return false
        }
    }
    
    return true
}

// View for a detail row
struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(.white.opacity(0.7))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Trailer Player View
struct TrailerPlayerView: View {
    let trailer: MovieVideo
    @State private var showPlayer = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bande-annonce")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            if showPlayer {
                // YouTube Player embedded
                ZStack(alignment: .topTrailing) {
                    YouTubeWebView(videoKey: trailer.key)
                        .frame(height: 220)
                        .cornerRadius(12)
                    
                    VStack {
                        Spacer()
                        HStack {
                            // Fallback button to open YouTube
                            Button(action: {
                                if let url = URL(string: trailer.youtubeUrl ?? "https://www.youtube.com/watch?v=\(trailer.key)") {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                Text("Ouvrir sur YouTube")
                                    .font(.caption)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.black.opacity(0.6))
                                    .cornerRadius(8)
                            }
                            .padding(.leading, 8)
                            .padding(.bottom, 8)
                            
                            Spacer()
                        }
                    }
                    
                    // Close button
                    Button(action: {
                        showPlayer = false
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                    }
                    .padding(8)
                }
            } else {
                // Thumbnail with play button
                Button(action: {
                    showPlayer = true
                }) {
                    ZStack(alignment: .bottomLeading) {
                        // Thumbnail
                        if let thumbnailUrl = trailer.thumbnailUrl, let url = URL(string: thumbnailUrl) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 200)
                                        .clipped()
                                default:
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(height: 200)
                                }
                            }
                        } else {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 200)
                        }
                        
                        // Overlay
                        Rectangle()
                            .fill(Color.black.opacity(0.3))
                            .frame(height: 200)
                        
                        // Play button
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.white)
                        
                        // Trailer name
                        VStack(alignment: .leading, spacing: 4) {
                            Text(trailer.name)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.clear, Color.black.opacity(0.8)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                    .cornerRadius(12)
                }
            }
        }
    }
}

// MARK: - YouTube WebView
struct YouTubeWebView: UIViewRepresentable {
    let videoKey: String
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.preferences.javaScriptEnabled = true
        configuration.allowsAirPlayForMediaPlayback = true
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .black
        
        // Use youtube-nocookie.com for better embedding support
        let embedUrl = "https://www.youtube-nocookie.com/embed/\(videoKey)?autoplay=1&rel=0&modestbranding=1&playsinline=1&enablejsapi=1&controls=1&fs=1&iv_load_policy=3&origin=https://www.youtube.com"
        
        // Load HTML with iframe instead of direct embed URL
        let htmlString = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
            <style>
                * { margin: 0; padding: 0; box-sizing: border-box; }
                html, body { width: 100%; height: 100%; overflow: hidden; background: #000; }
                iframe { width: 100%; height: 100%; border: none; display: block; position: absolute; top: 0; left: 0; }
            </style>
        </head>
        <body>
            <iframe 
                src="\(embedUrl)" 
                frameborder="0" 
                allow="autoplay; encrypted-media; fullscreen; picture-in-picture" 
                allowfullscreen>
            </iframe>
        </body>
        </html>
        """
        
        webView.loadHTMLString(htmlString, baseURL: URL(string: "https://www.youtube-nocookie.com"))
        
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        // No update needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Video loaded successfully
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("❌ YouTube WebView error: \(error.localizedDescription)")
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("❌ YouTube WebView provisional error: \(error.localizedDescription)")
        }
    }
}

// Preview
struct MovieDetailView_Previews: PreviewProvider {
    static var previews: some View {
        MovieDetailView(movie: Movie(
            id: "1",
            title: "Inception",
            overview: "Dom Cobb is an experienced thief, the best in the dangerous art of extraction: his specialty is to appropriate the most precious secrets of an individual, buried deep within their subconscious, while they dream.",
            genres: ["Science-Fiction", "Action", "Thriller", "Adventure"],
            duration: 148,
            releaseDate: "2010-07-15",
            posterPath: "/9gk7adHYeDvHkCSEqAvQNLV5Uge.jpg",
            backdropPath: "/s3TBrRGBYiavz000C1HetQbzqhg.jpg",
            rating: 8.4,
            budget: 160000000,
            revenue: 836836967,
            originalLanguage: "en"
        ))
        .preferredColorScheme(.dark)
    }
}