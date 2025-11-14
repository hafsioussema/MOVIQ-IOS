import SwiftUI

struct SuggestionView: View {
    @StateObject private var viewModel = SuggestionViewModel()
    @State private var showMovieDetail = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        titleSection
                        filtersSection
                        suggestionButton
                        movieContent
                        errorMessage
                    }
                    .padding(.bottom, 110)
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            viewModel.loadSuggestionHistory()
        }
        .onChange(of: viewModel.suggestions.count) { newCount in
            print("📺 Suggestions changed: \(newCount) movies")
        }
    }
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 12) {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title3)
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Instant Suggestion")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("The perfect movie for you, right now")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .padding(.top, 8)
    }
    
    private var filtersSection: some View {
        VStack(spacing: 16) {
            moodSelector
            durationSelector
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    private var moodSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What's your mood?")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.moods, id: \.self) { mood in
                        MoodButton(
                            title: mood == "all" ? "Tous" : mood.capitalized,
                            isSelected: viewModel.selectedMood == mood,
                            action: { viewModel.selectedMood = mood }
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var durationSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Available time")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Text(viewModel.formatDuration(viewModel.availableMinutes))
                    .font(.caption)
                    .foregroundColor(.cyan)
            }
            
            Slider(
                value: Binding(
                    get: { Double(viewModel.availableMinutes) },
                    set: { viewModel.availableMinutes = Int($0) }
                ),
                in: 30...240,
                step: 15
            )
            .tint(.cyan)
            
            HStack {
                Text("30m")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
                Spacer()
                Text("4h")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
            }
        }
    }
    
    private var suggestionButton: some View {
        VStack(spacing: 10) {
            PrimaryButton(title: "Get a suggestion", systemImage: "sparkles", isLoading: viewModel.isLoading, gradient: [Color.purple.opacity(0.98), Color.pink.opacity(0.95)]) {
                viewModel.getQuickSuggestion()
            }
            .disabled(viewModel.isLoading)
            
            Button(action: {
                // TODO: send 'not interested' feedback to backend
            }) {
                HStack {
                    Image(systemName: "hand.thumbsdown")
                    Text("Not interested")
                }
                .frame(maxWidth: .infinity)
                .padding(10)
                .background(.ultraThinMaterial)
                .foregroundColor(.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
            }
        }
        .padding(.horizontal)
    }
    
    private var movieContent: some View {
        Group {
            if viewModel.isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Finding the perfect movie for you...")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity, maxHeight: 200)
                .padding()
            } else if let suggestion = viewModel.suggestion {
                // Top Suggestion with Reason
                VStack(alignment: .leading, spacing: 20) {
                    // Main Suggestion Card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Top Suggestion For You")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        MovieSuggestionCard(suggestion: suggestion)
                        .padding(.horizontal)
                    }
                    
                    // More Like This Carousel
                    if !viewModel.suggestions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("More Like This")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(viewModel.suggestions, id: \.id) { movie in
                                        MovieCarouselCard(movie: movie)
                                    }
                                }
                                .padding(.horizontal)
                            }
                            .frame(height: 280)
                        }
                    }
                }
            } else {
                // Initial State - No movies loaded yet
                VStack(spacing: 12) {
                    Image(systemName: "film")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.4))
                    
                    Text("Press the button to discover a movie")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                }
                .frame(maxHeight: 200)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
                .padding(.horizontal)
            }
        }
    }
    
    
    private var errorMessage: some View {
        Group {
            if let error = viewModel.errorMessage {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.yellow)
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.yellow)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
            }
            
            // History Section
            if !viewModel.historyOfSuggestions.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Suggestion history")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(viewModel.historyOfSuggestions.prefix(5), id: \.movie.id) { suggestion in
                                MovieHistoryCard(suggestion: suggestion)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical)
    }
}

// MARK: - Mood Button
struct MoodButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isSelected ?
                    LinearGradient(
                        colors: [.cyan, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(
                        colors: [.white.opacity(0.1), .white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            isSelected ? Color.cyan : Color.white.opacity(0.2),
                            lineWidth: isSelected ? 2 : 1
                        )
                )
        }
    }
}

// MARK: - Movie Suggestion Card
struct MovieSuggestionCard: View {
    let suggestion: QuickSuggestion
    
