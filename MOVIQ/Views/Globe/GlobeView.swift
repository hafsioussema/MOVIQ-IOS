import SwiftUI
import SceneKit

struct GlobeView: View {
    @StateObject private var viewModel = GlobeViewModel()
    @State private var selectedCountry: String? = nil
    @State private var showCountryOverlay = false
    @State private var selectedMovie: Movie? = nil
    @State private var showMovieDetail = false
    @State private var isWorldTourActive = false
    @State private var shakeOffset: CGFloat = 0
    @State private var globeCoordinator: SceneKitGlobeView.Coordinator?
    @Environment(\.dismiss) private var dismiss
    
    // Countries with interactive points (major film-producing countries)
    private let interactiveCountries: [String: (latitude: Double, longitude: Double)] = [
        "United States": (39.8283, -98.5795),
        "France": (46.2276, 2.2137),
        "United Kingdom": (55.3781, -3.4360),
        "Germany": (51.1657, 10.4515),
        "Italy": (41.8719, 12.5674),
        "Spain": (40.4637, -3.7492),
        "Japan": (36.2048, 138.2529),
        "South Korea": (35.9078, 127.7669),
        "China": (35.8617, 104.1954),
        "India": (20.5937, 78.9629),
        "Canada": (56.1304, -106.3468),
        "Australia": (-25.2744, 133.7751),
        "Brazil": (-14.2350, -51.9253),
        "Mexico": (23.6345, -102.5528),
        "Russia": (61.5240, 105.3188),
        "South Africa": (-30.5595, 22.9375),
        "Nigeria": (9.0820, 8.6753),
        "Egypt": (26.0975, 30.0444),
        "Turkey": (38.9637, 35.2433),
        "Poland": (51.9194, 19.1451),
        "Netherlands": (52.1326, 5.2913),
        "Belgium": (50.5039, 4.4699),
        "Sweden": (60.1282, 18.6435),
        "Norway": (60.4720, 8.4689),
        "Denmark": (56.2639, 9.5018),
        "Finland": (61.9241, 25.7482),
        "Greece": (39.0742, 21.8243),
        "Portugal": (39.3999, -8.2245),
        "Argentina": (-38.4161, -63.6167),
        "Chile": (-35.6751, -71.5430),
        "Colombia": (4.5709, -74.2973),
        "Thailand": (15.8700, 100.9925),
        "Indonesia": (-0.7893, 113.9213),
        "Philippines": (12.8797, 121.7740),
        "Vietnam": (14.0583, 108.2772),
        "Singapore": (1.3521, 103.8198),
        "New Zealand": (-40.9006, 174.8860),
        "Ireland": (53.4129, -8.2439),
        "Switzerland": (46.8182, 8.2275),
        "Austria": (47.5162, 14.5501),
        "Israel": (31.0461, 34.8516),
        "Morocco": (31.7917, -7.0926),
        "Algeria": (28.0339, 1.6596),
        "Tunisia": (33.8869, 9.5375),
    ]
    
    @State private var showControls = false
    @State private var starfieldSpeed: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Background with stars - Enhanced with parallax
            StarfieldView(speed: $starfieldSpeed)
                .ignoresSafeArea()
            
            // 3D Globe
            SceneKitGlobeView(
                selectedCountry: $selectedCountry,
                onCountrySelected: { country in
                    selectedCountry = country
                    showCountryOverlay = true
                    performHaptic()
                    triggerShake()
                },
                isWorldTourActive: $isWorldTourActive,
                coordinator: $globeCoordinator,
                onEntranceComplete: {
                    // Reveal controls after entrance animation
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3)) {
                        showControls = true
                    }
                    // Stop starfield parallax
                    withAnimation(.easeOut(duration: 0.5)) {
                        starfieldSpeed = 0
                    }
                },
                onEntranceStart: {
                    // Start starfield parallax effect
                    withAnimation(.linear(duration: 4.0)) {
                        starfieldSpeed = 1.0
                    }
                }
            )
            .ignoresSafeArea()
            
            // Ultra Attractive Controls Column (Top Right) - Sequential reveal
            if showControls {
                VStack(spacing: 16) {
                // Back to Home Button
                ControlButton(
                    icon: "house.fill",
                    colors: [Color(hex: "#FF6B6B"), Color(hex: "#FF4757")],
                    size: 56,
                    delay: 0.0,
                    action: {
                        performHaptic()
                        dismiss()
                    }
                )
                
                // World Tour Button (with pulse when active)
                WorldTourButton(
                    isActive: $isWorldTourActive,
                    delay: 0.1,
                    action: {
                        performHaptic()
                        let newState = !isWorldTourActive
                        isWorldTourActive = newState
                        
                        if let coordinator = globeCoordinator {
                            if newState {
                                print("🎬 User activated World Tour")
                                coordinator.startWorldTour()
                            } else {
                                print("⏸️ User deactivated World Tour")
                                coordinator.stopWorldTour()
                            }
                        } else {
                            print("⚠️ Globe coordinator is nil for world tour")
                            // Revert state if coordinator is not available
                            isWorldTourActive = false
                        }
                    }
                )
                
                // Zoom In Button
                ControlButton(
                    icon: "plus",
                    colors: [Color(hex: "#00D2FF"), Color(hex: "#3A7BD5")],
                    size: 52,
                    delay: 0.2,
                    action: {
                        performHaptic()
                        if let coordinator = globeCoordinator {
                            coordinator.zoomIn()
                        } else {
                            print("⚠️ Globe coordinator is nil for zoom in")
                        }
                    }
                )
                
                // Zoom Out Button
                ControlButton(
                    icon: "minus",
                    colors: [Color(hex: "#FF6B9D"), Color(hex: "#C44569")],
                    size: 52,
                    delay: 0.3,
                    action: {
                        performHaptic()
                        if let coordinator = globeCoordinator {
                            coordinator.zoomOut()
                        } else {
                            print("⚠️ Globe coordinator is nil for zoom out")
                    }
                    }
                )
                }
                .padding(.top, 20)
                .padding(.trailing, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity).combined(with: .scale(scale: 0.8)),
                    removal: .move(edge: .trailing).combined(with: .opacity)
                ))
            }
            
            // Country Info Card (appears when pin is clicked) - Like Android
            if let country = selectedCountry {
                CountryInfoCard(country: country)
                    .offset(x: shakeOffset)
                    .padding(.top, 80)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            
            // Country Overlay
            if showCountryOverlay, let country = selectedCountry {
                CountryOverlayView(
                    country: country,
                    isPresented: $showCountryOverlay,
                    onMovieSelected: { movie in
                        // Close overlay first
                        showCountryOverlay = false
                        selectedCountry = nil
                        globeCoordinator?.removeHalo()
                        
                        // Navigate to movie detail
                        selectedMovie = movie
                        showMovieDetail = true
                    },
                    onDismiss: {
                        // Stop World Tour when overlay is dismissed
                        if isWorldTourActive {
                            isWorldTourActive = false
                            globeCoordinator?.stopWorldTour()
                        }
                        globeCoordinator?.removeHalo()
                        // Clear selected country to prevent reopening
                        selectedCountry = nil
                    }
                )
                .transition(.move(edge: .bottom))
                .zIndex(1)
            }
            
            // Navigation to Movie Detail
            NavigationLink(
                destination: selectedMovie.map { MovieDetailView(movie: $0) },
                isActive: $showMovieDetail
            ) {
                EmptyView()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Explore by Country")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func performHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    private func triggerShake() {
        withAnimation(.spring(response: 0.1, dampingFraction: 0.3)) {
            shakeOffset = CGFloat.random(in: -10...10)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.spring(response: 0.1, dampingFraction: 0.3)) {
                shakeOffset = 0
            }
        }
    }
}

