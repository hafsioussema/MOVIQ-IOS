import SwiftUI

// MARK: - PopCorn Surprise Box (iOS)

struct PopCornSurpriseBox: View {
    let preferenceInsights: PreferenceInsights?
    let recommendedMovies: [Movie]
    let onDismiss: () -> Void
    let onAddToWatchlist: (Movie) -> Void
    
    @State private var animationState: AnimationState = .initial
    @State private var boxScale: CGFloat = 0.8
    @State private var boxRotation: Double = 0
    @State private var overlayAlpha: Double = 0
    @State private var contentAlpha: Double = 0
    
    enum AnimationState {
        case initial
        case shaking
        case exploding
        case opened
    }
    
    var body: some View {
        ZStack {
            // Overlay cinéma
            Color.black
                .opacity(overlayAlpha)
                .ignoresSafeArea()
                .onTapGesture {
                    if animationState == .opened {
                        onDismiss()
                    }
                }
            
            // Animation de la boîte de pop-corn
            if animationState != .opened {
                PopCornBoxAnimation(state: animationState)
                    .scaleEffect(boxScale)
                    .rotationEffect(.degrees(boxRotation))
            }
            
            // Particules de pop-corn (explosion)
            if animationState == .exploding || animationState == .opened {
                    PopCornMegaExplosion()
                }

            
            // Contenu après ouverture
            if animationState == .opened {
                ScrollView {
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: 60)
                        
                        // Message IA
                        AIMessageBubble(preferenceInsights: preferenceInsights)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                            .opacity(contentAlpha)
                        
                        // Recommandations
                        if !recommendedMovies.isEmpty {
                            Text("🍿 Tes films de la soirée")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.bottom, 16)
                                .opacity(contentAlpha)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(recommendedMovies) { movie in
                                        RecommendedMovieCard(
                                            movie: movie,
                                            onAddToWatchlist: {
                                                onAddToWatchlist(movie)
                                            }
                                        )
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                            .opacity(contentAlpha)
                        }
                        
                        Spacer()
                            .frame(height: 30)
                        
                        // Bouton continuer
                        Button(action: onDismiss) {
                            HStack(spacing: 8) {
                                Text("🍿")
                                    .font(.system(size: 20))
                                Text("Continuer l'aventure")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "FFC107"), Color(hex: "FFB300")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(18)
                        }
                        .padding(.horizontal, 20)
                        .opacity(contentAlpha)
                        
                        Spacer()
                            .frame(height: 40)
                    }
                }
            }
        }
        .zIndex(1000)
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        // Séquence d'animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                animationState = .shaking
                boxScale = 1.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                animationState = .exploding
                boxScale = 1.15
                overlayAlpha = 0.85
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
            withAnimation(.easeInOut(duration: 0.5)) {
                animationState = .opened
                boxScale = 1.0
                contentAlpha = 1.0
            }
        }
    }
}

// MARK: - PopCorn Box Animation

struct PopCornBoxAnimation: View {
    let state: PopCornSurpriseBox.AnimationState
    
    @State private var glowScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Glow doré
            if state == .exploding || state == .opened {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "FFC107").opacity(0.6),
                                Color(hex: "FFC107").opacity(0.3),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 125
                        )
                    )
                    .frame(width: 250, height: 250)
                    .scaleEffect(glowScale)
                    .onAppear {
                        withAnimation(
                            Animation.easeInOut(duration: 0.8)
                                .repeatForever(autoreverses: true)
                        ) {
                            glowScale = 1.1
                        }
                    }
            }
            
            // Boîte de pop-corn
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "8B4513"),
                            Color(hex: "A0522D"),
                            Color(hex: "8B4513")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 180, height: 180)
                .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)
                .overlay {
                    VStack(spacing: 8) {
                        Text("🍿")
                            .font(.system(size: 80))
                        
                        if state == .shaking || state == .exploding || state == .opened {
                            Text("POP!")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color(hex: "FFC107"))
                        }
                    }
                }
        }
    }
}

// MARK: - PopCorn Particles

struct PopCornParticles: View {
    @State private var particles: [Particle] = []
    
