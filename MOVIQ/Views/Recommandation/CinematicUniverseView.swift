import SwiftUI

struct CinematicUniverseView: View {
    @StateObject private var viewModel = CinematicUniverseViewModel()
    @Environment(\.dismiss) var dismiss
    
    @State private var navigationMovie: Movie?
    @State private var isNavigatingToMovie = false
    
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
                AnimatedLoadingScreen()
            } else if let errorMessage = viewModel.errorMessage {
                VStack(spacing: 16) {
                    Text("Error")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text(errorMessage)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else if let universe = viewModel.universe {
                ZStack {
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
                
                    // Overlay elements
                    // Overlay elements
                    VStack {
                        HStack(alignment: .top) {
                            // Back button
                            AnimatedBackButton(onClick: {
                                dismiss()
                            })
                            .padding(.leading, 16)
                            .padding(.top, 16)
                            
                            Spacer()
                            
                            // Controls overlay
                            UniverseControlsView(viewModel: viewModel)
                                .padding(.trailing, 16)
                                .padding(.top, 16)
                        }
                        
                        Spacer()
                        
                        // Universe Info Header (bottom)
                        UniverseInfoHeader(
                            universeType: viewModel.universeType,
                            productionCompanyExploration: viewModel.productionCompanyExploration,
                            writerExploration: viewModel.writerExploration,
                            cinematicCousins: viewModel.cinematicCousins,
                            onNavigateToCompany: { id in
                                Task {
                                    await viewModel.loadUniverseByCompany(companyId: id)
                                }
                            },
                            onNavigateToWriter: { id in
                                Task {
                                    await viewModel.loadUniverseByWriter(writerId: id)
                                }
                            },
                            onNavigateToCousins: {
                                Task {
                                    await viewModel.loadCousinsUniverse()
                                }
                            }
                        )
                        .padding(.bottom, 16)
                        .padding(.horizontal, 16)
                    }
                }
                
                // Selected node details
                if let selectedNode = viewModel.selectedNode {
                    NodeDetailsSheet(
                        node: selectedNode,
                        onDismiss: {
                            viewModel.clearSelection()
                        },
                        onNavigateToMovie: { movieId in
                            // Find the node
                            if let node = viewModel.universe?.nodes.first(where: { $0.id == movieId }) {
                                // Create a Movie object from the node
                                let movie = Movie(
                                    id: node.id,
                                    title: node.title,
                                    overview: "Loading details...", // Placeholder
                                    genres: node.genres,
                                    releaseDate: node.releaseDate,
                                    posterPath: node.posterUrl,
                                    rating: node.rating ?? 0.0
                                )
                                
                                self.navigationMovie = movie
                                self.isNavigatingToMovie = true
                                viewModel.clearSelection()
                            }
                        }
                    )
                }
            }
            
            // Filters sheet
            if viewModel.showFilters {
                FiltersSheet(
                    viewModel: viewModel,
                    onDismiss: {
                        viewModel.toggleFilters()
                    }
                )
            }
        }
        .navigationDestination(isPresented: $isNavigatingToMovie) {
            if let movie = navigationMovie {
                MovieDetailView(movie: movie)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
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

// MARK: - Animated Loading Screen
struct AnimatedLoadingScreen: View {
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 0.8
    @State private var alpha: Double = 0.5
    
    var body: some View {
        VStack(spacing: 24) {
            // Animated galaxy icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.42, green: 0.30, blue: 0.90).opacity(alpha),
                                Color(red: 0.30, green: 0.67, blue: 0.97).opacity(alpha * 0.7),
                                Color(red: 0.42, green: 0.30, blue: 0.90).opacity(alpha * 0.5)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(rotation))
                    .scaleEffect(scale)
                
                Text("🌌")
                    .font(.system(size: 40))
                    .opacity(alpha)
            }
            
            // Loading text with pulse
            Text("Exploration de l'univers...")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(alpha))
                .opacity(alpha)
            
            // Animated dots
            HStack(spacing: 8) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color(red: 0.42, green: 0.30, blue: 0.90).opacity(alpha))
                        .frame(width: 12, height: 12)
                        .scaleEffect(scale)
                        .animation(
                            .easeInOut(duration: 0.6)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                            value: scale
                        )
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }
            
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                scale = 1.2
            }
            
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                alpha = 1.0
            }
        }
    }
}

