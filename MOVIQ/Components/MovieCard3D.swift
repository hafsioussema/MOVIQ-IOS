import SwiftUI

// MARK: - 3D Movie Card Component
// Vision Pro style card with parallax, rotation, and volumetric shadow

struct MovieCard3D: View {
    let movie: Movie
    let isActive: Bool
    let onDragChanged: (CGFloat) -> Void
    let onDragEnded: (CGFloat) -> Void
    
    @State private var rotation3D: Double = 0
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 1.0
    @State private var yOffset: CGFloat = 0
    @State private var shadowOpacity: Double = 0.3
    
    let cardWidth = AIRouletteDesignTokens.Sizes.cardWidth
    let cardHeight = AIRouletteDesignTokens.Sizes.cardHeight
    
    var body: some View {
        ZStack {
            // MARK: - Volumetric Shadow
            RoundedRectangle(cornerRadius: AIRouletteDesignTokens.Sizes.cardCornerRadius)
                .fill(Color.black.opacity(shadowOpacity))
                .frame(width: cardWidth, height: cardHeight)
                .offset(y: 15)
                .blur(radius: 20)
            
            // MARK: - Card Background
            RoundedRectangle(cornerRadius: AIRouletteDesignTokens.Sizes.cardCornerRadius)
                .fill(AIRouletteDesignTokens.Gradients.cardGradient)
                .frame(width: cardWidth, height: cardHeight)
                .overlay(
                    RoundedRectangle(cornerRadius: AIRouletteDesignTokens.Sizes.cardCornerRadius)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    AIRouletteDesignTokens.Colors.neonCyan.opacity(0.5),
                                    AIRouletteDesignTokens.Colors.neonPurple.opacity(0.3)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: AIRouletteDesignTokens.Colors.neonPurple.opacity(0.4), radius: 20, x: 0, y: 10)
            
            // MARK: - Movie Poster
            VStack(spacing: 0) {
                // Poster Image
                AsyncImage(url: URL(string: movie.posterUrl ?? "")) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    AIRouletteDesignTokens.Colors.moviqPurple.opacity(0.3),
                                    AIRouletteDesignTokens.Colors.moviqBlue.opacity(0.3)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                            VStack(spacing: 12) {
                                Text(movie.title)
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow)
                                Image(systemName: "film.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow)
                            }
                        }
                        
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .clipped()
                        
                    case .failure:
                        ZStack {
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    AIRouletteDesignTokens.Colors.moviqPurple.opacity(0.3),
                                    AIRouletteDesignTokens.Colors.moviqBlue.opacity(0.3)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                            VStack(spacing: 12) {
                                Text(movie.title)
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow)
                                Image(systemName: "photo.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow)
                            }
                        }
                        
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: cardHeight * 0.65)
                .clipped()
                
                // MARK: - Movie Info
                VStack(alignment: .leading, spacing: 8) {
                    // Title
                    Text(movie.title)
                        .font(.system(size: 16, weight: .bold, design: .default))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    // Rating & Year
                    HStack(spacing: 12) {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                                .foregroundColor(AIRouletteDesignTokens.Colors.neonGold)
                            
                            Text(String(format: "%.1f", movie.rating ?? 0))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        
                        if let releaseYear = movie.releaseDate?.prefix(4) {
                            Text(String(releaseYear))
                                .font(.system(size: 12))
                                .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow.opacity(0.7))
                        }
                        
                        Spacer()
                    }
                    
                    // Genres
                    if !movie.genres.isEmpty {
                        HStack(spacing: 6) {
                            ForEach(movie.genres.prefix(2), id: \.self) { genre in
                                Text(genre)
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(AIRouletteDesignTokens.Colors.neonCyan)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(AIRouletteDesignTokens.Colors.neonCyan.opacity(0.1))
                                    .cornerRadius(4)
                            }
                            
                            Spacer()
                        }
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(width: cardWidth, height: cardHeight)
            .clipped()
            .cornerRadius(AIRouletteDesignTokens.Sizes.cardCornerRadius)
        }
        .frame(width: cardWidth, height: cardHeight)
        .scaleEffect(scale)
        .opacity(opacity)
        .offset(y: yOffset)
        .rotation3DEffect(
            .degrees(rotation3D),
            axis: (x: 0, y: 1, z: 0),
            anchor: .center,
            perspective: 0.8
        )
        .onAppear {
            if isActive {
                animateCardAppearance()
            }
        }
        .onChange(of: isActive) { newValue in
            if newValue {
                animateCardAppearance()
            } else {
                animateCardDisappearance()
            }
        }
    }
    
    // MARK: - Animation Methods
    
    private func animateCardAppearance() {
        withAnimation(AIRouletteDesignTokens.Springs.smoothSpring) {
            scale = 1.0
            opacity = 1.0
            rotation3D = 0
            yOffset = 0
            shadowOpacity = 0.3
        }
    }
    
    private func animateCardDisappearance() {
        withAnimation(AIRouletteDesignTokens.Springs.smoothSpring) {
            scale = 0.85
            opacity = 0.5
            rotation3D = -15
            yOffset = 20
            shadowOpacity = 0.1
        }
    }
}

// MARK: - Movie Card Stack (Multiple Cards)

struct MovieCardStack: View {
    let movies: [Movie]
    let currentIndex: Int
    let onDragChanged: (CGFloat) -> Void
    let onDragEnded: (CGFloat) -> Void
    
    var body: some View {
        ZStack {
            // Background cards (scaled down)
            ForEach(Array(movies.enumerated()), id: \.element.id) { index, movie in
                if index > currentIndex && index <= currentIndex + 2 {
                    MovieCard3D(
                        movie: movie,
                        isActive: false,
                        onDragChanged: { _ in },
                        onDragEnded: { _ in }
                    )
                    .offset(y: CGFloat((index - currentIndex) * 15))
                    .scaleEffect(1.0 - CGFloat(index - currentIndex) * 0.05)
                }
            }
            
            // Active card (front)
            if currentIndex < movies.count {
                MovieCard3D(
                    movie: movies[currentIndex],
                    isActive: true,
                    onDragChanged: onDragChanged,
                    onDragEnded: onDragEnded
                )
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct MovieCard3D_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            AIRouletteDesignTokens.Colors.moviqDark
                .ignoresSafeArea()
            
            MovieCard3D(
                movie: Movie(
                    id: "1",
                    title: "Inception",
                    genres: ["Sci-Fi", "Action"],
                    releaseDate: "2010-07-16",
                    rating: 8.8
                ),
                isActive: true,
                onDragChanged: { _ in },
                onDragEnded: { _ in }
            )
        }
    }
}
#endif
