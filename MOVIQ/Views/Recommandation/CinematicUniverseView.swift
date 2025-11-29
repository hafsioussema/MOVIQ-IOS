import SwiftUI

struct CinematicUniverseView: View {
    @StateObject private var viewModel = CinematicUniverseViewModel()
    @Environment(\.dismiss) var dismiss
    
    let companyId: Int?
    let writerId: Int?
    let movieId: String? // For finding cousins
    
    init(companyId: Int? = nil, writerId: Int? = nil, movieId: String? = nil) {
        self.companyId = companyId
        self.writerId = writerId
        self.movieId = movieId
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            RadialGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.18),
                    Color(red: 0.06, green: 0.05, blue: 0.16),
                    Color.black
                ],
                center: .center,
                startRadius: 100,
                endRadius: 500
            )
            .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .tint(.white)
            } else if let errorMessage = viewModel.errorMessage {
                VStack(spacing: 16) {
                    Text("Erreur")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text(errorMessage)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else if let cousins = viewModel.cinematicCousins {
                // Show cinematic cousins view
                CinematicCousinsView(
                    cousins: cousins,
                    onMovieTap: { movieId in
                        // TODO: Navigate to movie detail
                        // You can use NavigationLink or pass a navigation closure
                    }
                )
            } else if let universe = viewModel.universe {
                // Main constellation view
                ConstellationCanvasView(
                    universe: universe,
                    filteredNodes: viewModel.filteredNodes,
                    zoomLevel: viewModel.zoomLevel,
                    panOffset: viewModel.panOffset,
                    selectedNode: viewModel.selectedNode,
                    onNodeClick: { nodeId in
                        viewModel.selectNode(nodeId: nodeId)
                    },
                    onZoomChange: { zoom in
                        viewModel.setZoom(zoom)
                    },
                    onPanChange: { offset in
                        viewModel.pan(offset)
                    }
                )
                
                // Controls overlay
                VStack {
                    HStack {
                        Spacer()
                        UniverseControlsView(viewModel: viewModel)
                            .padding()
                    }
                    Spacer()
                }
                
                // Selected node details
                if let selectedNode = viewModel.selectedNode {
                    NodeDetailsSheet(
                        node: selectedNode,
                        onDismiss: {
                            viewModel.clearSelection()
                        }
                    )
                }
                
                // Filters sheet
                if viewModel.showFilters {
                    FiltersSheet(viewModel: viewModel)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Fermer") {
                    dismiss()
                }
                .foregroundColor(.white)
            }
        }
        .task {
            if let movieId = movieId {
                // Find cinematic cousins for this movie
                await viewModel.findCousins(movieId: movieId)
            } else if let companyId = companyId {
                await viewModel.loadUniverseByCompany(companyId: companyId)
            } else if let writerId = writerId {
                await viewModel.loadUniverseByWriter(writerId: writerId)
            }
        }
    }
}

struct ConstellationCanvasView: View {
    let universe: CinematicUniverse
    let filteredNodes: [UniverseNode]
    let zoomLevel: CGFloat
    let panOffset: CGSize
    let selectedNode: UniverseNode?
    let onNodeClick: (String) -> Void
    let onZoomChange: (CGFloat) -> Void
    let onPanChange: (CGSize) -> Void
    
    @State private var canvasSize: CGSize = .zero
    
    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                canvasSize = size
                let centerX = size.width / 2
                let centerY = size.height / 2
                
