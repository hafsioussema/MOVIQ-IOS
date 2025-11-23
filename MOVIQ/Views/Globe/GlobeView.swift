import SwiftUI
import SceneKit

struct GlobeView: View {
    @StateObject private var viewModel = GlobeViewModel()
    @State private var selectedCountry: String? = nil
    @State private var showCountryOverlay = false
    @State private var selectedMovie: Movie? = nil
    @State private var showMovieDetail = false
    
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
    
    var body: some View {
        ZStack {
            // Background with stars
            StarfieldView()
                .ignoresSafeArea()
            
            // 3D Globe
            SceneKitGlobeView(
                selectedCountry: $selectedCountry,
                onCountrySelected: { country in
                    selectedCountry = country
                    showCountryOverlay = true
                }
            )
            .ignoresSafeArea()
            
            // Map Controls (Top Right)
            VStack {
                HStack {
                    Spacer()
                    VStack(spacing: 10) {
                        Button(action: {}) {
                            Image(systemName: "map")
                                .font(.system(size: 18))
                                .foregroundColor(.black)
                                .frame(width: 44, height: 44)
                                .background(Color.white.opacity(0.95))
                                .cornerRadius(8)
                                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                        }
                        
                        Button(action: {}) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.black)
                                .frame(width: 44, height: 44)
                                .background(Color.white.opacity(0.95))
                                .cornerRadius(8)
                                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                        }
                    }
                    .padding(.top, 20)
                    .padding(.trailing, 20)
                }
                Spacer()
            }
            