    var body: some View {
        NavigationLink(destination: MovieDetailView(movie: suggestion.movie)) {
            VStack(alignment: .leading, spacing: 12) {
                // Poster
                if let posterUrl = suggestion.movie.posterUrl, let url = URL(string: posterUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(height: 260)
                                .frame(maxWidth: .infinity)
                                .cornerRadius(14)
                                .clipped()
                                .overlay(
                                    LinearGradient(
                                        colors: [Color.black.opacity(0.0), Color.black.opacity(0.35)],
                                        startPoint: .center,
                                        endPoint: .bottom
                                    )
                                    .cornerRadius(14)
                                )
                                .shadow(color: Color.black.opacity(0.4), radius: 12, x: 0, y: 8)
                        case .empty:
                            ProgressView()
                                .frame(height: 260)
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.04))
                                .cornerRadius(14)
                        case .failure(_):
                            Image(systemName: "film")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 160)
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.04))
                                .cornerRadius(14)
                        @unknown default:
                            Image(systemName: "film")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 160)
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.04))
                                .cornerRadius(14)
                        }
                    }
                }
                
                // Info
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(suggestion.movie.title)
                                .font(.headline)
                                .foregroundColor(.white)
                                .lineLimit(2)
                            
                            HStack(spacing: 8) {
                                HStack(spacing: 2) {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                        .font(.caption)
                                    Text(String(format: "%.1f", suggestion.movie.rating))
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                
                                Text("•")
                                    .foregroundColor(.white.opacity(0.5))
                                
                                Text("\(suggestion.movie.duration)m")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(Int(suggestion.matchPercentage))%")
                                .font(.headline)
                                .foregroundColor(.cyan)
                            
                            Text("Match")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    
                    Text(suggestion.reason)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                    
                    HStack(spacing: 8) {
                        ForEach(suggestion.movie.genre.prefix(3), id: \.self) { genre in
                            Text(genre)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.1))
                                .foregroundColor(.white.opacity(0.8))
                                .cornerRadius(6)
                        }
                    }
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
            }
            }
            .buttonStyle(PlainButtonStyle())
            .transition(.opacity)
            .animation(.easeInOut, value: suggestion.id)
        }
    }


// MARK: - Movie History Card
struct MovieHistoryCard: View {
    let suggestion: QuickSuggestion
    
    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            // Conteneur de l'image avec hauteur fixe
            ZStack {
                if let posterUrl = suggestion.movie.posterUrl, let url = URL(string: posterUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 140)
                                .clipped()
                        case .empty:
                            placeholderView
                        case .failure(_):
                            placeholderView
                        @unknown default:
                            placeholderView
                        }
                    }
                } else {
                    placeholderView
                }
            }
            .frame(width: 100, height: 140)
            .cornerRadius(8)
            .clipped()
            
            // Titre avec hauteur fixe pour assurer l'alignement
            Text(suggestion.movie.title)
                .font(.caption)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 100, height: 36, alignment: .top) // Hauteur fixe pour 2 lignes
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: 100, height: 190) // Hauteur totale fixe pour toutes les cartes
    }
    
    private var placeholderView: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.white.opacity(0.1))
            .overlay(
                Image(systemName: "film")
                    .foregroundColor(.white.opacity(0.5))
            )
    }
}

// MARK: - Movie List Card
struct MovieListCard: View {
    let movie: Movie
    
    var body: some View {
        HStack(spacing: 12) {
            if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 90)
                            .cornerRadius(8)
                            .clipped()
                    case .empty:
                        ProgressView()
                            .frame(width: 60, height: 90)
                            .background(Color.white.opacity(0.04))
                            .cornerRadius(8)
                    case .failure(_):
                        Image(systemName: "film")
                            .frame(width: 60, height: 90)
                            .background(Color.white.opacity(0.04))
                            .cornerRadius(8)
                    @unknown default:
                        Image(systemName: "film")
                            .frame(width: 60, height: 90)
                            .background(Color.white.opacity(0.04))
                            .cornerRadius(8)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                HStack(spacing: 8) {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption2)
                        Text(String(format: "%.1f", movie.rating))
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Text("\(movie.duration)m")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                HStack(spacing: 4) {
                    ForEach(movie.genre.prefix(2), id: \.self) { genre in
                        Text(genre)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.cyan.opacity(0.2))
                            .foregroundColor(.cyan)
                            .cornerRadius(4)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(12)
        .background(Color.white.opacity(0.06))
        .cornerRadius(10)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
    }
}

// MARK: - Movie Carousel Card
struct MovieCarouselCard: View {
    let movie: Movie
    
    var body: some View {
        NavigationLink(destination: MovieDetailView(movie: movie)) {
            VStack(alignment: .leading, spacing: 10) {
                // Poster
                if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 200)
                                .cornerRadius(12)
                                .clipped()
                                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                        case .empty:
                            ProgressView()
                                .frame(width: 150, height: 200)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                        case .failure(_):
                            Image(systemName: "film")
                                .frame(width: 150, height: 200)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                        @unknown default:
                            Image(systemName: "film")
                                .frame(width: 150, height: 200)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                        }
                    }
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(movie.title)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .frame(width: 150)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption2)
                        Text(String(format: "%.1f", movie.rating))
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text("•")
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("\(movie.duration)m")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
            .frame(width: 150)
            .buttonStyle(PlainButtonStyle()) // Pour éviter les effets de bouton par défaut
        }
    }
}

#Preview {
    NavigationStack {
        SuggestionView()
    }
}
