import SwiftUI

struct AddToWatchlistSheet: View {
    let movie: Movie
    @ObservedObject var watchlistViewModel: WatchlistViewModel
    @Binding var isPresented: Bool
    @State private var showCreateWatchlist = false
    @State private var selectedWatchlistId: String?
    @State private var showCreateForMovie = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                if watchlistViewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else if watchlistViewModel.watchlists.isEmpty {
                    emptyStateView
                } else {
                    List {
                        Button(action: {
                            showCreateForMovie = true
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.cyan)
                                Text("Créer une nouvelle playlist")
                                    .foregroundColor(.white)
                            }
                        }
                        .listRowBackground(Color.white.opacity(0.05))
                        
                        ForEach(watchlistViewModel.watchlists) { watchlist in
                            Button(action: {
                                Task {
                                    let success = await watchlistViewModel.addMovieToWatchlist(
                                        movieId: movie.id,
                                        watchlistId: watchlist.id
                                    )
                                    if success {
                                        isPresented = false
                                    }
                                }
                            }) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(watchlist.name)
                                            .foregroundColor(.white)
                                            .font(.headline)
                                        
                                        if let description = watchlist.description {
                                            Text(description)
                                                .foregroundColor(.white.opacity(0.7))
                                                .font(.caption)
                                        }
                                        
                                        Text("\(watchlist.movies.count) film\(watchlist.movies.count > 1 ? "s" : "")")
                                            .foregroundColor(.white.opacity(0.5))
                                            .font(.caption2)
                                    }
                                    
                                    Spacer()
                                    
                                    if watchlist.movies.contains(where: { $0.movieId == movie.id }) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                    }
                                }
                            }
                            .listRowBackground(Color.white.opacity(0.05))
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Ajouter à la playlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        isPresented = false
                    }
                    .foregroundColor(.white)
                }
            }
            .sheet(isPresented: $showCreateWatchlist) {
                CreateWatchlistSheet(viewModel: watchlistViewModel, isPresented: $showCreateWatchlist)
            }
            .sheet(isPresented: $showCreateForMovie) {
                CreateWatchlistForMovieSheet(
                    movie: movie,
                    viewModel: watchlistViewModel,
                    isPresented: $showCreateForMovie,
                    onSuccess: { isPresented = false }
                )
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 50))
                .foregroundColor(.white.opacity(0.3))
            
            Text("Aucune playlist")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Créez votre première playlist")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
            
            Button(action: { showCreateWatchlist = true }) {
                Text("Créer une playlist")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
            }
        }
    }
}

struct CreateWatchlistForMovieSheet: View {
    let movie: Movie
    @ObservedObject var viewModel: WatchlistViewModel
    @Binding var isPresented: Bool
    let onSuccess: () -> Void
    
    @State private var name = ""
    @State private var description = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Form {
                        Section("Informations") {
                            TextField("Nom de la playlist", text: $name)
                                .textFieldStyle(.roundedBorder)
                            
                            TextField("Description (optionnel)", text: $description, axis: .vertical)
                                .textFieldStyle(.roundedBorder)
                                .lineLimit(3...5)
                        }
                        .listRowBackground(Color.white.opacity(0.05))
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Nouvelle playlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        isPresented = false
                    }
                    .foregroundColor(.white)
                    .disabled(isLoading)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Créer et ajouter") {
                        Task {
                            isLoading = true
                            
                            // Create watchlist
                            await viewModel.createWatchlist(
                                name: name.isEmpty ? "Ma liste" : name,
                                description: description.isEmpty ? nil : description
                            )
                            
                            // Add movie to the newly created watchlist
                            let success = await viewModel.addMovieToWatchlist(
                                movieId: movie.id,
                                watchlistId: nil,
                                watchlistName: name.isEmpty ? "Ma liste" : name
                            )
                            
                            isLoading = false
                            
                            if success {
                                onSuccess()
                                isPresented = false
                            }
                        }
                    }
                    .foregroundColor(.cyan)
                    .disabled(name.isEmpty && description.isEmpty || isLoading)
                }
            }
        }
    }
}

