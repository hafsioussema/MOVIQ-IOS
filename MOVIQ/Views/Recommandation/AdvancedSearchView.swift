import SwiftUI

struct AdvancedSearchView: View {
    @StateObject private var viewModel = AdvancedSearchViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showFiltersSheet = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.18),
                    Color(red: 0.06, green: 0.13, blue: 0.38)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header with search bar
                headerView
                
                // Suggestions dropdown
                if viewModel.showSuggestions && !viewModel.suggestions.isEmpty {
                    suggestionsView
                }
                
                // Results
                if viewModel.searchQuery.isEmpty && viewModel.activeFiltersCount == 0 {
                    emptyStateView
                } else {
                    resultsView
                }
            }
        }
        .sheet(isPresented: $showFiltersSheet) {
            FiltersSheetView(
                viewModel: viewModel,
                filters: viewModel.filters,
                onApply: { updatedFilters in
                    viewModel.updateFilters { _ in updatedFilters }
                    showFiltersSheet = false
                    viewModel.performSearch()
                }
            )
        }
        .onChange(of: viewModel.filters) { _ in
            if !viewModel.searchQuery.isEmpty || viewModel.activeFiltersCount > 0 {
                viewModel.performSearch()
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack(spacing: 12) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                
                TextField("Rechercher un film...", text: $viewModel.searchQuery)
                    .foregroundColor(.white)
                    .onChange(of: viewModel.searchQuery) { newValue in
                        viewModel.updateSearchQuery(newValue)
                    }
                
                if !viewModel.searchQuery.isEmpty {
                    Button(action: { viewModel.clearSearch() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(28)
            
            Button(action: { showFiltersSheet = true }) {
                ZStack {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                    
                    if viewModel.activeFiltersCount > 0 {
                        Circle()
                            .fill(Color(red: 0.42, green: 0.3, blue: 0.9))
                            .frame(width: 20, height: 20)
                            .overlay(
                                Text("\(viewModel.activeFiltersCount)")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 8, y: -8)
                    }
                }
                .frame(width: 44, height: 44)
                .background(viewModel.activeFiltersCount > 0 ? Color(red: 0.42, green: 0.3, blue: 0.9) : Color.white.opacity(0.1))
                .clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    // MARK: - Suggestions View
    private var suggestionsView: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(viewModel.suggestions) { suggestion in
                    Button(action: {
                        viewModel.selectSuggestion(suggestion)
                    }) {
                        HStack(spacing: 12) {
                            if let posterUrl = suggestion.posterUrl, let url = URL(string: posterUrl) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Color.gray.opacity(0.3)
                                }
                                .frame(width: 50, height: 50)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(suggestion.title)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                
                                if let releaseDate = suggestion.releaseDate {
                                    Text(String(releaseDate.prefix(4)))
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                    
                    if suggestion.id != viewModel.suggestions.last?.id {
                        Divider()
                            .background(Color.white.opacity(0.1))
                    }
                }
            }
        }
        .frame(maxHeight: 300)
        .background(Color(red: 0.1, green: 0.1, blue: 0.18).opacity(0.95))
        .cornerRadius(16)
        .padding(.horizontal, 16)
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 80))
                .foregroundColor(.white.opacity(0.3))
            
            Text("Recherchez un film")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Text("Utilisez la barre de recherche ou les filtres pour trouver des films")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Results View
    private var resultsView: some View {
        VStack(spacing: 0) {
            // Results header
            HStack {
                Text(viewModel.isSearching ? "Recherche..." : "\(viewModel.totalResults) résultats")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                Spacer()
                
                if viewModel.activeFiltersCount > 0 {
                    Button("Réinitialiser") {
                        viewModel.clearFilters()
                    }
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.42, green: 0.3, blue: 0.9))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14))
                    .foregroundColor(.red)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.red.opacity(0.2))
                    .cornerRadius(12)
                    .padding(.horizontal, 16)
            }
            
            // Movies grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    ForEach(viewModel.searchResults) { movie in
                        NavigationLink(destination: MovieDetailView(movie: movie)) {
                            MovieCard(movie: movie)
                        }
                    }
                    
                    // Load more button
                    if viewModel.hasMorePages {
                        Button(action: { viewModel.loadMoreResults() }) {
                            if viewModel.isLoadingMore {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Charger plus")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color(red: 0.42, green: 0.3, blue: 0.9))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .gridCellColumns(2)
                    }
                }
                .padding(16)
            }
            
            if viewModel.isSearching && viewModel.searchResults.isEmpty {
                ProgressView()
                    .tint(Color(red: 0.42, green: 0.3, blue: 0.9))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

// MARK: - Movie Card
struct MovieCard: View {
    let movie: Movie
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.yellow)
                    
                    Text(String(format: "%.1f", movie.rating))
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(12)
        }
        .background(Color(red: 0.1, green: 0.1, blue: 0.18).opacity(0.8))
        .cornerRadius(16)
    }
}