// MARK: - Control Button Component
struct ControlButton: View {
    let icon: String
    let colors: [Color]
    let size: CGFloat
    let delay: Double
    let action: () -> Void
    
    @State private var scale: CGFloat = 1.0
    @State private var appearScale: CGFloat = 0.3
    @State private var appearOpacity: Double = 0
    @State private var rotation: Double = -180
    
    init(icon: String, colors: [Color], size: CGFloat, delay: Double = 0.0, action: @escaping () -> Void) {
        self.icon = icon
        self.colors = colors
        self.size = size
        self.delay = delay
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                scale = 0.85
            }
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                    scale = 1.0
                }
            }
        }) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: colors,
                            center: .center,
                            startRadius: 0,
                            endRadius: size / 2
                        )
                    )
                    .frame(width: size, height: size)
                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                
                Image(systemName: icon)
                    .font(.system(size: size * 0.5))
                    .foregroundColor(.white)
            }
        }
        .scaleEffect(scale * appearScale)
        .opacity(appearOpacity)
        .rotationEffect(.degrees(rotation))
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay)) {
                appearScale = 1.0
                appearOpacity = 1.0
                rotation = 0
            }
        }
    }
}

// MARK: - World Tour Button with Pulse
struct WorldTourButton: View {
    @Binding var isActive: Bool
    let delay: Double
    let action: () -> Void
    
    @State private var scale: CGFloat = 1.0
    @State private var pulseAlpha: Double = 0.3
    @State private var appearScale: CGFloat = 0.3
    @State private var appearOpacity: Double = 0
    @State private var rotation: Double = -180
    
    init(isActive: Binding<Bool>, delay: Double = 0.0, action: @escaping () -> Void) {
        self._isActive = isActive
        self.delay = delay
        self.action = action
    }
    
    var body: some View {
        ZStack {
                // Pulse ring when active
                if isActive {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "#FFD700").opacity(pulseAlpha),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 32
                            )
                        )
                        .frame(width: 64, height: 64)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                                pulseAlpha = 0.7
                            }
                        }
                }
                
                Button(action: {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                        scale = 0.85
                    }
                    action()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                            scale = 1.0
                        }
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: isActive ? 
                                        [Color(hex: "#FFD700"), Color(hex: "#FFA500")] :
                                        [Color(hex: "#6C5CE7"), Color(hex: "#5F3DC4")],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 28
                                )
                            )
                            .frame(width: 56, height: 56)
                            .shadow(color: .black.opacity(isActive ? 0.4 : 0.3), radius: isActive ? 12 : 8, x: 0, y: 4)
                        
                        Image(systemName: isActive ? "pause.fill" : "play.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                    }
                }
        }
        .scaleEffect(scale * appearScale)
        .opacity(appearOpacity)
        .rotationEffect(.degrees(rotation))
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay)) {
                appearScale = 1.0
                appearOpacity = 1.0
                rotation = 0
            }
        }
    }
}

// MARK: - Country Info Card
struct CountryInfoCard: View {
    let country: String
    
