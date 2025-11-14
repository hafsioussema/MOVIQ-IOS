import SwiftUI

struct SuggestionView: View {
    @StateObject private var viewModel = SuggestionViewModel()
    @State private var showMovieDetail = false
    
    var body: some View {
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
    }
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("🎬 Suggestion Instantanée")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text("Un film parfait pour toi, ici et maintenant")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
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
            Text("Quelle est ton humeur ?")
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
                Text("Temps disponible")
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
            PrimaryButton(title: "Obtenir une suggestion", systemImage: "sparkles", isLoading: viewModel.isLoading, gradient: [Color.purple.opacity(0.98), Color.pink.opacity(0.95)]) {
                viewModel.getQuickSuggestion()
            }
            .disabled(viewModel.isLoading)
            
            HStack(spacing: 10) {
                Button(action: {
                    // TODO: envoyer un feedback 'pas intéressé' au backend
                }) {
                    HStack {
                        Image(systemName: "hand.thumbsdown")
                        Text("Pas intéressé")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)
                    .background(.ultraThinMaterial)
                    .foregroundColor(.white.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
                }
                
                Button(action: {
                    if !viewModel.isLoading { viewModel.getQuickSuggestion() }
                }) {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("Autre suggestion")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)
                    .background(LinearGradient(colors: [Color.cyan.opacity(0.9), Color.blue.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: Color.blue.opacity(0.18), radius: 8, x: 0, y: 4)
                }
                .disabled(viewModel.isLoading)
            }
        }
        .padding(.horizontal)
    }
    
    private var movieContent: some View {
        Group {
            if let suggestion = viewModel.suggestion {
                MovieSuggestionCard(
                    suggestion: suggestion,
                    showDetail: $showMovieDetail
                )
                .padding(.horizontal)
            } else if !viewModel.isLoading {
                VStack(spacing: 12) {
                    Image(systemName: "film")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.4))
                    
                    Text("Appuie sur le bouton pour découvrir un film")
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
                    Text("Historique de tes suggestions")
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
    @Binding var showDetail: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Poster
            if let url = URL(string: suggestion.movie.posterUrl) {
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
        .onTapGesture {
            showDetail = true
        }
    }
}

// MARK: - Movie History Card
struct MovieHistoryCard: View {
    let suggestion: QuickSuggestion
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let url = URL(string: suggestion.movie.posterUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 140)
                                .cornerRadius(8)
                                .clipped()
                        case .empty:
                            ProgressView()
                                .frame(width: 100, height: 140)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(8)
                        case .failure(_):
                            Image(systemName: "film")
                                .frame(width: 100, height: 140)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(8)
                        @unknown default:
                            Image(systemName: "film")
                                .frame(width: 100, height: 140)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
            }
            
            Text(suggestion.movie.title)
                .font(.caption)
                .foregroundColor(.white)
                .lineLimit(2)
                .frame(width: 100)
        }
    }
}

#Preview {
    NavigationStack {
        SuggestionView()
    }
}