            // Search Bar (Bottom)
            VStack {
                Spacer()
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                        .font(.system(size: 18))
                    
                    TextField("Search Maps", text: .constant(""))
                        .font(.system(size: 16))
                    
                    Button(action: {}) {
                        Image(systemName: "mic.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 18))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.95))
                .cornerRadius(25)
                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 4)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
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
                        
                        // Navigate to movie detail
                        selectedMovie = movie
                        showMovieDetail = true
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
}

// MARK: - SceneKit Globe View
struct SceneKitGlobeView: UIViewRepresentable {
    @Binding var selectedCountry: String?
    var onCountrySelected: (String) -> Void
    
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
        
        return sceneView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        // Update if needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject {
        var sceneView: SCNView?
        var onCountrySelected: ((String) -> Void)?
        var lastPanLocation: CGPoint = .zero
        var rotationX: Float = 0
        var rotationY: Float = 0
        var cameraDistance: Float = 5.0
        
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
                cameraDistance = max(3.0, min(10.0, cameraDistance))
                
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
        
        private func animateRotation(deltaX: Float, deltaY: Float) {
            guard let globeNode = sceneView?.scene?.rootNode.childNode(withName: "globe", recursively: true) else { return }
            
            let duration: TimeInterval = 1.0
            let damping: Float = 0.9
            
            var currentDeltaX = deltaX
            var currentDeltaY = deltaY
            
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
        
        // Load Earth texture (using a simple blue-green texture for now)
        // In production, use a high-resolution Earth texture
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
        
        for (country, coords) in countryMarkers {
            let marker = createCountryMarker(country: country, latitude: coords.latitude, longitude: coords.longitude)
            earthNode.addChildNode(marker)
        }
        
        // Setup camera
        let camera = SCNCamera()
        camera.fieldOfView = 60
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, 5)
        cameraNode.name = "camera"
        scene.rootNode.addChildNode(cameraNode)
        
        // Add ambient light
        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor.white
        ambientLight.intensity = 800
        let ambientLightNode = SCNNode()
        ambientLightNode.light = ambientLight
        scene.rootNode.addChildNode(ambientLightNode)
        
        // Add directional light (sun)
        let sunLight = SCNLight()
        sunLight.type = .directional
        sunLight.color = UIColor.white
        sunLight.intensity = 1000
        let sunLightNode = SCNNode()
        sunLightNode.light = sunLight
        sunLightNode.position = SCNVector3(5, 5, 5)
        sunLightNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(sunLightNode)
        
        return scene
    }
    
    private func createCountryMarker(country: String, latitude: Double, longitude: Double) -> SCNNode {
        // Convert lat/long to 3D coordinates on sphere
        // Standard spherical coordinate conversion
        // SceneKit: X = right (East), Y = up (North), Z = forward
        let latRad = latitude * .pi / 180.0
        let lonRad = longitude * .pi / 180.0
        let radius: Float = 1.015
        
        // Convert using colatitude formula (like Android) but adapted for SceneKit
        // SceneKit coordinate system: X = right, Y = up, Z = forward
        let phi = (90.0 - latitude) * .pi / 180.0  // colatitude (0 at North, π at South)
        let theta = longitude * .pi / 180.0  // longitude
        
        // For SceneKit with North at +Y:
        // x = sin(phi) * sin(theta)  [East-West, East = positive]
        // y = cos(phi)                [North-South, North = positive]
        // z = sin(phi) * cos(theta)  [Depth]
        let x = radius * Float(sin(phi) * sin(theta))
        let y = radius * Float(cos(phi))
        let z = radius * Float(sin(phi) * cos(theta))
        
        // Create a blue circular marker (like in the screenshot)
        let markerGeometry = SCNSphere(radius: 0.04)
        markerGeometry.firstMaterial?.diffuse.contents = UIColor(red: 0.0, green: 0.75, blue: 1.0, alpha: 1.0) // Bright blue
        markerGeometry.firstMaterial?.emission.contents = UIColor(red: 0.0, green: 0.75, blue: 1.0, alpha: 0.8)
        markerGeometry.firstMaterial?.emission.intensity = 0.6
        
        let markerNode = SCNNode(geometry: markerGeometry)
        markerNode.position = SCNVector3(x, y, z)
        markerNode.name = country
        
        // Add subtle pulsing animation
        let pulseAction = SCNAction.sequence([
            SCNAction.scale(to: 1.3, duration: 1.2),
            SCNAction.scale(to: 1.0, duration: 1.2)
        ])
        markerNode.runAction(SCNAction.repeatForever(pulseAction))
        
        // Add label text
        let textGeometry = SCNText(string: country, extrusionDepth: 0)
        textGeometry.font = UIFont.systemFont(ofSize: 0.15, weight: .medium)
        textGeometry.firstMaterial?.diffuse.contents = UIColor.white
        textGeometry.firstMaterial?.isDoubleSided = true
        
        let textNode = SCNNode(geometry: textGeometry)
        textNode.position = SCNVector3(x * 1.1, y * 1.1, z * 1.1)
        textNode.scale = SCNVector3(0.01, 0.01, 0.01)
        
        // Always face camera
        let billboardConstraint = SCNBillboardConstraint()
        billboardConstraint.freeAxes = [.X, .Y]
        textNode.constraints = [billboardConstraint]
        
        let containerNode = SCNNode()
        containerNode.addChildNode(markerNode)
        containerNode.addChildNode(textNode)
        containerNode.name = country
        
        return containerNode
    }
    
    private func createEarthTexture() -> UIImage {
        // Try to load a real Earth texture from URL, fallback to procedural
        if let url = URL(string: "https://unpkg.com/three-globe/example/img/earth-blue-marble.jpg"),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            return image
        }
        
        // Fallback: Create a better procedural Earth texture
        let size = CGSize(width: 2048, height: 1024)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            // Ocean gradient (blue)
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
            
            // Continents with better shapes and colors
            let continents: [(rect: CGRect, color: UIColor)] = [
                (CGRect(x: 200, y: 80, width: 180, height: 220), UIColor(red: 0.15, green: 0.55, blue: 0.15, alpha: 1.0)), // North America
                (CGRect(x: 320, y: 280, width: 120, height: 180), UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)), // South America
                (CGRect(x: 480, y: 60, width: 280, height: 240), UIColor(red: 0.18, green: 0.58, blue: 0.18, alpha: 1.0)), // Europe/Asia
                (CGRect(x: 720, y: 180, width: 200, height: 200), UIColor(red: 0.16, green: 0.56, blue: 0.16, alpha: 1.0)), // Asia
                (CGRect(x: 420, y: 320, width: 180, height: 200), UIColor(red: 0.22, green: 0.62, blue: 0.22, alpha: 1.0)), // Africa
                (CGRect(x: 820, y: 400, width: 140, height: 120), UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)), // Australia
            ]
            
            for (rect, color) in continents {
                let path = UIBezierPath(roundedRect: rect, cornerRadius: 20)
                color.setFill()
                path.fill()
            }
        }
    }
}

// MARK: - Starfield Background
struct StarfieldView: View {
    @State private var stars: [Star] = []
    
    struct Star: Identifiable {
        let id = UUID()
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let opacity: Double
    }
    
    init() {
        var generatedStars: [Star] = []
        for _ in 0..<200 {
            generatedStars.append(Star(
                x: CGFloat.random(in: 0...1),
                y: CGFloat.random(in: 0...1),
                size: CGFloat.random(in: 0.5...2),
                opacity: Double.random(in: 0.3...1.0)
            ))
        }
        _stars = State(initialValue: generatedStars)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                ForEach(stars) { star in
                    Circle()
                        .fill(Color.white)
                        .frame(width: star.size, height: star.size)
                        .position(
                            x: star.x * geometry.size.width,
                            y: star.y * geometry.size.height
                        )
                        .opacity(star.opacity)
                }
            }
        }
    }
}