    @State private var visible = false
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Text(getCountryFlag(country))
                    .font(.system(size: 32))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(country)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Tap to explore movies")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "#1A1A2E").opacity(0.95))
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        )
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            visible = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    visible = true
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }
    
    private func getCountryFlag(_ country: String) -> String {
        let flagMap: [String: String] = [
            "United States": "🇺🇸",
            "USA": "🇺🇸",
            "France": "🇫🇷",
            "United Kingdom": "🇬🇧",
            "UK": "🇬🇧",
            "Germany": "🇩🇪",
            "Italy": "🇮🇹",
            "Spain": "🇪🇸",
            "Japan": "🇯🇵",
            "South Korea": "🇰🇷",
            "China": "🇨🇳",
            "India": "🇮🇳",
            "Canada": "🇨🇦",
            "Australia": "🇦🇺",
            "Brazil": "🇧🇷",
            "Mexico": "🇲🇽",
            "Russia": "🇷🇺",
            "South Africa": "🇿🇦",
            "Nigeria": "🇳🇬",
            "Egypt": "🇪🇬",
            "Turkey": "🇹🇷",
            "Poland": "🇵🇱",
            "Netherlands": "🇳🇱",
            "Belgium": "🇧🇪",
            "Sweden": "🇸🇪",
            "Norway": "🇳🇴",
            "Denmark": "🇩🇰",
            "Finland": "🇫🇮",
            "Greece": "🇬🇷",
            "Portugal": "🇵🇹",
            "Argentina": "🇦🇷",
            "Chile": "🇨🇱",
            "Colombia": "🇨🇴",
            "Thailand": "🇹🇭",
            "Indonesia": "🇮🇩",
            "Philippines": "🇵🇭",
            "Vietnam": "🇻🇳",
            "Singapore": "🇸🇬",
            "New Zealand": "🇳🇿",
            "Ireland": "🇮🇪",
            "Switzerland": "🇨🇭",
            "Austria": "🇦🇹",
            "Israel": "🇮🇱",
            "Morocco": "🇲🇦",
            "Algeria": "🇩🇿",
            "Tunisia": "🇹🇳"
        ]
        return flagMap[country] ?? "🌍"
    }
}

// MARK: - SceneKit Globe View
struct SceneKitGlobeView: UIViewRepresentable {
    @Binding var selectedCountry: String?
    var onCountrySelected: (String) -> Void
    @Binding var isWorldTourActive: Bool
    @Binding var coordinator: Coordinator?
    var onEntranceComplete: (() -> Void)?
    var onEntranceStart: (() -> Void)?
    
    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView()
        sceneView.scene = createGlobeScene()
        sceneView.allowsCameraControl = false
        sceneView.backgroundColor = .clear
        sceneView.antialiasingMode = .multisampling4X
        
        // Setup gestures
        let panGesture = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        sceneView.addGestureRecognizer(panGesture)
        
