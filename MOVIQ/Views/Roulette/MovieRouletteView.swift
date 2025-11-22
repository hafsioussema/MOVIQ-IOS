import SwiftUI

struct MovieRouletteView: View {
    @StateObject private var viewModel = RouletteViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showDetails = false
    @State private var selectedMovie: Movie?
    
    var body: some View {
        ZStack {
            // Fond dégradé
            LinearGradient(
                colors: [Color(hex: "6B4CE5"), Color(hex: "1a1a2e")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .font(.title2)
                    }
                    
                    Spacer()
                    
                    Text("Movie Roulette")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Image(systemName: "gearshape")
                            .foregroundColor(.white)
                            .font(.title2)
                    }
                }
                .padding()
                
                // Zone des cartes
                ZStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else if let errorMessage = viewModel.errorMessage, viewModel.currentMovie == nil {
                        // Afficher un message d'erreur avec un bouton pour revenir
                        VStack(spacing: 20) {
                            Image(systemName: "film.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.white.opacity(0.7))
                            
                            Text(errorMessage)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                            
                            Text("Vous avez peut-être swipé tous les films disponibles !")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                            
                            Button(action: {
                                dismiss()
                            }) {
                                Text("Retour")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 32)
                                    .padding(.vertical, 12)
                                    .background(Color(hex: "6B4CE5"))
                                    .cornerRadius(10)
                            }
                            .padding(.top, 20)
                        }
                    } else if let movie = viewModel.currentMovie {
                        // Carte suivante (en arrière)
                        if let nextMovie = viewModel.nextMovie {
                            MovieCard(movie: nextMovie, isActive: false)
                                .scaleEffect(0.95)
                                .opacity(0.7)
                                .offset(y: 20)
                        }
                        
                        // Carte principale
                        MovieCard(movie: movie, isActive: true)
                            .offset(viewModel.swipeOffset)
                            .rotationEffect(.degrees(viewModel.rotationAngle))
                            .gesture(
                                DragGesture(minimumDistance: 10)
                                    .onChanged { value in
                                        // Vérifier que le film est toujours le film actuel avant de mettre à jour
                                        if viewModel.currentMovie?.id == movie.id {
                                            viewModel.updateDragGesture(value)
                                        }
                                    }
                                    .onEnded { value in
                                        // Vérifier que le film est toujours le film actuel avant de traiter le swipe
                                        if viewModel.currentMovie?.id == movie.id {
                                            viewModel.handleSwipeEnd(value, movie: movie)
                                        } else {
                                            // Si le film a changé pendant le drag, réinitialiser
                                            withAnimation(.spring()) {
                                                viewModel.swipeOffset = .zero
                                                viewModel.rotationAngle = 0
                                            }
                                        }
                                    }
                            )
                            .overlay(
                                // Badge LIKE/NOPE
                                Group {
                                    if abs(viewModel.swipeOffset.width) > 50 {
                                        Text(viewModel.swipeOffset.width > 0 ? "LIKE ❤️" : "NOPE 👎")
                                            .font(.title)
                                            .fontWeight(.bold)
                                            .foregroundColor(viewModel.swipeOffset.width > 0 ? .green : .red)
                                            .padding()
                                            .background(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(Color.white.opacity(0.9))
                                            )
                                            .offset(x: viewModel.swipeOffset.width > 0 ? 50 : -50)
                                    }
                                }
                            )
                            .onTapGesture {
                                selectedMovie = movie
                                showDetails = true
                            }
                    } else {
                        Text("Aucun film disponible")
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Actions rapides (optionnel)
                HStack(spacing: 40) {
                    Button(action: {
                        if let movie = viewModel.currentMovie {
                            Task { await viewModel.swipeMovie(movie, action: .dislike) }
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.red)
                    }
                    
                    Button(action: {
                        if let movie = viewModel.currentMovie {
                            selectedMovie = movie
                            showDetails = true
                        }
                    }) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.blue)
                    }
                    
                    Button(action: {
                        if let movie = viewModel.currentMovie {
                            Task { await viewModel.swipeMovie(movie, action: .like) }
                        }
                    }) {
                        Image(systemName: "heart.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green)
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .task {
            await viewModel.loadNextMovie()
        }
        .sheet(isPresented: $showDetails) {
            if let movie = selectedMovie {
                // TODO: Integrer avec MovieDetailView existante
                MovieDetailPlaceholderView(movie: movie)
            }
        }
    }
}

// MARK: - Movie Card Component
struct MovieCard: View {
    let movie: Movie
    let isActive: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Poster
            AsyncImage(url: URL(string: movie.posterUrl ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(ProgressView())
            }
            .frame(width: 320, height: 480)
            .clipped()
            .cornerRadius(20, corners: [.topLeft, .topRight])
            
            // Infos
            VStack(alignment: .leading, spacing: 8) {
                Text(movie.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                HStack {
                    // Genres
                    ForEach(movie.genres.prefix(2), id: \.self) { genre in
                        Text(genre)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    // Rating
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        Text(String(format: "%.1f", movie.rating))
                            .foregroundColor(.white)
                            .font(.caption)
                    }
                }
                
                // Synopsis (tronqué)
                Text(movie.overview)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(2)
            }
            .padding()
            .frame(width: 320)
            .background(Color(hex: "1a1a2e").opacity(0.9))
            .cornerRadius(20, corners: [.bottomLeft, .bottomRight])
        }
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Placeholder pour MovieDetailView
struct MovieDetailPlaceholderView: View {
    let movie: Movie
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(movie.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(movie.overview)
                        .font(.body)
                    
                    Text("Rating: \(String(format: "%.1f", movie.rating))")
                        .font(.subheadline)
                }
                .padding()
            }
            .navigationTitle("Détails")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