// MARK: - Constellation Canvas View
struct ConstellationCanvasView: View {
    let universe: CinematicUniverse
    let filteredNodes: [UniverseNode]
    let zoomLevel: CGFloat
    let panOffset: CGSize
    let selectedNode: UniverseNode?
    let onNodeClick: (String) -> Void
    let onZoomChange: (CGFloat) -> Void
    let onPanChange: (CGSize) -> Void
    
    @State private var pulseAnimation: CGFloat = 0.9
    @State private var rotationAnimation: Double = 0
    @State private var twinkleAnimation: Double = 0.3
    @State private var glowPulse: Double = 0.4
    @State private var waveAnimation: Double = 0
    @State private var nodeAnimationStates: [CGFloat] = []
    @State private var linkAnimationStates: [CGFloat] = []
    
    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                let centerX = size.width / 2
                let centerY = size.height / 2
                
                // Draw animated background
                drawAnimatedBackground(
                    context: context,
                    centerX: centerX,
                    centerY: centerY,
                    rotation: rotationAnimation,
                    twinkle: twinkleAnimation,
                    wave: waveAnimation
                )
                
                // Draw links first (behind nodes) with animation
                for (index, link) in universe.links.enumerated() {
                    guard let sourceNode = filteredNodes.first(where: { $0.id == link.source }),
                          let targetNode = filteredNodes.first(where: { $0.id == link.target }),
                          index < linkAnimationStates.count else {
                        continue
                    }
                    
                    let linkProgress = linkAnimationStates[index]
                    let sourceX = centerX + (sourceNode.x * zoomLevel) + panOffset.width
                    let sourceY = centerY + (sourceNode.y * zoomLevel) + panOffset.height
                    let targetX = centerX + (targetNode.x * zoomLevel) + panOffset.width
                    let targetY = centerY + (targetNode.y * zoomLevel) + panOffset.height
                    
                    // Animated link color with pulse
                    let baseColor: Color = {
                        switch link.type {
                        case "rating":
                            return Color(red: 1.0, green: 0.84, blue: 0.0)
                        case "genre":
                            return Color(red: 0.3, green: 0.67, blue: 0.97)
                        case "cousin":
                            return Color(red: 0.42, green: 0.30, blue: 0.90)
                        default:
                            return Color.white
                        }
                    }()
                    
                    let linkAlpha = (0.3 + (glowPulse - 0.4) * 0.4) * Double(linkProgress)
                    let linkWidth = max(link.strength * 4 * zoomLevel, 1.5)
                    
                    // Draw animated glow trail behind the link
                    for i in 1...3 {
                        var path = Path()
                        path.move(to: CGPoint(x: sourceX, y: sourceY))
                        path.addLine(to: CGPoint(x: targetX, y: targetY))
                    
                    context.stroke(
                        path,
                            with: .color(baseColor.opacity(linkAlpha * 0.3 / Double(i))),
                            lineWidth: linkWidth * (1.0 + CGFloat(i) * 0.3)
                        )
                    }
                    
                    // Draw main animated connection line
                    var mainPath = Path()
                    mainPath.move(to: CGPoint(x: sourceX, y: sourceY))
                    mainPath.addLine(to: CGPoint(x: targetX, y: targetY))
                    
                    context.stroke(
                        mainPath,
                        with: .color(baseColor.opacity(linkAlpha)),
                        lineWidth: linkWidth
                    )
                    
                    // Draw energy particles flowing along the link
                    if linkProgress > 0.3 {
                        let flowProgress = min(max((Double(pulseAnimation) - 0.9) / 0.25, 0), 1)
                        let flowX = sourceX + (targetX - sourceX) * flowProgress
                        let flowY = sourceY + (targetY - sourceY) * flowProgress
                        
                        // Main energy particle
                        context.fill(
                            Path(ellipseIn: CGRect(
                                x: flowX - 6 * zoomLevel,
                                y: flowY - 6 * zoomLevel,
                                width: 12 * zoomLevel,
                                height: 12 * zoomLevel
                            )),
                            with: .color(baseColor)
                        )
                        
                        // Glow around particle
                        context.fill(
                            Path(ellipseIn: CGRect(
                                x: flowX - 10 * zoomLevel,
                                y: flowY - 10 * zoomLevel,
                                width: 20 * zoomLevel,
                                height: 20 * zoomLevel
                            )),
                            with: .color(baseColor.opacity(0.5))
                        )
                    }
                }
                