        let pinchGesture = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinch(_:)))
        sceneView.addGestureRecognizer(pinchGesture)
        
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        sceneView.addGestureRecognizer(tapGesture)
        
        context.coordinator.sceneView = sceneView
        context.coordinator.onCountrySelected = onCountrySelected
        context.coordinator.scene = sceneView.scene
        
        // Store markers and lights in coordinator
        if let globeNode = sceneView.scene?.rootNode.childNode(withName: "globe", recursively: true) {
            var markers: [SCNNode] = []
            globeNode.enumerateChildNodes { node, _ in
                if node.name != nil && node.name != "globe" {
                    markers.append(node)
                }
            }
            context.coordinator.countryMarkers = markers
        }
        
        if let ambientLight = sceneView.scene?.rootNode.childNode(withName: "ambientLight", recursively: true) {
            context.coordinator.ambientLightNode = ambientLight
        }
        
        if let sunLight = sceneView.scene?.rootNode.childNode(withName: "sunLight", recursively: true) {
            context.coordinator.sunLightNode = sunLight
        }
        
        // Assign coordinator to binding on main thread
        DispatchQueue.main.async {
            coordinator = context.coordinator
            context.coordinator.onEntranceComplete = onEntranceComplete
            context.coordinator.onEntranceStart = onEntranceStart
            // Start cinematic entrance animation
            context.coordinator.startCinematicEntrance()
        }
        
        return sceneView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        // Update coordinator reference if needed
        context.coordinator.onCountrySelected = onCountrySelected
        context.coordinator.scene = uiView.scene
        
        // Ensure coordinator binding is up to date
        if coordinator !== context.coordinator {
            DispatchQueue.main.async {
                coordinator = context.coordinator
            }
        }
        
        // Note: We don't sync world tour state here to avoid conflicts
        // The state is managed by the button action and coordinator
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject {
        var sceneView: SCNView?
        var scene: SCNScene?
        var onCountrySelected: ((String) -> Void)?
        var onEntranceComplete: (() -> Void)?
        var onEntranceStart: (() -> Void)?
        var lastPanLocation: CGPoint = .zero
        var rotationX: Float = 0
        var rotationY: Float = 0
        var cameraDistance: Float = 5.0
        var minZoom: Float = 3.0
        var maxZoom: Float = 10.0
        var worldTourTimer: Timer?
        var currentTourIndex: Int = 0
        var selectedCountryHalo: SCNNode?
        var hasPlayedEntranceAnimation = false
        var isWorldTourActive = false
        var currentAnimationTimer: Timer?
        var countryMarkers: [SCNNode] = []
        var ambientLightNode: SCNNode?
        var sunLightNode: SCNNode?
        var atmosphereHalo: SCNNode?
        
        let countries: [(name: String, lat: Double, lng: Double)] = [
            ("United States", 39.8283, -98.5795),
            ("France", 46.2276, 2.2137),
            ("United Kingdom", 55.3781, -3.4360),
            ("Germany", 51.1657, 10.4515),
            ("Italy", 41.8719, 12.5674),
            ("Spain", 40.4637, -3.7492),
            ("Japan", 36.2048, 138.2529),
            ("South Korea", 35.9078, 127.7669)
        ]
        
        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let sceneView = sceneView,
                  let globeNode = sceneView.scene?.rootNode.childNode(withName: "globe", recursively: true) else { return }
            
            let location = gesture.location(in: sceneView)
            
            switch gesture.state {
            case .began:
                lastPanLocation = location
            case .changed:
                let deltaX = Float(location.x - lastPanLocation.x) * 0.01
                let deltaY = Float(location.y - lastPanLocation.y) * 0.01
                
                rotationY += deltaX
                rotationX += deltaY
                
                // Limit vertical rotation
                rotationX = max(-Float.pi / 2, min(Float.pi / 2, rotationX))
                
                globeNode.eulerAngles = SCNVector3(rotationX, rotationY, 0)
                lastPanLocation = location
            case .ended:
                // Add inertia
                let velocity = gesture.velocity(in: sceneView)
                let inertiaX = Float(velocity.x) * 0.0001
                let inertiaY = Float(velocity.y) * 0.0001
                
                animateRotation(deltaX: inertiaX, deltaY: inertiaY)
            default:
                break
            }
        }
        
        @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard let sceneView = sceneView,
                  let camera = sceneView.scene?.rootNode.childNode(withName: "camera", recursively: true) else { return }
            
            if gesture.state == .changed {
                let scale = Float(gesture.scale)
                cameraDistance *= scale
                cameraDistance = max(minZoom, min(maxZoom, cameraDistance))
                
                camera.position = SCNVector3(0, 0, cameraDistance)
                gesture.scale = 1.0
            }
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let sceneView = sceneView else { return }
            
            let location = gesture.location(in: sceneView)
            let hitResults = sceneView.hitTest(location, options: nil)
            
            if let hit = hitResults.first {
                // Check if we hit a country marker
                if let countryName = hit.node.name, countryName != "globe" {
                    onCountrySelected?(countryName)
                }
            }
        }
        
        func zoomIn() {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                print("🔍 Zoom In called, cameraDistance: \(self.cameraDistance)")
                guard let sceneView = self.sceneView,
                      let camera = sceneView.scene?.rootNode.childNode(withName: "camera", recursively: true) else {
                    print("❌ Camera not found for zoom in")
                    return
                }
                
                let newDistance = max(self.minZoom, self.cameraDistance * 0.75)
                print("🔍 Zooming from \(self.cameraDistance) to \(newDistance)")
                self.animateCameraZoom(from: self.cameraDistance, to: newDistance)
                self.cameraDistance = newDistance
            }
        }
        
        func zoomOut() {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                print("🔍 Zoom Out called, cameraDistance: \(self.cameraDistance)")
                guard let sceneView = self.sceneView,
                      let camera = sceneView.scene?.rootNode.childNode(withName: "camera", recursively: true) else {
                    print("❌ Camera not found for zoom out")
                    return
                }
                
                let newDistance = min(self.maxZoom, self.cameraDistance * 1.2)
                print("🔍 Zooming from \(self.cameraDistance) to \(newDistance)")
                self.animateCameraZoom(from: self.cameraDistance, to: newDistance)
                self.cameraDistance = newDistance
            }
        }
        
        private func animateCameraZoom(from: Float, to: Float) {
            guard let sceneView = sceneView,
                  let camera = sceneView.scene?.rootNode.childNode(withName: "camera", recursively: true) else {
                print("❌ Camera not found for animation")
                return
            }
            
            let startPos = camera.position
            let direction = startPos.normalized()
            let targetPos = direction * to
            
            DispatchQueue.main.async {
                SCNTransaction.begin()
                SCNTransaction.animationDuration = 0.4
                SCNTransaction.animationTimingFunction = CAMediaTimingFunction(name: .easeOut)
                camera.position = targetPos
                camera.look(at: SCNVector3(0, 0, 0))
                SCNTransaction.commit()
            }
        }
        
        func startWorldTour() {
            // Don't start if already running
            if isWorldTourActive {
                print("⚠️ World Tour already running, skipping start")
                return
            }
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                print("🌍 Starting World Tour")
                
                // Mark as active
                self.isWorldTourActive = true
                
                // Stop any existing tour first
                if self.worldTourTimer != nil {
                    self.worldTourTimer?.invalidate()
                    self.worldTourTimer = nil
                }
                
                // Cancel any ongoing animation
                self.currentAnimationTimer?.invalidate()
                self.currentAnimationTimer = nil
                
                self.currentTourIndex = 0
                
                // Visit first country immediately
                self.visitNextCountry()
                
                // Schedule timer for subsequent countries
                self.worldTourTimer = Timer.scheduledTimer(withTimeInterval: 6.0, repeats: true) { [weak self] timer in
                    guard let self = self, self.isWorldTourActive else {
                        timer.invalidate()
                        return
                    }
                    print("🌍 Timer fired, visiting next country. Current index: \(self.currentTourIndex)")
                    self.visitNextCountry()
                }
                
                // Add timer to RunLoop to ensure it fires
                if let timer = self.worldTourTimer {
                    RunLoop.current.add(timer, forMode: .common)
                    print("✅ World Tour timer started and added to RunLoop")
                }
            }
        }
        
        func stopWorldTour() {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                if !self.isWorldTourActive {
                    print("⚠️ World Tour already stopped")
                    return
                }
                
                print("🌍 Stopping World Tour")
                
                // Mark as inactive FIRST to prevent new country selections
                self.isWorldTourActive = false
                
                // Stop timer
                self.worldTourTimer?.invalidate()
                self.worldTourTimer = nil
                
                // Cancel any ongoing animation
                self.currentAnimationTimer?.invalidate()
                self.currentAnimationTimer = nil
                
                print("✅ World Tour stopped completely")
            }
        }
        
        func startCinematicEntrance() {
            guard !hasPlayedEntranceAnimation else { return }
            hasPlayedEntranceAnimation = true
            
            // Notify start
            onEntranceStart?()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                guard let self = self,
                      let sceneView = self.sceneView,
                      let camera = sceneView.scene?.rootNode.childNode(withName: "camera", recursively: true),
                      let globeNode = sceneView.scene?.rootNode.childNode(withName: "globe", recursively: true) else {
                    return
                }
                
                print("🎬 Starting ULTRA cinematic entrance animation")
                
                // Start camera EXTREMELY far away (deep space view) for maximum dramatic effect
                let startDistance: Float = 40.0  // EXTREMEMENT loin (vue espace profonde)
                let targetDistance: Float = 5.0  // Distance finale
                
                // Ensure initial position is far away
                let direction = SCNVector3(0, 0, 1).normalized()
                camera.position = direction * startDistance
                camera.look(at: SCNVector3(0, 0, 0))
                
                // Hide country markers initially
                for marker in self.countryMarkers {
                    marker.opacity = 0.0
                }
                
                // Start with very dim lighting
                if let ambient = self.ambientLightNode?.light {
                    ambient.intensity = 200
                }
                if let sun = self.sunLightNode?.light {
                    sun.intensity = 300
                }
                
                // Phase 1: Ultra-fast approach (0-2s) - Deep space to mid-range
                let midDistance: Float = 12.0
                SCNTransaction.begin()
                SCNTransaction.animationDuration = 2.0
                SCNTransaction.animationTimingFunction = CAMediaTimingFunction(controlPoints: 0.0, 0.0, 0.2, 1.0)
                SCNTransaction.completionBlock = {
                    // Phase 2: Slow dramatic approach (2-4.5s) - Mid-range to final
                    SCNTransaction.begin()
                    SCNTransaction.animationDuration = 2.5
                    SCNTransaction.animationTimingFunction = CAMediaTimingFunction(controlPoints: 0.25, 0.1, 0.25, 1.0)
                    SCNTransaction.completionBlock = {
                        // Phase 3: Final impact and reveal (4.5-5s)
                        self.finalizeEntrance(targetDistance: targetDistance)
                    }
                    
                    let targetPos = direction * targetDistance
                    camera.position = targetPos
                    camera.look(at: SCNVector3(0, 0, 0))
                    
                    // Increase lighting dramatically
                    if let ambient = self.ambientLightNode?.light {
                        ambient.intensity = 800
                    }
                    if let sun = self.sunLightNode?.light {
                        sun.intensity = 1000
                    }
                    
                    SCNTransaction.commit()
                }
                
                let midPos = direction * midDistance
                camera.position = midPos
                camera.look(at: SCNVector3(0, 0, 0))
                
                // Gradually increase lighting
                if let ambient = self.ambientLightNode?.light {
                    ambient.intensity = 500
                }
                if let sun = self.sunLightNode?.light {
                    sun.intensity = 600
                }
                
                // Rotate globe slowly during approach for dynamic effect
                let rotationAction = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 0.3, z: 0, duration: 4.5)
                globeNode.runAction(rotationAction)
                
                // Add atmospheric halo effect during approach
                self.addAtmosphericHalo()
                
                SCNTransaction.commit()
            }
        }
        
        private func finalizeEntrance(targetDistance: Float) {
            guard let sceneView = sceneView,
                  let camera = sceneView.scene?.rootNode.childNode(withName: "camera", recursively: true),
                  let globeNode = sceneView.scene?.rootNode.childNode(withName: "globe", recursively: true) else {
                return
            }
            
            print("✨ Finalizing entrance with impact effect")
            
            // Subtle camera shake/impact effect
            let shakeDuration: TimeInterval = 0.3
            let shakeAmount: Float = 0.05
            
            let originalPos = camera.position
            
            // Create subtle shake animation
            let shake1 = SCNAction.move(to: SCNVector3(originalPos.x + shakeAmount, originalPos.y, originalPos.z), duration: shakeDuration / 4)
            let shake2 = SCNAction.move(to: SCNVector3(originalPos.x - shakeAmount, originalPos.y, originalPos.z), duration: shakeDuration / 4)
            let shake3 = SCNAction.move(to: SCNVector3(originalPos.x, originalPos.y + shakeAmount, originalPos.z), duration: shakeDuration / 4)
            let shake4 = SCNAction.move(to: originalPos, duration: shakeDuration / 4)
            
            let shakeSequence = SCNAction.sequence([shake1, shake2, shake3, shake4])
            camera.runAction(shakeSequence)
            
            // Reveal country markers with spectacular stagger effect
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                guard let self = self else { return }
                for (index, marker) in self.countryMarkers.enumerated() {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.03) {
                        // Pop-in effect with scale animation
                        marker.scale = SCNVector3(0.1, 0.1, 0.1)
                        marker.opacity = 0.0
                        
                        SCNTransaction.begin()
                        SCNTransaction.animationDuration = 0.5
                        SCNTransaction.animationTimingFunction = CAMediaTimingFunction(controlPoints: 0.34, 1.56, 0.64, 1.0) // Elastic ease-out
                        marker.opacity = 1.0
                        marker.scale = SCNVector3(1.0, 1.0, 1.0)
                        SCNTransaction.commit()
                    }
                }
            }
            
            // Final camera position
            self.cameraDistance = targetDistance
            
            // Fade out atmospheric halo
            if let halo = self.atmosphereHalo {
                SCNTransaction.begin()
                SCNTransaction.animationDuration = 0.5
                halo.opacity = 0.0
                SCNTransaction.completionBlock = {
                    halo.removeFromParentNode()
                    self.atmosphereHalo = nil
                }
                SCNTransaction.commit()
            }
            
            // Notify completion
            DispatchQueue.main.asyncAfter(deadline: .now() + shakeDuration) {
                self.onEntranceComplete?()
            }
        }
        
        private func addAtmosphericHalo() {
            guard let scene = scene else { return }
            
            // Remove existing halo if any
            atmosphereHalo?.removeFromParentNode()
            
            // Create beautiful atmospheric glow effect
            let haloGeometry = SCNSphere(radius: 1.12)
            let haloMaterial = SCNMaterial()
            
            // Beautiful blue-white atmospheric glow (like Earth's atmosphere)
            haloMaterial.diffuse.contents = UIColor.clear
            haloMaterial.emission.contents = UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 0.5)
            haloMaterial.transparency = 0.7
            haloMaterial.isDoubleSided = true
            haloMaterial.blendMode = .add
            
            haloGeometry.materials = [haloMaterial]
            
            let haloNode = SCNNode(geometry: haloGeometry)
            haloNode.name = "atmosphereHalo"
            scene.rootNode.addChildNode(haloNode)
            atmosphereHalo = haloNode
            
            // Animate gentle pulse during approach
            let pulseAction = SCNAction.sequence([
                SCNAction.scale(to: 1.08, duration: 2.0),
                SCNAction.scale(to: 1.0, duration: 2.0)
            ])
            haloNode.runAction(SCNAction.repeatForever(pulseAction))
            
            // Fade in smoothly
            haloNode.opacity = 0.0
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 1.5
            SCNTransaction.animationTimingFunction = CAMediaTimingFunction(name: .easeIn)
            haloNode.opacity = 0.7
            SCNTransaction.commit()
        }
        
        private func visitNextCountry() {
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.isWorldTourActive else {
                    print("⚠️ World Tour is not active, skipping country visit")
                    return
                }
                
                // Reset index if we've gone through all countries
                if self.currentTourIndex >= self.countries.count {
                    print("🌍 Tour complete, restarting from beginning")
                    self.currentTourIndex = 0
                }
                
                guard self.currentTourIndex < self.countries.count else {
                    print("❌ Invalid tour index: \(self.currentTourIndex)")
                    return
                }
                
                let country = self.countries[self.currentTourIndex]
                print("🌍 Visiting country \(self.currentTourIndex + 1)/\(self.countries.count): \(country.name)")
                
                // Increment index for next visit
                self.currentTourIndex += 1
                
                // Calculate country position
                let lat = country.lat
                let lng = country.lng
                
                let phi = (90.0 - lat) * .pi / 180.0
                let theta = lng * .pi / 180.0
                
                let x = -sin(phi) * cos(theta)
                let y = cos(phi)
                let z = sin(phi) * sin(theta)
                
                let direction = SCNVector3(x, y, z).normalized()
                let targetPos = direction * self.cameraDistance
                
                guard let camera = self.sceneView?.scene?.rootNode.childNode(withName: "camera", recursively: true) else {
                    print("❌ Camera not found for world tour")
                    return
                }
                
                // Old animation style: Faster and more direct
                SCNTransaction.begin()
                SCNTransaction.animationDuration = 1.2  // Faster animation (old style)
                SCNTransaction.animationTimingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                SCNTransaction.completionBlock = { [weak self] in
                    guard let self = self, self.isWorldTourActive else {
                        print("⚠️ World Tour stopped during animation, cancelling selection")
                        return
                    }
                    
                    // Add halo and trigger selection immediately
                    self.addGoldenHalo(lat: lat, lng: lng)
                    
                    // Trigger selection right away (old behavior)
                    if self.isWorldTourActive {
                        self.onCountrySelected?(country.name)
                    }
                }
                
                camera.position = targetPos
                camera.look(at: SCNVector3(0, 0, 0))
                SCNTransaction.commit()
            }
        }
        
        func removeHalo() {
            guard let scene = scene, let halo = selectedCountryHalo else { return }
            halo.removeFromParentNode()
            selectedCountryHalo = nil
        }
        
        private func addGoldenHalo(lat: Double, lng: Double) {
            guard let scene = scene else { return }
            
            removeHalo()
            
            let haloGroup = SCNNode()
            
            for i in 0..<5 {
                let ringGeometry = SCNTorus(ringRadius: 2.05 + CGFloat(i) * 0.1, pipeRadius: 0.05)
                let ringMaterial = SCNMaterial()
                // #FFD700 = RGB(255, 215, 0)
                ringMaterial.diffuse.contents = UIColor(red: 1.0, green: 0.843, blue: 0.0, alpha: 1.0)
                ringMaterial.transparency = 0.3 - CGFloat(i) * 0.05
                ringGeometry.materials = [ringMaterial]
                
                let ring = SCNNode(geometry: ringGeometry)
                haloGroup.addChildNode(ring)
            }
            
            // Position halo on sphere
            let phi = (90.0 - lat) * .pi / 180.0
            let theta = lng * .pi / 180.0
            
            let x = -sin(phi) * cos(theta)
            let y = cos(phi)
            let z = sin(phi) * sin(theta)
            
            haloGroup.position = SCNVector3(x, y, z) * 1.0
            haloGroup.look(at: SCNVector3(0, 0, 0))
            
            scene.rootNode.addChildNode(haloGroup)
            selectedCountryHalo = haloGroup
            
            // Animate pulse
            let pulseAction = SCNAction.sequence([
                SCNAction.scale(to: 1.1, duration: 1.0),
                SCNAction.scale(to: 1.0, duration: 1.0)
            ])
            haloGroup.runAction(SCNAction.repeatForever(pulseAction))
        }
        
        private func animateRotation(deltaX: Float, deltaY: Float) {
            guard let globeNode = sceneView?.scene?.rootNode.childNode(withName: "globe", recursively: true) else { return }
            
            var currentDeltaX = deltaX
            var currentDeltaY = deltaY
            let damping: Float = 0.9
            
            func animate() {
                if abs(currentDeltaX) < 0.001 && abs(currentDeltaY) < 0.001 {
                    return
                }
                
                rotationY += currentDeltaX
                rotationX += currentDeltaY
                rotationX = max(-Float.pi / 2, min(Float.pi / 2, rotationX))
                
                globeNode.eulerAngles = SCNVector3(rotationX, rotationY, 0)
                
                currentDeltaX *= damping
                currentDeltaY *= damping
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.016) {
                    animate()
                }
            }
            
            animate()
        }
    }
    
    private func createGlobeScene() -> SCNScene {
        let scene = SCNScene()
        
        // Create Earth sphere
        let earthGeometry = SCNSphere(radius: 1.0)
        earthGeometry.firstMaterial?.diffuse.contents = createEarthTexture()
        earthGeometry.firstMaterial?.specular.contents = UIColor.white
        earthGeometry.firstMaterial?.shininess = 0.3
        
        let earthNode = SCNNode(geometry: earthGeometry)
        earthNode.name = "globe"
        scene.rootNode.addChildNode(earthNode)
        
        // Add country markers
        let countryMarkers: [String: (latitude: Double, longitude: Double)] = [
            "United States": (39.8283, -98.5795),
            "France": (46.2276, 2.2137),
            "United Kingdom": (55.3781, -3.4360),
            "Germany": (51.1657, 10.4515),
            "Italy": (41.8719, 12.5674),
            "Spain": (40.4637, -3.7492),
            "Japan": (36.2048, 138.2529),
            "South Korea": (35.9078, 127.7669),
            "China": (35.8617, 104.1954),
            "India": (20.5937, 78.9629),
            "Canada": (56.1304, -106.3468),
            "Australia": (-25.2744, 133.7751),
            "Brazil": (-14.2350, -51.9253),
            "Mexico": (23.6345, -102.5528),
            "Russia": (61.5240, 105.3188),
            "South Africa": (-30.5595, 22.9375),
            "Nigeria": (9.0820, 8.6753),
            "Egypt": (26.0975, 30.0444),
            "Turkey": (38.9637, 35.2433),
            "Poland": (51.9194, 19.1451),
        ]
        
        // Store markers for entrance animation - will be set in coordinator
        var markers: [SCNNode] = []
        for (country, coords) in countryMarkers {
            let marker = createCountryMarker(country: country, latitude: coords.latitude, longitude: coords.longitude)
            earthNode.addChildNode(marker)
            markers.append(marker)
        }
        
        // Setup camera - Start EXTREMELY far away for ultra cinematic entrance
        let camera = SCNCamera()
        camera.fieldOfView = 60
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        // Start camera EXTREMELY far away (deep space view - will be animated in)
        cameraNode.position = SCNVector3(0, 0, 40)  // Start at distance 40 for maximum dramatic effect
        cameraNode.name = "camera"
        scene.rootNode.addChildNode(cameraNode)
        
        // Add ambient light (stored for entrance animation)
        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor.white
        ambientLight.intensity = 200  // Start dim for entrance
        let ambientLightNode = SCNNode()
        ambientLightNode.light = ambientLight
        ambientLightNode.name = "ambientLight"
        scene.rootNode.addChildNode(ambientLightNode)
        
        // Add directional light (sun) (stored for entrance animation)
        let sunLight = SCNLight()
        sunLight.type = .directional
        sunLight.color = UIColor.white
        sunLight.intensity = 300  // Start dim for entrance
        let sunLightNode = SCNNode()
        sunLightNode.light = sunLight
        sunLightNode.position = SCNVector3(5, 5, 5)
        sunLightNode.look(at: SCNVector3(0, 0, 0))
        sunLightNode.name = "sunLight"
        scene.rootNode.addChildNode(sunLightNode)
        
        // Store references for coordinator setup
        // Note: These will be set in makeUIView after coordinator is created
        
        return scene
    }
    
    private func createCountryMarker(country: String, latitude: Double, longitude: Double) -> SCNNode {
        let phi = (90.0 - latitude) * .pi / 180.0
        let theta = longitude * .pi / 180.0
        let radius: Float = 1.015
        
        let x = radius * Float(sin(phi) * sin(theta))
        let y = radius * Float(cos(phi))
        let z = radius * Float(sin(phi) * cos(theta))
        
        // Enhanced marker with glow effect
        let markerGeometry = SCNSphere(radius: 0.05)
        markerGeometry.firstMaterial?.diffuse.contents = UIColor(red: 0.0, green: 0.85, blue: 1.0, alpha: 1.0)
        markerGeometry.firstMaterial?.emission.contents = UIColor(red: 0.2, green: 0.9, blue: 1.0, alpha: 1.0)
        markerGeometry.firstMaterial?.emission.intensity = 1.2
        markerGeometry.firstMaterial?.specular.contents = UIColor.white
        markerGeometry.firstMaterial?.shininess = 0.8
        
        let markerNode = SCNNode(geometry: markerGeometry)
        markerNode.position = SCNVector3(x, y, z)
        markerNode.name = country
        
        // Enhanced pulse animation with glow
        let pulseAction = SCNAction.sequence([
            SCNAction.group([
                SCNAction.scale(to: 1.4, duration: 1.0),
                SCNAction.customAction(duration: 1.0) { node, elapsedTime in
                    if let material = markerGeometry.firstMaterial {
                        let intensity = CGFloat(0.8 + 0.4 * sin(Double(elapsedTime) * .pi))
                        material.emission.intensity = intensity
                    }
                }
            ]),
            SCNAction.group([
                SCNAction.scale(to: 1.0, duration: 1.0),
                SCNAction.customAction(duration: 1.0) { node, elapsedTime in
                    if let material = markerGeometry.firstMaterial {
                        let intensity = CGFloat(1.2 - 0.4 * sin(Double(elapsedTime) * .pi))
                        material.emission.intensity = intensity
                    }
                }
            ])
        ])
        markerNode.runAction(SCNAction.repeatForever(pulseAction))
        
        let containerNode = SCNNode()
        containerNode.addChildNode(markerNode)
        containerNode.name = country
        
        return containerNode
    }
    
    private func createEarthTexture() -> UIImage {
        if let url = URL(string: "https://unpkg.com/three-globe/example/img/earth-blue-marble.jpg"),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            return image
        }
        
        let size = CGSize(width: 2048, height: 1024)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            let oceanGradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    UIColor(red: 0.05, green: 0.2, blue: 0.5, alpha: 1.0).cgColor,
                    UIColor(red: 0.1, green: 0.3, blue: 0.6, alpha: 1.0).cgColor,
                    UIColor(red: 0.15, green: 0.4, blue: 0.7, alpha: 1.0).cgColor
                ] as CFArray,
                locations: [0.0, 0.5, 1.0]
            )!
            context.cgContext.drawLinearGradient(
                oceanGradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: size.height),
                options: []
            )
            
            let continents: [(rect: CGRect, color: UIColor)] = [
                (CGRect(x: 200, y: 80, width: 180, height: 220), UIColor(red: 0.15, green: 0.55, blue: 0.15, alpha: 1.0)),
                (CGRect(x: 320, y: 280, width: 120, height: 180), UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)),
                (CGRect(x: 480, y: 60, width: 280, height: 240), UIColor(red: 0.18, green: 0.58, blue: 0.18, alpha: 1.0)),
                (CGRect(x: 720, y: 180, width: 200, height: 200), UIColor(red: 0.16, green: 0.56, blue: 0.16, alpha: 1.0)),
                (CGRect(x: 420, y: 320, width: 180, height: 200), UIColor(red: 0.22, green: 0.62, blue: 0.22, alpha: 1.0)),
                (CGRect(x: 820, y: 400, width: 140, height: 120), UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)),
            ]
            
            for (rect, color) in continents {
                let path = UIBezierPath(roundedRect: rect, cornerRadius: 20)
                color.setFill()
                path.fill()
            }
        }
    }
}