// MARK: - Filters Sheet
struct FiltersSheetView: View {
    @ObservedObject var viewModel: AdvancedSearchViewModel
    let filters: AdvancedSearchRequest
    let onApply: (AdvancedSearchRequest) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedGenres: Set<MovieGenre>
    @State private var directorQuery: String
    @State private var actorQuery: String = ""
    @State private var selectedActors: Set<String>
    @State private var yearFrom: Double
    @State private var yearTo: Double
    @State private var minRating: Double
    @State private var maxRating: Double
    @State private var minDuration: Double
    @State private var maxDuration: Double
    @State private var sortBy: String
    @State private var sortOrder: String
    
    private let currentYear = Calendar.current.component(.year, from: Date())
    private let minYear = 1900
    private let maxYear: Int
    
    init(viewModel: AdvancedSearchViewModel, filters: AdvancedSearchRequest, onApply: @escaping (AdvancedSearchRequest) -> Void) {
        self.viewModel = viewModel
        self.filters = filters
        self.onApply = onApply
        let currentYear = Calendar.current.component(.year, from: Date())
        
        _selectedGenres = State(initialValue: Set((filters.genres ?? []).compactMap { MovieGenre(rawValue: $0) }))
        _directorQuery = State(initialValue: filters.director ?? "")
        _selectedActors = State(initialValue: Set(filters.actors ?? []))
        _yearFrom = State(initialValue: Double(filters.yearFrom ?? 1900))
        _yearTo = State(initialValue: Double(filters.yearTo ?? currentYear))
        _minRating = State(initialValue: filters.minRating ?? 0.0)
        _maxRating = State(initialValue: filters.maxRating ?? 10.0)
        _minDuration = State(initialValue: Double(filters.minDuration ?? 0))
        _maxDuration = State(initialValue: Double(filters.maxDuration ?? 300))
        _sortBy = State(initialValue: filters.sortBy ?? "popularity")
        _sortOrder = State(initialValue: filters.sortOrder ?? "desc")
        
        self.maxYear = currentYear
    }
    