                // Draw nodes with animations
                for (index, node) in filteredNodes.enumerated() {
                    // Ensure we have animation state for this node
                    if index >= nodeAnimationStates.count {
                        continue
                    }
                    
                    let nodeProgress = nodeAnimationStates[index]
                    let nodeX = centerX + (node.x * zoomLevel) + panOffset.width
                    let nodeY = centerY + (node.y * zoomLevel) + panOffset.height
                    let baseNodeSize = max(node.size * zoomLevel, 8)
                    
                    let isSelected = selectedNode?.id == node.id
                    let isCenter = node.x == 0 && node.y == 0
                    
                    // Animated node size
                    let animatedSize = isCenter ?
                        baseNodeSize * CGFloat(pulseAnimation) :
                        baseNodeSize
                    
                    // Node color based on rating
                    let baseColor: Color = {
                        if let rating = node.rating {
                            if rating >= 8.0 {
                                return Color(red: 1.0, green: 0.84, blue: 0.0) // Gold
                            } else if rating >= 6.0 {
                                return Color(red: 0.3, green: 0.67, blue: 0.97) // Blue
                            } else if rating > 0.0 {
                                return Color(red: 0.42, green: 0.30, blue: 0.90) // Purple
                            }
                        }
                        return Color.gray
                    }()
                    
                    let nodeColor = isSelected ? Color(red: 1.0, green: 0.42, blue: 0.42) : baseColor
                    
                    // Draw multiple outer glow rings for center/selected nodes
                    if isCenter || isSelected {
                        let glowIntensity = (glowPulse - 0.4) / 0.5
                        let glowRadius = animatedSize * (1.6 + glowIntensity * 0.6)
                        let glowAlpha = (0.25 + glowIntensity * 0.35) * Double(nodeProgress)
                        
                        for i in 1...5 {
                            let ringRadius = glowRadius * (1.0 + Double(i) * 0.25)
                            let ringAlpha = (glowAlpha / Double(i)) * (1.0 - Double(i) * 0.1)
                            let waveOffset = sin(waveAnimation + Double(i)) * 5
                            
                            context.stroke(
                                Path(ellipseIn: CGRect(
                                    x: nodeX - ringRadius - waveOffset,
                                    y: nodeY - ringRadius - waveOffset,
                                    width: (ringRadius + waveOffset) * 2,
                                    height: (ringRadius + waveOffset) * 2
                                )),
                                with: .color(nodeColor.opacity(ringAlpha)),
                                lineWidth: max(3 - CGFloat(i) * 0.4, 1) * zoomLevel
                            )
                        }
                    }
                    
                    // Draw outer glow halo
                    context.fill(
                        Path(ellipseIn: CGRect(
                            x: nodeX - animatedSize * 1.3,
                            y: nodeY - animatedSize * 1.3,
                            width: animatedSize * 2.6,
                            height: animatedSize * 2.6
                        )),
                        with: .color(nodeColor.opacity(0.4 * Double(nodeProgress)))
                    )
                    
                    // Draw node circle
                    context.fill(
                        Path(ellipseIn: CGRect(
                            x: nodeX - animatedSize * 0.95,
                            y: nodeY - animatedSize * 0.95,
                            width: animatedSize * 1.9,
                            height: animatedSize * 1.9
                        )),
                        with: .color(nodeColor)
                    )
                    
                    // Draw inner highlight for 3D depth effect
                    if !isSelected {
                        let highlightOffset = animatedSize * 0.25
                        context.fill(
                            Path(ellipseIn: CGRect(
                                x: nodeX - highlightOffset - animatedSize * 0.5,
                                y: nodeY - highlightOffset - animatedSize * 0.5,
                                width: animatedSize,
                                height: animatedSize
                            )),
                            with: .color(Color.white.opacity(0.5 * Double(nodeProgress)))
                        )
                    }
                    
                    // Draw sparkle effect on nodes
                    if nodeProgress > 0.8 && (isCenter || twinkleAnimation > 0.7) {
                        let sparkleCount = isCenter ? 8 : 4
                        for i in 0..<sparkleCount {
                            let sparkleAngle = (Double(i) * 360.0 / Double(sparkleCount) + rotationAnimation * 0.5) * .pi / 180.0
                            let sparkleDistance = animatedSize * 1.4
                            let sparkleX = nodeX + cos(sparkleAngle) * sparkleDistance
                            let sparkleY = nodeY + sin(sparkleAngle) * sparkleDistance
                            let sparkleAlpha = twinkleAnimation * Double(nodeProgress)
                            
                            context.fill(
                                Path(ellipseIn: CGRect(
                                    x: sparkleX - 2 * zoomLevel,
                                    y: sparkleY - 2 * zoomLevel,
                                    width: 4 * zoomLevel,
                                    height: 4 * zoomLevel
                                )),
                                with: .color(Color.white.opacity(sparkleAlpha))
                            )
                        }
                    }
                }
            }
            .gesture(
                MagnificationGesture()
                    .onChanged { value in
                        onZoomChange(min(max(zoomLevel * value, 0.5), 8))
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
                let centerX = geometry.size.width / 2
                let centerY = geometry.size.height / 2
                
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
        .onAppear {
            // Initialize animation states - set to 1.0 immediately so nodes are visible
            nodeAnimationStates = Array(repeating: 1.0, count: max(filteredNodes.count, 1))
            linkAnimationStates = Array(repeating: 1.0, count: max(universe.links.count, 1))
            
            // Animate nodes entrance with delay
            for index in 0..<filteredNodes.count {
                nodeAnimationStates[index] = 0.0
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.1) {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                        if index < nodeAnimationStates.count {
                            nodeAnimationStates[index] = 1.0
                        }
                    }
                }
            }
            
            // Animate links entrance with delay
            for index in 0..<universe.links.count {
                linkAnimationStates[index] = 0.0
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3 + Double(index) * 0.05) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        if index < linkAnimationStates.count {
                            linkAnimationStates[index] = 1.0
                        }
                    }
                }
            }
            
            // Start continuous animations
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseAnimation = 1.15
            }
            
            withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) {
                rotationAnimation = 360
            }
            
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                twinkleAnimation = 1.0
            }
            
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                glowPulse = 0.9
            }
            
            withAnimation(.linear(duration: 4.0).repeatForever(autoreverses: false)) {
                waveAnimation = 2 * .pi
            }
        }
        .onChange(of: filteredNodes.count) { newCount in
            // Reinitialize when nodes change
            if newCount != nodeAnimationStates.count {
                nodeAnimationStates = Array(repeating: 1.0, count: max(newCount, 1))
            }
        }
    }
    
    private func drawAnimatedBackground(
        context: GraphicsContext,
        centerX: CGFloat,
        centerY: CGFloat,
        rotation: Double,
        twinkle: Double,
        wave: Double
    ) {
        // Draw animated nebula clouds
        for i in 0...4 {
            let nebulaAngle = (Double(i) * 72.0 + rotation * 0.3) * .pi / 180.0
            let nebulaDistance = 400.0 + Double(i) * 150.0
            let nebulaX = centerX + cos(nebulaAngle) * nebulaDistance
            let nebulaY = centerY + sin(nebulaAngle) * nebulaDistance
            let nebulaSize = 150.0 + sin(wave + Double(i)) * 30.0
            let nebulaAlpha = 0.08 + sin(wave + Double(i) * 0.5) * 0.04
            
            // Draw nebula cloud with gradient effect
            for j in 1...3 {
                context.fill(
                    Path(ellipseIn: CGRect(
                        x: nebulaX - nebulaSize * Double(j) * 0.5,
                        y: nebulaY - nebulaSize * Double(j) * 0.5,
                        width: nebulaSize * Double(j),
                        height: nebulaSize * Double(j)
                    )),
                    with: .color(Color(red: 0.42, green: 0.30, blue: 0.90).opacity(nebulaAlpha / Double(j)))
                )
            }
        }
        
        // Draw rotating star field with twinkle
        for i in 0..<40 {
            let angle = (Double(i) * 9.0 + rotation) * .pi / 180.0
            let distance = 250.0 + Double(i % 5) * 80.0
            let x = centerX + cos(angle) * distance
            let y = centerY + sin(angle) * distance
            
            // Twinkle effect varies per star
            let starTwinkle = twinkle * (0.7 + Double(i % 3) * 0.15)
            let alpha = (0.4 + Double(i % 3) * 0.2) * starTwinkle
            let size = 1.5 + Double(i % 3) * 0.8 + sin(wave + Double(i)) * 0.5
            
            // Main star
            context.fill(
                Path(ellipseIn: CGRect(
                    x: x - size,
                    y: y - size,
                    width: size * 2,
                    height: size * 2
                )),
                with: .color(Color.white.opacity(alpha))
            )
            
            // Star glow
            context.fill(
                Path(ellipseIn: CGRect(
                    x: x - size * 2,
                    y: y - size * 2,
                    width: size * 4,
                    height: size * 4
                )),
                with: .color(Color(red: 0.42, green: 0.30, blue: 0.90).opacity(alpha * 0.3))
            )
        }
        
        // Draw animated gradient rings with wave effect
        for i in 1...5 {
            let ringRadius = 180.0 * Double(i)
            let ringAlpha = (0.08 / Double(i)) + sin(wave + Double(i)) * 0.02
            let ringWave = sin(wave + Double(i) * 0.5) * 10.0
            
            // Outer ring
            context.stroke(
                Path(ellipseIn: CGRect(
                    x: centerX - ringRadius - ringWave,
                    y: centerY - ringRadius - ringWave,
                    width: (ringRadius + ringWave) * 2,
                    height: (ringRadius + ringWave) * 2
                )),
                with: .color(Color(red: 0.42, green: 0.30, blue: 0.90).opacity(ringAlpha)),
                lineWidth: 2
            )
            
            // Inner glow
            context.stroke(
                Path(ellipseIn: CGRect(
                    x: centerX - ringRadius * 0.9 - ringWave,
                    y: centerY - ringRadius * 0.9 - ringWave,
                    width: (ringRadius * 0.9 + ringWave) * 2,
                    height: (ringRadius * 0.9 + ringWave) * 2
                )),
                with: .color(Color(red: 0.3, green: 0.67, blue: 0.97).opacity(ringAlpha * 0.5)),
                lineWidth: 1
            )
        }
        
        // Draw floating particles
        for i in 0..<15 {
            let particleAngle = (Double(i) * 24.0 + rotation * 0.5) * .pi / 180.0
            let particleDistance = 350.0 + Double(i % 4) * 120.0
            let particleX = centerX + cos(particleAngle) * particleDistance
            let particleY = centerY + sin(particleAngle) * particleDistance
            let particleSize = 1.0 + sin(wave + Double(i)) * 0.8
            let particleAlpha = 0.3 + sin(wave + Double(i) * 0.7) * 0.2
            
            context.fill(
                Path(ellipseIn: CGRect(
                    x: particleX - particleSize,
                    y: particleY - particleSize,
                    width: particleSize * 2,
                    height: particleSize * 2
                )),
                with: .color(Color(red: 1.0, green: 0.84, blue: 0.0).opacity(particleAlpha))
            )
        }
    }
}