// MARK: - Starfield Background with Parallax Effect
struct StarfieldView: View {
    @Binding var speed: CGFloat
    @State private var stars: [Star] = []
    @State private var offset: CGFloat = 0
    @State private var animationTimer: Timer?
    
    struct Star: Identifiable {
        let id = UUID()
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let opacity: Double
        let speed: CGFloat  // Individual speed for parallax
        let twinkleSpeed: Double  // Speed of twinkle animation
    }
    
    init(speed: Binding<CGFloat> = .constant(0)) {
        self._speed = speed
        var generatedStars: [Star] = []
        for _ in 0..<400 {  // More stars for better effect
            generatedStars.append(Star(
                x: CGFloat.random(in: 0...1),
                y: CGFloat.random(in: 0...1),
                size: CGFloat.random(in: 0.5...3.5),
                opacity: Double.random(in: 0.4...1.0),
                speed: CGFloat.random(in: 0.2...2.0),  // Different speeds for depth
                twinkleSpeed: Double.random(in: 1.0...4.0)  // Different twinkle speeds
            ))
        }
        _stars = State(initialValue: generatedStars)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Deep space gradient with subtle nebula effect
                RadialGradient(
                    colors: [
                        Color.black,
                        Color(red: 0.05, green: 0.05, blue: 0.2),
                        Color(red: 0.08, green: 0.05, blue: 0.15),
                        Color.black
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: max(geometry.size.width, geometry.size.height) * 0.9
                )
                
                // Stars with parallax effect and twinkle
                ForEach(stars) { star in
                    StarView(star: star, offset: offset, geometry: geometry)
                }
            }
            .onChange(of: speed) { newSpeed in
                if newSpeed > 0 {
                    // Start continuous parallax animation
                    startParallaxAnimation()
                } else {
                    // Stop animation smoothly
                    stopParallaxAnimation()
                }
            }
            .onDisappear {
                animationTimer?.invalidate()
            }
        }
    }
    
    private func startParallaxAnimation() {
        animationTimer?.invalidate()
        let startTime = Date()
        
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            let elapsed = Date().timeIntervalSince(startTime)
            offset = CGFloat(elapsed * 0.3) // Continuous movement
        }
        
        if let timer = animationTimer {
            RunLoop.current.add(timer, forMode: .common)
        }
    }
    
    private func stopParallaxAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
        withAnimation(.easeOut(duration: 0.8)) {
            offset = 0
        }
    }
}