    private var updatedFilters: AdvancedSearchRequest {
        AdvancedSearchRequest(
            query: filters.query,
            genres: selectedGenres.isEmpty ? nil : Array(selectedGenres.map { $0.rawValue }),
            actors: selectedActors.isEmpty ? nil : Array(selectedActors),
            director: directorQuery.isEmpty ? nil : directorQuery,
            yearFrom: Int(yearFrom),
            yearTo: Int(yearTo),
            minRating: minRating > 0 ? minRating : nil,
            maxRating: maxRating < 10 ? maxRating : nil,
            minDuration: minDuration > 0 ? Int(minDuration) : nil,
            maxDuration: maxDuration < 300 ? Int(maxDuration) : nil,
            countries: filters.countries,
            languages: filters.languages,
            availability: filters.availability,
            minRottenTomatoesScore: filters.minRottenTomatoesScore,
            sortBy: sortBy,
            sortOrder: sortOrder,
            page: filters.page,
            limit: filters.limit
        )
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Genres Section
                    FilterSectionView(title: "Genres", icon: "film.fill") {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(MovieGenre.allCases, id: \.self) { genre in
                                Button(action: {
                                    if selectedGenres.contains(genre) {
                                        selectedGenres.remove(genre)
                                    } else {
                                        selectedGenres.insert(genre)
                                    }
                                }) {
                                    VStack(spacing: 6) {
                                        Image(systemName: genre.icon)
                                            .font(.system(size: 18))
                                        Text(genre.rawValue)
                                            .font(.caption)
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 80)
                                    .foregroundColor(.white)
                                    .background(selectedGenres.contains(genre) ? Color(red: 0.42, green: 0.3, blue: 0.9) : Color.white.opacity(0.1))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(selectedGenres.contains(genre) ? Color(red: 0.42, green: 0.3, blue: 0.9) : Color.clear, lineWidth: 2)
                                    )
                                }
                            }
                        }
                    }
                    
                    // Actors Section
                    FilterSectionView(title: "Acteurs", icon: "person.fill") {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                TextField("Rechercher un acteur...", text: $actorQuery)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(Color.white.opacity(0.15))
                                    .cornerRadius(12)
                                    .foregroundColor(.white)
                                    .accentColor(.white)
                                    .onChange(of: actorQuery) { newValue in
                                        viewModel.searchActor(newValue)
                                    }
                                    .onSubmit {
                                        if !actorQuery.isEmpty && !selectedActors.contains(actorQuery.trimmingCharacters(in: .whitespaces)) {
                                            selectedActors.insert(actorQuery.trimmingCharacters(in: .whitespaces))
                                            actorQuery = ""
                                            viewModel.hideActorSuggestions()
                                        }
                                    }
                                
                                Button(action: {
                                    if !actorQuery.isEmpty && !selectedActors.contains(actorQuery.trimmingCharacters(in: .whitespaces)) {
                                        selectedActors.insert(actorQuery.trimmingCharacters(in: .whitespaces))
                                        actorQuery = ""
                                        viewModel.hideActorSuggestions()
                                    }
                                }) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(actorQuery.isEmpty || selectedActors.contains(actorQuery.trimmingCharacters(in: .whitespaces)) ? Color.white.opacity(0.3) : Color(red: 0.42, green: 0.3, blue: 0.9))
                                }
                                .disabled(actorQuery.isEmpty || selectedActors.contains(actorQuery.trimmingCharacters(in: .whitespaces)))
                            }
                            
                            // Person Suggestions Dropdown - positioned below the text field
                            if viewModel.showActorSuggestions && !viewModel.actorSuggestions.isEmpty {
                                ScrollView {
                                    VStack(spacing: 0) {
                                        ForEach(viewModel.actorSuggestions) { person in
                                            Button(action: {
                                                if !selectedActors.contains(person.name) {
                                                    selectedActors.insert(person.name)
                                                    actorQuery = ""
                                                    viewModel.hideActorSuggestions()
                                                }
                                            }) {
                                                HStack(spacing: 12) {
                                                    if let profileUrl = person.profileUrl, let url = URL(string: profileUrl) {
                                                        AsyncImage(url: url) { image in
                                                            image
                                                                .resizable()
                                                                .aspectRatio(contentMode: .fill)
                                                        } placeholder: {
                                                            Color.gray.opacity(0.3)
                                                        }
                                                        .frame(width: 40, height: 40)
                                                        .clipShape(Circle())
                                                    }
                                                    
                                                    VStack(alignment: .leading, spacing: 2) {
                                                        Text(person.name)
                                                            .font(.system(size: 14, weight: .medium))
                                                            .foregroundColor(.white)
                                                        
                                                        if let knownFor = person.knownFor {
                                                            Text(knownFor)
                                                                .font(.system(size: 12))
                                                                .foregroundColor(.white.opacity(0.6))
                                                        }
                                                    }
                                                    
                                                    Spacer()
                                                }
                                                .padding(12)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                            
                                            if person.id != viewModel.actorSuggestions.last?.id {
                                                Divider()
                                                    .background(Color.white.opacity(0.1))
                                            }
                                        }
                                    }
                                }
                                .background(Color(red: 0.17, green: 0.17, blue: 0.23))
                                .cornerRadius(12)
                                .frame(maxHeight: 200)
                            }
                            
                            if !selectedActors.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(Array(selectedActors), id: \.self) { actor in
                                            HStack(spacing: 6) {
                                                Text(actor)
                                                    .font(.caption)
                                                Button(action: {
                                                    selectedActors.remove(actor)
                                                }) {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .font(.system(size: 14))
                                                }
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color(red: 0.42, green: 0.3, blue: 0.9))
                                            .foregroundColor(.white)
                                            .cornerRadius(16)
                                        }
                                    }
                                }
                                .padding(.top, 8)
                            }
                        }
                    }
                    
                    // Director Section
                    FilterSectionView(title: "Réalisateur", icon: "person.crop.square.fill") {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                TextField("Nom du réalisateur...", text: $directorQuery)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(Color.white.opacity(0.15))
                                    .cornerRadius(12)
                                    .foregroundColor(.white)
                                    .accentColor(.white)
                                    .onChange(of: directorQuery) { newValue in
                                        viewModel.searchDirector(newValue)
                                    }
                                    .onSubmit {
                                        if !directorQuery.isEmpty {
                                            viewModel.hideDirectorSuggestions()
                                            // Fermer le clavier
                                            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                        }
                                    }
                                
                                Button(action: {
                                    if !directorQuery.isEmpty {
                                        viewModel.hideDirectorSuggestions()
                                        // Fermer le clavier
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    }
                                }) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(directorQuery.isEmpty ? Color.white.opacity(0.3) : Color(red: 0.42, green: 0.3, blue: 0.9))
                                }
                                .disabled(directorQuery.isEmpty)
                            }
                            
                            // Person Suggestions Dropdown for Director - positioned below the text field
                            if viewModel.showDirectorSuggestions && !viewModel.directorSuggestions.isEmpty && !directorQuery.isEmpty {
                                ScrollView {
                                    VStack(spacing: 0) {
                                        ForEach(viewModel.directorSuggestions) { person in
                                            Button(action: {
                                                directorQuery = person.name
                                                viewModel.hideDirectorSuggestions()
                                            }) {
                                                HStack(spacing: 12) {
                                                    if let profileUrl = person.profileUrl, let url = URL(string: profileUrl) {
                                                        AsyncImage(url: url) { image in
                                                            image
                                                                .resizable()
                                                                .aspectRatio(contentMode: .fill)
                                                        } placeholder: {
                                                            Color.gray.opacity(0.3)
                                                        }
                                                        .frame(width: 40, height: 40)
                                                        .clipShape(Circle())
                                                    }
                                                    
                                                    VStack(alignment: .leading, spacing: 2) {
                                                        Text(person.name)
                                                            .font(.system(size: 14, weight: .medium))
                                                            .foregroundColor(.white)
                                                        
                                                        if let knownFor = person.knownFor {
                                                            Text(knownFor)
                                                                .font(.system(size: 12))
                                                                .foregroundColor(.white.opacity(0.6))
                                                        }
                                                    }
                                                    
                                                    Spacer()
                                                }
                                                .padding(12)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                            
                                            Divider()
                                                .background(Color.white.opacity(0.1))
                                        }
                                    }
                                }
                                .background(Color(red: 0.17, green: 0.17, blue: 0.23))
                                .cornerRadius(12)
                                .frame(maxHeight: 200)
                            }
                            
                            // Display selected director
                            if !directorQuery.isEmpty {
                                HStack(spacing: 6) {
                                    Image(systemName: "person.crop.square.fill")
                                        .font(.system(size: 12))
                                    Text(directorQuery)
                                        .font(.caption)
                                    Button(action: {
                                        directorQuery = ""
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 14))
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(red: 0.42, green: 0.3, blue: 0.9))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                .padding(.top, 8)
                            }
                        }
                    }
                    
                    // Year Range Section
                    FilterSectionView(title: "Année de sortie", icon: "calendar") {
                        VStack(spacing: 20) {
                            // Year From Slider
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("De")
                                        .foregroundColor(.white.opacity(0.7))
                                        .font(.system(size: 14))
                                    Spacer()
                                    Text("\(Int(yearFrom))")
                                        .foregroundColor(Color(red: 0.42, green: 0.3, blue: 0.9))
                                        .font(.system(size: 20, weight: .bold))
                                }
                                
                                Slider(
                                    value: $yearFrom,
                                    in: Double(minYear)...Double(maxYear),
                                    step: 1,
                                    onEditingChanged: { editing in
                                        if !editing && yearFrom > yearTo {
                                            yearTo = yearFrom
                                        }
                                    }
                                )
                                .tint(Color(red: 0.42, green: 0.3, blue: 0.9))
                            }
                            
                            // Year To Slider
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("À")
                                        .foregroundColor(.white.opacity(0.7))
                                        .font(.system(size: 14))
                                    Spacer()
                                    Text("\(Int(yearTo))")
                                        .foregroundColor(Color(red: 0.42, green: 0.3, blue: 0.9))
                                        .font(.system(size: 20, weight: .bold))
                                }
                                
                                Slider(
                                    value: $yearTo,
                                    in: Double(minYear)...Double(maxYear),
                                    step: 1,
                                    onEditingChanged: { editing in
                                        if !editing && yearTo < yearFrom {
                                            yearFrom = yearTo
                                        }
                                    }
                                )
                                .tint(Color(red: 0.42, green: 0.3, blue: 0.9))
                            }
                            
                            // Year Range Display
                            Text("\(Int(yearFrom)) - \(Int(yearTo))")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(red: 0.42, green: 0.3, blue: 0.9))
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(red: 0.42, green: 0.3, blue: 0.9).opacity(0.2))
                                )
                        }
                    }
                    
                    // Rating Section
                    FilterSectionView(title: "Note minimale", icon: "star.fill") {
                        VStack(spacing: 12) {
                            HStack {
                                Text("0.0")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.system(size: 14))
                                Spacer()
                                Text(String(format: "%.1f", minRating))
                                    .foregroundColor(.yellow)
                                    .font(.system(size: 20, weight: .bold))
                                Spacer()
                                Text("10.0")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.system(size: 14))
                            }
                            
                            Slider(
                                value: $minRating,
                                in: 0...10,
                                step: 0.5,
                                onEditingChanged: { editing in
                                    if !editing && minRating > maxRating {
                                        maxRating = minRating
                                    }
                                }
                            )
                            .tint(.yellow)
                        }
                    }
                    
                    // Duration Section
                    FilterSectionView(title: "Durée (minutes)", icon: "clock.fill") {
                        VStack(spacing: 16) {
                            HStack {
                                Text("0 min")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.system(size: 14))
                                Spacer()
                                Text("\(Int(minDuration)) - \(Int(maxDuration)) min")
                                    .foregroundColor(Color(red: 0, green: 0.74, blue: 0.84))
                                    .font(.system(size: 16, weight: .bold))
                                Spacer()
                                Text("300 min")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.system(size: 14))
                            }
                            
                            Text("Minimum")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Slider(
                                value: $minDuration,
                                in: 0...300,
                                step: 10,
                                onEditingChanged: { editing in
                                    if !editing && minDuration > maxDuration {
                                        maxDuration = minDuration
                                    }
                                }
                            )
                            .tint(Color(red: 0, green: 0.74, blue: 0.84))
                            
                            Text("Maximum")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Slider(
                                value: $maxDuration,
                                in: 0...300,
                                step: 10,
                                onEditingChanged: { editing in
                                    if !editing && maxDuration < minDuration {
                                        minDuration = maxDuration
                                    }
                                }
                            )
                            .tint(Color(red: 0, green: 0.74, blue: 0.84))
                        }
                    }
                    
                    // Sort Options
                    FilterSectionView(title: "Trier par", icon: "arrow.up.arrow.down") {
                        let sortOptions = [
                            ("popularity", "Popularité"),
                            ("rating", "Note"),
                            ("releaseDate", "Date"),
                            ("title", "Titre"),
                            ("duration", "Durée")
                        ]
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(sortOptions, id: \.0) { (value, label) in
                                    Button(action: {
                                        sortBy = value
                                    }) {
                                        Text(label)
                                            .font(.caption)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(sortBy == value ? Color(red: 0.42, green: 0.3, blue: 0.9) : Color.white.opacity(0.1))
                                            .foregroundColor(.white)
                                            .cornerRadius(16)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(sortBy == value ? Color(red: 0.42, green: 0.3, blue: 0.9) : Color.clear, lineWidth: 2)
                                            )
                                    }
                                }
                            }
                        }
                        
                        HStack(spacing: 12) {
                            Button(action: {
                                sortOrder = "desc"
                            }) {
                                HStack {
                                    Image(systemName: "arrow.down")
                                    Text("Décroissant")
                                }
                                .font(.caption)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(sortOrder == "desc" ? Color(red: 0.42, green: 0.3, blue: 0.9) : Color.white.opacity(0.1))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            
                            Button(action: {
                                sortOrder = "asc"
                            }) {
                                HStack {
                                    Image(systemName: "arrow.up")
                                    Text("Croissant")
                                }
                                .font(.caption)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(sortOrder == "asc" ? Color(red: 0.42, green: 0.3, blue: 0.9) : Color.white.opacity(0.1))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                    }
                    
                    // Action Buttons
                    HStack(spacing: 12) {
                        Button(action: {
                            selectedGenres = []
                            directorQuery = ""
                            selectedActors = []
                            yearFrom = 1900
                            yearTo = Double(currentYear)
                            minRating = 0.0
                            maxRating = 10.0
                            minDuration = 0
                            maxDuration = 300
                            sortBy = "popularity"
                            sortOrder = "desc"
                        }) {
                            Text("Réinitialiser")
                                .font(.system(size: 16, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.white.opacity(0.1))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                        }
                        
                        Button(action: {
                            onApply(updatedFilters)
                        }) {
                            Text("Appliquer")
                                .font(.system(size: 16, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(red: 0.42, green: 0.3, blue: 0.9))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(20)
            }
            .background(Color(red: 0.1, green: 0.1, blue: 0.18))
            .navigationTitle("Filtres de recherche")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - Filter Section View
struct FilterSectionView<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(Color(red: 0.42, green: 0.3, blue: 0.9))
                    .font(.system(size: 16))
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            content
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

#Preview {
    AdvancedSearchView()
}