// MARK: - Universe Controls View
struct UniverseControlsView: View {
    @ObservedObject var viewModel: CinematicUniverseViewModel
    @State private var glowAnimation: Double = 0.6
    @State private var floatAnimation: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 16) {
            // Zoom controls with animations and staggered float
            AnimatedFAB(
                onClick: { viewModel.zoomIn() },
                icon: "plus",
                glowIntensity: glowAnimation,
                floatOffset: floatAnimation * 0
            )
            
            AnimatedFAB(
                onClick: { viewModel.zoomOut() },
                icon: "minus",
                glowIntensity: glowAnimation,
                floatOffset: floatAnimation * 0.25
            )
            
            AnimatedFAB(
                onClick: { viewModel.resetZoom() },
                icon: "arrow.clockwise",
                glowIntensity: glowAnimation,
                floatOffset: floatAnimation * 0.5
            )
            
            // Filters button
            AnimatedFAB(
                onClick: { viewModel.toggleFilters() },
                icon: "line.3.horizontal.decrease.circle",
                glowIntensity: glowAnimation,
                floatOffset: floatAnimation * 0.75
            )
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                glowAnimation = 1.0
            }
            
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                floatAnimation = 8
            }
        }
    }
}

// MARK: - Animated FAB
struct AnimatedFAB: View {
    let onClick: () -> Void
    let icon: String
    let glowIntensity: Double
    let floatOffset: CGFloat
    