                // Draw links first (behind nodes)
                for link in universe.links {
                    guard let sourceNode = filteredNodes.first(where: { $0.id == link.source }),
                          let targetNode = filteredNodes.first(where: { $0.id == link.target }) else {
                        continue
                    }
                    
                    let sourceX = centerX + (sourceNode.x * zoomLevel) + panOffset.width
                    let sourceY = centerY + (sourceNode.y * zoomLevel) + panOffset.height
                    let targetX = centerX + (targetNode.x * zoomLevel) + panOffset.width
                    let targetY = centerY + (targetNode.y * zoomLevel) + panOffset.height
                    
                    var path = Path()
                    path.move(to: CGPoint(x: sourceX, y: sourceY))
                    path.addLine(to: CGPoint(x: targetX, y: targetY))
                    
                    let linkColor: Color = {
                        switch link.type {
                        case "rating":
                            return Color(red: 1.0, green: 0.84, blue: 0.0).opacity(0.3)
                        case "genre":
                            return Color(red: 0.3, green: 0.67, blue: 0.97).opacity(0.3)
                        default:
                            return Color.white.opacity(0.2)
                        }
                    }()
                    
                    context.stroke(
                        path,
                        with: .color(linkColor),
                        lineWidth: max(link.strength * 3 * zoomLevel, 1)
                    )
                }
                
                // Draw nodes
                for node in filteredNodes {
                    let nodeX = centerX + (node.x * zoomLevel) + panOffset.width
                    let nodeY = centerY + (node.y * zoomLevel) + panOffset.height
                    let nodeSize = max(node.size * zoomLevel, 8)
                    
                    let isSelected = selectedNode?.id == node.id
                    
                    // Node color based on rating
                    let nodeColor: Color = {
                        if let rating = node.rating {
                            if rating >= 8.0 {
                                return Color(red: 1.0, green: 0.84, blue: 0.0) // Gold
                            } else if rating >= 6.0 {
                                return Color(red: 0.3, green: 0.67, blue: 0.97) // Blue
                            }
                        }
                        return Color.gray
                    }()
                    
                    // Draw node circle
                    context.fill(
                        Path(ellipseIn: CGRect(
                            x: nodeX - nodeSize,
                            y: nodeY - nodeSize,
                            width: nodeSize * 2,
                            height: nodeSize * 2
                        )),
                        with: .color(isSelected ? Color(red: 1.0, green: 0.42, blue: 0.42) : nodeColor)
                    )
                    
                    // Draw glow effect for selected node
                    if isSelected {
                        context.fill(
                            Path(ellipseIn: CGRect(
                                x: nodeX - nodeSize * 1.5,
                                y: nodeY - nodeSize * 1.5,
                                width: nodeSize * 3,
                                height: nodeSize * 3
                            )),
                            with: .color(Color(red: 1.0, green: 0.42, blue: 0.42).opacity(0.3))
                        )
                    }
                }
            }
            .gesture(
                MagnificationGesture()
                    .onChanged { value in
                        onZoomChange(zoomLevel * value)
                    }
            )
            .gesture(
                DragGesture()
                    .onChanged { value in
                        onPanChange(CGSize(
                            width: panOffset.width + value.translation.width,
                            height: panOffset.height + value.translation.height
                        ))
                    }
            )
            .onTapGesture { location in
                // Find clicked node
                let centerX = canvasSize.width / 2
                let centerY = canvasSize.height / 2
                
                for node in filteredNodes {
                    let nodeX = centerX + (node.x * zoomLevel) + panOffset.width
                    let nodeY = centerY + (node.y * zoomLevel) + panOffset.height
                    let distance = sqrt(
                        pow(location.x - nodeX, 2) + pow(location.y - nodeY, 2)
                    )
                    
                    if distance < (node.size * zoomLevel * 2) {
                        onNodeClick(node.id)
                        break
                    }
                }
            }
        }
    }
}

