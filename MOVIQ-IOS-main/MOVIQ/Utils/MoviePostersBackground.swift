//
//  MoviePostersBackground.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  Animated movie posters background for onboarding and login
//

import SwiftUI

/// Affichage animé d'affiches de films en arrière-plan
struct MoviePostersBackground: View {
    @State private var offset1: CGFloat = 0
    @State private var offset2: CGFloat = 0
    @State private var offset3: CGFloat = 0
    
    let posterURLs: [String] = [
        // Affiches de films populaires (exemples - à remplacer par vraies URLs)
        "https://image.tmdb.org/t/p/w500/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg", // Oppenheimer
        "https://image.tmdb.org/t/p/w500/qNBAXBIQlnOThrVvA6mA2B5ggV6.jpg", // Dune
        "https://image.tmdb.org/t/p/w500/r2J02Z2OpNTctfOSN1Ydgii51I3.jpg", // Interstellar
        "https://image.tmdb.org/t/p/w500/9Gtg2DzBhmYamXBS1hKAhiwbBKS.jpg", // Inception
        "https://image.tmdb.org/t/p/w500/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg", // Fight Club
        "https://image.tmdb.org/t/p/w500/3bhkrj58Vtu7enYsRolD1fZdja1.jpg", // The Godfather
        "https://image.tmdb.org/t/p/w500/q6y0Go1tsGEsmtFryDOJo3dEmqu.jpg", // The Shawshank Redemption
        "https://image.tmdb.org/t/p/w500/rCzpDGLbOoPwLjy3OAm5NUPOTrC.jpg", // The Dark Knight
        "https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg", // Pulp Fiction
        "https://image.tmdb.org/t/p/w500/nMKdUUepR0i5zn0y1T4CsSB5chy.jpg", // Joker
        "https://image.tmdb.org/t/p/w500/ym1dxyOk4jFcSl4Q2zmRrA5BEEN.jpg", // Parasite
        "https://image.tmdb.org/t/p/w500/xBHvZcjRiWyobQ9kxBhO6B2dtRI.jpg", // Avatar
    ]
    
    var body: some View {
        ZStack {
            // Fond noir de base
            Color.black
                .ignoresSafeArea()
            
            // Trois colonnes d'affiches défilantes
            HStack(spacing: 0) {
                // Colonne 1 (gauche) - défilement vers le haut
                PosterColumn(
                    posters: Array(posterURLs[0..<4]),
                    offset: offset1,
                    direction: .up
                )
                
                // Colonne 2 (centre) - défilement vers le bas
                PosterColumn(
                    posters: Array(posterURLs[4..<8]),
                    offset: offset2,
                    direction: .down
                )
                
                // Colonne 3 (droite) - défilement vers le haut
                PosterColumn(
                    posters: Array(posterURLs[8..<12]),
                    offset: offset3,
                    direction: .up
                )
            }
            .blur(radius: 8) // Flou pour effet de profondeur
            .opacity(0.3) // Réduit encore plus l'opacité pour meilleure lisibilité
            
            // Gradient overlay pour fondre avec le contenu
            LinearGradient(
                colors: [
                    Color.black.opacity(0.8),
                    Color.black.opacity(0.6),
                    Color.black.opacity(0.8)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Gradient latéral pour meilleure lisibilité
            HStack(spacing: 0) {
                LinearGradient(
                    colors: [Color.black.opacity(0.8), Color.clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 80)
                
                Spacer()
                
                LinearGradient(
                    colors: [Color.clear, Color.black.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 80)
            }
            .ignoresSafeArea()
        }
        .onAppear {
            startAnimations()
        }
    }
    
    private func startAnimations() {
        // Animation lente et continue pour chaque colonne
        withAnimation(.linear(duration: 40).repeatForever(autoreverses: false)) {
            offset1 = -1000
        }
        
        withAnimation(.linear(duration: 35).repeatForever(autoreverses: false)) {
            offset2 = 1000
        }
        
        withAnimation(.linear(duration: 45).repeatForever(autoreverses: false)) {
            offset3 = -1000
        }
    }
}

// MARK: - Poster Column
struct PosterColumn: View {
    let posters: [String]
    let offset: CGFloat
    let direction: ScrollDirection
    
    enum ScrollDirection {
        case up, down
    }
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<3) { repetition in
                ForEach(posters, id: \.self) { url in
                    AsyncImage(url: URL(string: url)) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(2/3, contentMode: .fill)
                                .frame(width: 120, height: 180)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .shadow(color: .black.opacity(0.5), radius: 8)
                        case .failure(_):
                            placeholderPoster
                        case .empty:
                            placeholderPoster
                        @unknown default:
                            placeholderPoster
                        }
                    }
                }
            }
        }
        .offset(y: direction == .up ? offset : -offset)
    }
    
    private var placeholderPoster: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(
                LinearGradient(
                    colors: [
                        Color.primaryPurple.opacity(0.3), 
                        Color.blue.opacity(0.2)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 120, height: 180)
            .overlay(
                Image(systemName: "film")
                    .font(.system(size: 40))
                    .foregroundColor(.white.opacity(0.5))
            )
    }
}

// MARK: - Enhanced Background with Purple Gradient
struct MoviePostersBackgroundWithGradient: View {
    var body: some View {
        ZStack {
            // Affiches de films en arrière-plan
            MoviePostersBackground()
            
            // Gradient violet signature MOVIQ
            LinearGradient(
                colors: [
                    Color.black.opacity(0.6),
                    Color.primaryPurple.opacity(0.3),
                    Color.black.opacity(0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
    }
}

#Preview("Movie Posters Background") {
    MoviePostersBackground()
}

#Preview("With Purple Gradient") {
    MoviePostersBackgroundWithGradient()
}