    @State private var scale: CGFloat = 1.0
    @State private var rotation: Double = 0
    @State private var isPressed: Bool = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
                rotation = 180
            }
            onClick()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                    rotation = 0
                }
            }
        }) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.42, green: 0.30, blue: 0.90).opacity(0.5 + glowIntensity * 0.3),
                                Color(red: 0.3, green: 0.67, blue: 0.97).opacity(0.4 + glowIntensity * 0.2),
                                Color(red: 0.42, green: 0.30, blue: 0.90).opacity(0.3)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 28
                        )
                    )
                    .frame(width: 56, height: 56)
                    .shadow(
                        color: Color(red: 0.42, green: 0.30, blue: 0.90).opacity(glowIntensity * 0.7),
                        radius: 12 + glowIntensity * 6
                    )
                    .offset(y: floatOffset)
                    .scaleEffect(isPressed ? 0.85 : scale)
                    .rotationEffect(.degrees(rotation))
                
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(.white)
                    .offset(y: floatOffset)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).repeatForever(autoreverses: true)) {
                scale = 1.1
            }
        }
    }
}

// MARK: - Node Details Sheet
struct NodeDetailsSheet: View {
    let node: UniverseNode
    let onDismiss: () -> Void
    let onNavigateToMovie: (String) -> Void
    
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
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            // Rating
            if let rating = node.rating {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.system(size: 20))
                    Text(String(format: "%.1f", rating))
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                }
            }
            
            // Year
            if let year = node.year {
                Text(String(year))
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            // Genres
            if !node.genres.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(node.genres.prefix(3), id: \.self) { genre in
                            Text(genre)
                            .font(.system(size: 12))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Capsule())
                                .foregroundColor(.white)
                    }
                }
            }
            
            // View details button
            Button(action: {
                onNavigateToMovie(node.id)
                onDismiss()
            }) {
                Text("View Details")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(red: 0.42, green: 0.30, blue: 0.90))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(24)
        .background(Color(red: 0.1, green: 0.1, blue: 0.18))
        .cornerRadius(20)
        .padding()
    }
}

