import SwiftUI

struct WatchlistView: View {
    @StateObject private var viewModel = WatchlistViewModel()
    @State private var showCreateWatchlist = false
    @State private var newWatchlistName = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                if viewModel.isLoading && viewModel.watchlists.isEmpty {
                    ProgressView()
                        .tint(.white)
                } else if viewModel.watchlists.isEmpty {
                    emptyStateView
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            ForEach(viewModel.watchlists) { watchlist in
                                WatchlistCard(watchlist: watchlist, viewModel: viewModel)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Mes Playlists")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showCreateWatchlist = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                    }
                }
            }
            .sheet(isPresented: $showCreateWatchlist) {
                CreateWatchlistSheet(viewModel: viewModel, isPresented: $showCreateWatchlist)
            }
            .onAppear {
                Task {
                    await viewModel.loadWatchlists()
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.3))
            
            Text("Aucune playlist")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Créez votre première playlist pour sauvegarder vos films à regarder plus tard")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: { showCreateWatchlist = true }) {
                Text("Créer une playlist")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: 200)
                    .background(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
            }
            .padding(.top)
        }
    }
}

struct WatchlistCard: View {
    let watchlist: Watchlist
    @ObservedObject var viewModel: WatchlistViewModel
    @State private var showDeleteAlert = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(watchlist.name)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if let description = watchlist.description {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Text("\(watchlist.movies.count) film\(watchlist.movies.count > 1 ? "s" : "")")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                if !watchlist.isDefault {
                    Button(action: { showDeleteAlert = true }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }
            }
            
            if watchlist.movies.isEmpty {
                Text("Aucun film dans cette playlist")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.vertical, 8)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(watchlist.movies.prefix(5)) { watchlistMovie in
                            NavigationLink(destination: MovieDetailView(movie: watchlistMovie.movie)) {
                                if let posterUrl = watchlistMovie.movie.posterUrl, let url = URL(string: posterUrl) {
                                    AsyncImage(url: url) { phase in
                                        switch phase {
                                        case .success(let image):
                                            image
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 80, height: 120)
                                                .cornerRadius(8)
                                                .clipped()
                                        default:
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(Color.white.opacity(0.1))
                                                .frame(width: 80, height: 120)
                                        }
                                    }
                                } else {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.white.opacity(0.1))
                                        .frame(width: 80, height: 120)
                                }
                            }
                        }
                        
                        if watchlist.movies.count > 5 {
                            NavigationLink(destination: WatchlistDetailView(watchlist: watchlist, viewModel: viewModel)) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.1))
                                    .frame(width: 80, height: 120)
                                    .overlay(
                                        Text("+\(watchlist.movies.count - 5)")
                                            .font(.caption)
                                            .foregroundColor(.white)
                                    )
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
        .alert("Delete playlist", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                Task {
                    await viewModel.deleteWatchlist(watchlistId: watchlist.id)
                }
            }
        } message: {
            Text("Êtes-vous sûr de vouloir supprimer cette playlist ?")
        }
    }
}

struct CreateWatchlistSheet: View {
    @ObservedObject var viewModel: WatchlistViewModel
    @Binding var isPresented: Bool
    @State private var name = ""
    @State private var description = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Nom de la playlist")) {
                    TextField("Ma playlist", text: $name)
                }
                
                Section(header: Text("Description (optionnel)")) {
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Nouvelle playlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Créer") {
                        Task {
                            let success = await viewModel.createWatchlist(
                                name: name.isEmpty ? "Ma playlist" : name,
                                description: description.isEmpty ? nil : description
                            )
                            if success {
                                isPresented = false
                            }
                        }
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

struct WatchlistDetailView: View {
    let watchlist: Watchlist
    @ObservedObject var viewModel: WatchlistViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(watchlist.movies) { watchlistMovie in
                    NavigationLink(destination: MovieDetailView(movie: watchlistMovie.movie)) {
                        HStack(spacing: 12) {
                            if let posterUrl = watchlistMovie.movie.posterUrl, let url = URL(string: posterUrl) {
                                AsyncImage(url: url) { phase in
                                    switch phase {
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 60, height: 90)
                                            .cornerRadius(8)
                                            .clipped()
                                    default:
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.white.opacity(0.1))
                                            .frame(width: 60, height: 90)
                                    }
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(watchlistMovie.movie.title)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                
                                Text("Ajouté le \(formatDate(watchlistMovie.addedAt))")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                Task {
                                    await viewModel.removeMovieFromWatchlist(
                                        movieId: watchlistMovie.movieId,
                                        watchlistId: watchlist.id
                                    )
                                }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.red)
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle(watchlist.name)
        .navigationBarTitleDisplayMode(.large)
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .medium
            displayFormatter.locale = Locale(identifier: "fr_FR")
            return displayFormatter.string(from: date)
        }
        return dateString
    }
}