    struct Particle: Identifiable {
        let id: Int
        let color: Color
        let targetX: CGFloat
        let targetY: CGFloat
        let rotation: Double
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: 16, height: 16)
                        .offset(
                            x: particle.targetX,
                            y: particle.targetY
                        )
                        .rotationEffect(.degrees(particle.rotation))
                        .opacity(0)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            generateParticles()
        }
    }
    
    private func generateParticles() {
        particles = (1...26).map { index in
            let angle = Double.random(in: 0...360)
            let speed = CGFloat.random(in: 80...200)
            let rad = angle * .pi / 180
            return Particle(
                id: index,
                color: [Color(hex: "FFC107"), Color(hex: "FFB300"), Color(hex: "FFA000")].randomElement() ?? Color(hex: "FFC107"),
                targetX: cos(rad) * speed,
                targetY: sin(rad) * speed,
                rotation: Double.random(in: 0...360)
            )
        }
    }
}





// MARK: - Mega Explosion (Hollywood Edition)
struct PopCornMegaExplosion: View {
    @State private var flashOpacity: Double = 1
    @State private var shockwaveScale: CGFloat = 0.1
    @State private var shockwaveOpacity: Double = 1
    @State private var flameScale: CGFloat = 0.4
    @State private var debris: [Debris] = []
    @State private var popcorn: [FallingPop] = []
    @State private var sparks: [Spark] = []
    
    struct Debris: Identifiable {
        let id = UUID()
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let rotation: Double
    }
    
    struct FallingPop: Identifiable {
        let id = UUID()
        let startX: CGFloat
        let endY: CGFloat
        let size: CGFloat
    }
    
    struct Spark: Identifiable {
        let id = UUID()
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
    }
    
    var body: some View {
        ZStack {
            
            // FLASH CINÉMATIQUE
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.9),
                            Color.yellow.opacity(0.4),
                            .clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 280
                    )
                )
                .opacity(flashOpacity)
                .scaleEffect(2)
            
            // SHOCKWAVE
            Circle()
                .stroke(
                    Color.yellow.opacity(0.8),
                    lineWidth: 8
                )
                .frame(width: 120, height: 120)
                .scaleEffect(shockwaveScale)
                .opacity(shockwaveOpacity)
            
            // FLAMMES AU CENTRE
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: "FFB300"),
                            Color(hex: "FF8F00"),
                            Color(hex: "E65100"),
                            .clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 200
                    )
                )
                .scaleEffect(flameScale)
            
            // POPCORN EXPLOSIF
            ForEach(popcorn) { p in
                Circle()
                    .fill(Color(hex: "FFE8B0"))
                    .frame(width: p.size, height: p.size)
                    .offset(x: p.startX, y: p.endY)
                    .animation(
                        .easeOut(duration: 1.8),
                        value: p.endY
                    )
            }
            
            // DEBRIS 3D
            ForEach(debris) { d in
                Rectangle()
                    .fill(Color(hex: "6D4C41"))
                    .frame(width: d.size, height: d.size * 1.6)
                    .rotationEffect(.degrees(d.rotation))
                    .offset(x: d.x, y: d.y)
            }
            
            // SPARKS
            ForEach(sparks) { s in
                Circle()
                    .fill(Color.yellow)
                    .frame(width: s.size)
                    .offset(x: s.x, y: s.y)
            }
        }
        .onAppear {
            runExplosion()
        }
    }
    
    private func runExplosion() {
        
        // Vibration device
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        
        // FLASH
        withAnimation(.easeOut(duration: 0.35)) {
            flashOpacity = 0
        }
        
        // SHOCKWAVE ANIMATION
        withAnimation(.easeOut(duration: 0.6)) {
            shockwaveScale = 3.2
            shockwaveOpacity = 0
        }
        
        // FLAMMES
        withAnimation(.easeOut(duration: 0.8)) {
            flameScale = 1.6
        }
        
        // DEBRIS
        debris = (0..<18).map { _ in
            Debris(
                x: CGFloat.random(in: -180...180),
                y: CGFloat.random(in: -150...150),
                size: CGFloat.random(in: 8...16),
                rotation: Double.random(in: -60...60)
            )
        }
        
        // SLOW-MO POPCORN FALLING
        popcorn = (0..<12).map { _ in
            FallingPop(
                startX: CGFloat.random(in: -160...160),
                endY: CGFloat.random(in: 120...260),
                size: CGFloat.random(in: 18...26)
            )
        }
        
        // SPARKS
        sparks = (0..<22).map { _ in
            Spark(
                x: CGFloat.random(in: -130...130),
                y: CGFloat.random(in: -130...130),
                size: CGFloat.random(in: 3...6)
            )
        }
    }
}