struct UniverseControlsView: View {
    @ObservedObject var viewModel: CinematicUniverseViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            // Zoom controls
            Button(action: { viewModel.zoomIn() }) {
                Image(systemName: "plus")
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
            
            Button(action: { viewModel.zoomOut() }) {
                Image(systemName: "minus")
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
            
            Button(action: { viewModel.resetZoom() }) {
                Image(systemName: "arrow.clockwise")
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
            
            // Filters button
            Button(action: { viewModel.toggleFilters() }) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
        }
    }
}

struct NodeDetailsSheet: View {
    let node: UniverseNode
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // Poster
            AsyncImage(url: URL(string: node.posterUrl ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
            }
            .frame(width: 120, height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // Title
            Text(node.title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            // Rating
            if let rating = node.rating {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text(String(format: "%.1f", rating))
                        .foregroundColor(.white)
                }
            }
            
            // Year
            if let year = node.year {
                Text(String(year))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            // Genres
            if !node.genres.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(node.genres.prefix(3), id: \.self) { genre in
                            Text(genre)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Capsule())
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            
            Button("Fermer") {
                onDismiss()
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
        }
        .padding(24)
        .background(Color(red: 0.1, green: 0.1, blue: 0.18))
        .cornerRadius(20)
        .padding()
    }
}

struct FiltersSheet: View {
    @ObservedObject var viewModel: CinematicUniverseViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Filtres")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            // Genres
            Text("Genres")
                .font(.headline)
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(viewModel.availableGenres), id: \.self) { genre in
                        Button(action: {
                            if viewModel.selectedGenres.contains(genre) {
                                viewModel.setSelectedGenres(viewModel.selectedGenres.filter { $0 != genre })
                            } else {
                                viewModel.setSelectedGenres(viewModel.selectedGenres.union([genre]))
                            }
                        }) {
                            Text(genre)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    viewModel.selectedGenres.contains(genre) ?
                                    Color.purple : Color.white.opacity(0.2)
                                )
                                .clipShape(Capsule())
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            
            // Rating filter
            Text("Note minimale: \(viewModel.minRating != nil ? String(format: "%.1f", viewModel.minRating!) : "Aucune")")
                .font(.headline)
                .foregroundColor(.white)
            
            Slider(
                value: Binding(
                    get: { viewModel.minRating ?? 0 },
                    set: { viewModel.setMinRating($0 > 0 ? $0 : nil) }
                ),
                in: 0...10,
                step: 0.5
            )
            
            HStack {
                Button("Réinitialiser") {
                    viewModel.clearFilters()
                }
                .buttonStyle(.bordered)
                .foregroundColor(.white)
                
                Spacer()
                
                Button("Appliquer") {
                    viewModel.toggleFilters()
                }
                .buttonStyle(.borderedProminent)
                .tint(.purple)
            }
        }
        .padding(24)
        .background(Color(red: 0.1, green: 0.1, blue: 0.18))
        .cornerRadius(20)
        .padding()
    }
}

// MARK: - Cinematic Cousins View
struct CinematicCousinsView: View {
    let cousins: CinematicCousins
    let onMovieTap: (String) -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Text("Cousins Cinématographiques")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text(cousins.message)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top, 40)
                
                // Source movie info
                VStack(alignment: .leading, spacing: 12) {
                    Text("Film Source")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    HStack(spacing: 16) {
                        AsyncImage(url: URL(string: cousins.sourceMovie.posterUrl ?? "")) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 80, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(cousins.sourceMovie.title)
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Text("\(cousins.primaryCompany.name) + \(cousins.primaryWriter.name)")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Cousins list
                if cousins.cousins.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("Aucun cousin direct trouvé")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("Mais \(cousins.primaryCompany.name) et \(cousins.primaryWriter.name) ont d'autres collaborations !")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.vertical, 40)
                } else {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Films Similaires (\(cousins.cousins.count))")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        ForEach(cousins.cousins) { cousin in
                            Button(action: {
                                onMovieTap(cousin.id)
                            }) {
                                HStack(spacing: 16) {
                                    AsyncImage(url: URL(string: cousin.posterUrl ?? "")) { image in
                                        image
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                    } placeholder: {
                                        Rectangle()
                                            .fill(Color.gray.opacity(0.3))
                                    }
                                    .frame(width: 60, height: 90)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(cousin.title)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        
                                        if cousin.rating > 0 {
                                            HStack(spacing: 4) {
                                                Image(systemName: "star.fill")
                                                    .foregroundColor(.yellow)
                                                    .font(.caption)
                                                Text(String(format: "%.1f", cousin.rating))
                                                    .font(.caption)
                                                    .foregroundColor(.white.opacity(0.7))
                                            }
                                        }
                                        
                                        if let releaseDate = cousin.releaseDate {
                                            Text(releaseDate)
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.6))
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.bottom, 40)
        }
    }
}