// MARK: - Filters Sheet
struct FiltersSheet: View {
    @ObservedObject var viewModel: CinematicUniverseViewModel
    let onDismiss: () -> Void
    
    @State private var sliderValue: Double = 0
    
    var body: some View {
        ScrollView {
        VStack(spacing: 16) {
            Text("Filters")
                    .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text("Genres")
                    .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
            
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
                                    .font(.system(size: 14))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    viewModel.selectedGenres.contains(genre) ?
                                        Color(red: 0.42, green: 0.30, blue: 0.90) :
                                        Color.white.opacity(0.2)
                                )
                                .clipShape(Capsule())
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            
            Text("Minimum Rating: \(viewModel.minRating != nil ? String(format: "%.1f", viewModel.minRating!) : "None")")
                    .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
            
            Slider(
                value: Binding(
                    get: { viewModel.minRating ?? 0 },
                        set: { newValue in
                            sliderValue = newValue
                            viewModel.setMinRating(newValue > 0 ? newValue : nil)
                        }
                ),
                in: 0...10,
                step: 0.5
            )
            
            HStack {
                    Button(action: {
                    viewModel.clearFilters()
                    }) {
                        Text("Reset")
                            .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                
                Spacer()
                
                    Button(action: onDismiss) {
                        Text("Apply")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color(red: 0.42, green: 0.30, blue: 0.90))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
            }
        }
        .padding(24)
        }
        .background(Color(red: 0.1, green: 0.1, blue: 0.18))
        .cornerRadius(20)
        .padding()
    }
}