// MARK: - AI Message Bubble

struct AIMessageBubble: View {
    let preferenceInsights: PreferenceInsights?
    
    var body: some View {
        let message = generateAIMessage(insights: preferenceInsights)
        
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color(hex: "FFC107"))
                
                Text("MOVIQ AI")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "FFC107"))
            }
            
            Divider()
                .background(Color.white.opacity(0.2))
            
            Text(message)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(4)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "1C0520"),
                            Color(hex: "2A0A35"),
                            Color(hex: "1C0520")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)
    }
    
    private func generateAIMessage(insights: PreferenceInsights?) -> String {
        guard let insights = insights else {
            return "🍿 Après tes 10 derniers swipes, MOVIQ a détecté une vibe intéressante dans tes choix ! Continue à explorer pour découvrir tes préférences..."
        }
        
        let genres = Array(insights.preferredGenres.prefix(3))
        let tone = insights.preferredTone.lowercased()
        
        if genres.contains(where: { $0.lowercased().contains("horror") || $0.lowercased().contains("thriller") }) {
            return "🎬 Wow… tu explores de vrais thrillers psychologiques. MOVIQ détecte un intérêt fort pour les ambiances dark, intenses, et mind-bending. Voici tes films de la soirée qui vont te faire frissonner..."
        } else if genres.contains(where: { $0.lowercased().contains("romance") || $0.lowercased().contains("drama") }) {
            return "🍿 Ces 10 swipes montrent que tu cherches du réconfort. MOVIQ a capté une vibe Feel-Good & Romance. Voici tes douceurs de la soirée..."
        } else if genres.contains(where: { $0.lowercased().contains("sci-fi") || $0.lowercased().contains("fantasy") }) {
            return "👽 OK là… MOVIQ te considère officiellement comme un(e) explorateur(-trice) intergalactique : Sci-Fi, Space, Aventure. Prépare-toi pour un voyage dans l'espace..."
        } else if genres.contains(where: { $0.lowercased().contains("action") || $0.lowercased().contains("adventure") }) {
            return "⚡ Tu es clairement fan d'adrénaline ! MOVIQ a détecté une passion pour l'action et l'aventure. Voici tes films explosifs de la soirée..."
        } else if tone.contains("dark") {
            return "🌑 MOVIQ a remarqué que tu apprécies les ambiances sombres et intenses. Voici des films qui correspondent parfaitement à cette vibe..."
        } else if tone.contains("feel-good") {
            return "😊 Tu cherches des films qui te remontent le moral ! MOVIQ a détecté une préférence pour les films feel-good. Voici tes boosters de bonne humeur..."
        } else {
            let genresText = genres.joined(separator: ", ")
            return "🎬 Après tes 10 derniers swipes, MOVIQ a détecté que tu es intéressé(e) par : \(genresText). Voici des films parfaitement adaptés à tes goûts..."
        }
    }
}

// MARK: - Recommended Movie Card

struct RecommendedMovieCard: View {
    let movie: Movie
    let onAddToWatchlist: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Poster
            ZStack(alignment: .topTrailing) {
                AsyncImage(url: URL(string: movie.posterUrl ?? "")) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .overlay(ProgressView().tint(.white))
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .overlay(Image(systemName: "photo.fill").foregroundColor(.white.opacity(0.5)))
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 160, height: 200)
                .clipped()
                
                // Bouton ajouter
                Button(action: onAddToWatchlist) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.black)
                        .background(
                            Circle()
                                .fill(Color(hex: "FFC107"))
                                .frame(width: 40, height: 40)
                        )
                }
                .padding(8)
            }
            .cornerRadius(20, corners: [.topLeft, .topRight])
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "FFC107"))
                    Text(String(format: "%.1f", movie.rating))
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Color(hex: "1C0520"))
        }
        .frame(width: 160, height: 280)
        .background(Color(hex: "1C0520"))
        .cornerRadius(20)
    }
}

// MARK: - Helper Extension

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