// MARK: - Individual Star View with Twinkle
struct StarView: View {
    let star: StarfieldView.Star
    let offset: CGFloat
    let geometry: GeometryProxy
    
    @State private var twinkleOpacity: Double = 1.0
    
    var body: some View {
        ZStack {
            // Main star
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white,
                            Color.white.opacity(0.6)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: star.size / 2
                    )
                )
                .frame(width: star.size, height: star.size)
                .opacity(star.opacity * twinkleOpacity)
            
            // Glow effect for larger stars
            if star.size > 1.5 {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.4 * twinkleOpacity),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: star.size
                        )
                    )
                    .frame(width: star.size * 3, height: star.size * 3)
                    .blur(radius: 3)
            }
        }
        .position(
            x: ((star.x + offset * star.speed * 0.15).truncatingRemainder(dividingBy: 1.0) + 1.0).truncatingRemainder(dividingBy: 1.0) * geometry.size.width,
            y: star.y * geometry.size.height
        )
        .onAppear {
            // Start twinkle animation
            startTwinkle()
        }
    }
    
    private func startTwinkle() {
        // Random initial delay for natural twinkle effect
        let initialDelay = Double.random(in: 0...star.twinkleSpeed)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + initialDelay) {
            withAnimation(
                .easeInOut(duration: star.twinkleSpeed)
                .repeatForever(autoreverses: true)
            ) {
                twinkleOpacity = Double.random(in: 0.5...1.0)
            }
        }
    }
}

// MARK: - Extensions
extension SCNVector3 {
    func length() -> Float {
        return sqrt(x * x + y * y + z * z)
    }
    
    func normalized() -> SCNVector3 {
        let len = length()
        if len == 0 {
            return SCNVector3(0, 0, 1)
        }
        return SCNVector3(x / len, y / len, z / len)
    }
    
    static func * (vector: SCNVector3, scalar: Float) -> SCNVector3 {
        return SCNVector3(vector.x * scalar, vector.y * scalar, vector.z * scalar)
    }
}