// MARK: - Animated Back Button
struct AnimatedBackButton: View {
    let onClick: () -> Void
    
    @State private var borderGlow: Double = 0.5
    @State private var pulseScale: CGFloat = 1.0
    @State private var isPressed: Bool = false
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    isPressed = false
                }
                onClick()
            }
        }) {
            ZStack {
                // Glow effect
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.42, green: 0.30, blue: 0.90).opacity(borderGlow * 0.2),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 24
                        )
                    )
                    .frame(width: 48, height: 48)
                
                // Main button
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.black.opacity(0.85 + borderGlow * 0.1),
                                Color(red: 0.1, green: 0.1, blue: 0.18).opacity(0.8 + borderGlow * 0.15)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 24
                        )
                    )
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle()
                            .stroke(
                                Color(red: 0.42, green: 0.30, blue: 0.90).opacity(borderGlow),
                                lineWidth: 1.5 + borderGlow * 0.5
                            )
                    )
                    .shadow(
                        color: Color(red: 0.42, green: 0.30, blue: 0.90).opacity(borderGlow * 0.6),
                        radius: 8 + borderGlow * 4
                    )
                    .scaleEffect(isPressed ? 0.9 : pulseScale)
                
                // Icon
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .onAppear {
            // Animate border glow
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                borderGlow = 1.0
            }
            
            // Animate pulse scale
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                pulseScale = 1.05
            }
        }
    }
}

// MARK: - Universe Info Header
struct UniverseInfoHeader: View {
    let universeType: String?
    let productionCompanyExploration: ProductionCompanyExploration?
    let writerExploration: WriterExploration?
    let cinematicCousins: CinematicCousins?
    let onNavigateToCompany: (Int) -> Void
    let onNavigateToWriter: (Int) -> Void
    let onNavigateToCousins: () -> Void
    
    @State private var shimmerOffset: CGFloat = -200
    @State private var borderGlow: Double = 0.5
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        if let universeType = universeType {
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.9),
                                Color(red: 0.1, green: 0.1, blue: 0.18).opacity(0.85)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                // Shimmer effect overlay
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.clear,
                                Color.white.opacity(0.15 * borderGlow),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .offset(x: shimmerOffset)
                    .mask(RoundedRectangle(cornerRadius: 16))
                
                // Border
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: getBorderColors(for: universeType),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5 + borderGlow * 0.5
                    )
                
                // Content
                HStack(spacing: 10) {
                    // Icon based on universe type
                    let info = getUniverseInfo(for: universeType)
                    
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        info.color.opacity(borderGlow * 0.8),
                                        info.color.opacity(borderGlow * 0.4)
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 14
                                )
                            )
                            .frame(width: 28, height: 28)
                        
                        Text(info.icon)
                            .font(.system(size: 16))
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(info.label)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white.opacity(0.95))
                        
                        Text(info.subtitle)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    // Navigation buttons
                    HStack(spacing: 8) {
                        // Cousins Button
                        if cinematicCousins != nil && universeType != "cousins" {
                            Button(action: onNavigateToCousins) {
                                HStack(spacing: 3) {
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                                    Text("Cousins")
                                        .font(.system(size: 9))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(red: 1.0, green: 0.84, blue: 0.0).opacity(0.15))
                                .cornerRadius(8)
                            }
                        }
                        
                        // Company Button
                        if let companyId = cinematicCousins?.primaryCompany.id, universeType != "company" {
                            Button(action: { onNavigateToCompany(companyId) }) {
                                HStack(spacing: 3) {
                                    Image(systemName: "building.2.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(red: 0.42, green: 0.30, blue: 0.90))
                                    Text("Company")
                                        .font(.system(size: 9))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(red: 0.42, green: 0.30, blue: 0.90).opacity(0.15))
                                .cornerRadius(8)
                            }
                        }
                        
                        // Writer Button
                        if let writerId = cinematicCousins?.primaryWriter.id, universeType != "writer" {
                            Button(action: { onNavigateToWriter(writerId) }) {
                                HStack(spacing: 3) {
                                    Image(systemName: "pencil")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(red: 0.3, green: 0.67, blue: 0.97))
                                    Text("Writer")
                                        .font(.system(size: 9))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(red: 0.3, green: 0.67, blue: 0.97).opacity(0.15))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .fixedSize(horizontal: false, vertical: true)
            .scaleEffect(pulseScale)
            .shadow(
                color: getShadowColor(for: universeType).opacity(borderGlow * 0.7),
                radius: 8 + borderGlow * 6
            )
            .onAppear {
                withAnimation(.linear(duration: 2.5).repeatForever(autoreverses: false)) {
                    shimmerOffset = 200
                }
                
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    borderGlow = 1.0
                }
                
                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                    pulseScale = 1.03
                }
            }
        }
    }
    
    private func getBorderColors(for type: String) -> [Color] {
        switch type {
        case "company":
            return [
                Color(red: 0.42, green: 0.30, blue: 0.90).opacity(borderGlow),
                Color(red: 0.55, green: 0.42, blue: 0.90).opacity(borderGlow * 0.7)
            ]
        case "writer":
            return [
                Color(red: 0.3, green: 0.67, blue: 0.97).opacity(borderGlow),
                Color(red: 0.43, green: 0.80, blue: 0.97).opacity(borderGlow * 0.7)
            ]
        default:
            return [
                Color(red: 1.0, green: 0.84, blue: 0.0).opacity(borderGlow),
                Color(red: 1.0, green: 0.65, blue: 0.0).opacity(borderGlow * 0.7)
            ]
        }
    }
    
    private func getShadowColor(for type: String) -> Color {
        switch type {
        case "company":
            return Color(red: 0.42, green: 0.30, blue: 0.90)
        case "writer":
            return Color(red: 0.3, green: 0.67, blue: 0.97)
        default:
            return Color(red: 1.0, green: 0.84, blue: 0.0)
        }
    }
    
    private func getUniverseInfo(for type: String) -> (icon: String, color: Color, label: String, subtitle: String) {
        switch type {
        case "company":
            let name = productionCompanyExploration?.name ?? "Production Company"
            return ("🏢", Color(red: 0.42, green: 0.30, blue: 0.90), "Production Universe", name)
        case "writer":
            let name = writerExploration?.name ?? "Screenwriter"
            return ("✍️", Color(red: 0.3, green: 0.67, blue: 0.97), "Writer Universe", name)
        default:
            return ("🌌", Color(red: 1.0, green: 0.84, blue: 0.0), "Cinematic Cousins", "Related Films")
        }
    }
}
