import SwiftUI

struct CineEarView: View {
    @StateObject private var viewModel = CineEarViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var backgroundOffset: CGFloat = 0
    @State private var particleSystem = CineEarParticleSystem()
    
    var body: some View {
        ZStack {
            // Animated Background with Gradient
            CineEarAnimatedGradientBackground()
                .ignoresSafeArea()
            
            // Floating Particles
            if viewModel.isRecording {
                CineEarParticleView(system: particleSystem)
                    .ignoresSafeArea()
            }
            
            VStack(spacing: 0) {
                // Header with Glassmorphism
                HeaderView(dismiss: dismiss)
                    .padding(.horizontal)
                    .padding(.top, 8)
                
                Spacer()
                
                if let result = viewModel.analysisResult {
                    // Result View with spectacular transitions
                    ResultView(result: result, onReset: {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            viewModel.analysisResult = nil
                        }
                    })
                    .transition(.asymmetric(
                        insertion: .scale.combined(with: .opacity),
                        removal: .scale.combined(with: .opacity)
                    ))
                } else {
                    // Listening State with Ultra Attractive Design
                    ListeningView(
                        isRecording: viewModel.isRecording,
                        isAnalyzing: viewModel.isAnalyzing,
                        audioPower: viewModel.audioPower,
                        onToggleRecording: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                if viewModel.isRecording {
                                    viewModel.stopRecording()
                                } else {
                                    viewModel.startRecording()
                                }
                            }
                        }
                    )
                    .transition(.asymmetric(
                        insertion: .scale.combined(with: .opacity),
                        removal: .scale.combined(with: .opacity)
                    ))
                }
                
                Spacer()
            }
        }
        .onAppear {
            startBackgroundAnimation()
        }
    }
    
    private func startBackgroundAnimation() {
        withAnimation(.linear(duration: 20).repeatForever(autoreverses: true)) {
            backgroundOffset = 360
        }
    }
}

// MARK: - Animated Gradient Background
struct CineEarAnimatedGradientBackground: View {
    @State private var gradientOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: [
                    Color(hex: "#1A1A2E"),
                    Color(hex: "#16213E"),
                    Color(hex: "#0F3460"),
                    Color(hex: "#1A1A2E")
                ],
                startPoint: UnitPoint(x: 0, y: 0),
                endPoint: UnitPoint(x: 1, y: 1)
            )
            
            // Animated overlay gradient
            LinearGradient(
                colors: [
                    Color.purple.opacity(0.3),
                    Color.blue.opacity(0.2),
                    Color.purple.opacity(0.3)
                ],
                startPoint: UnitPoint(
                    x: 0.5 + 0.5 * cos(gradientOffset * .pi / 180),
                    y: 0.5 + 0.5 * sin(gradientOffset * .pi / 180)
                ),
                endPoint: UnitPoint(
                    x: 0.5 - 0.5 * cos(gradientOffset * .pi / 180),
                    y: 0.5 - 0.5 * sin(gradientOffset * .pi / 180)
                )
            )
            .blur(radius: 100)
        }
        .onAppear {
            withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
                gradientOffset = 360
            }
        }
    }
}

// MARK: - Header View
struct HeaderView: View {
    let dismiss: DismissAction
    @State private var rotation: Double = 0
    
    var body: some View {
        HStack {
            Button(action: { dismiss() }) {
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "xmark")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .bold))
                }
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Image(systemName: "waveform")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .rotationEffect(.degrees(rotation))
                
                Text("CineEar")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .purple.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            
            Spacer()
            
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 44, height: 44)
                .opacity(0)
        }
        .onAppear {
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

// MARK: - Listening View
struct ListeningView: View {
    let isRecording: Bool
    let isAnalyzing: Bool
    let audioPower: Float
    let onToggleRecording: () -> Void
    
    @State private var pulseScale: CGFloat = 1.0
    @State private var glowIntensity: CGFloat = 0.5
    
    var body: some View {
        VStack(spacing: 50) {
            // Title with animation
            Text(isAnalyzing ? "Analyse en cours..." : (isRecording ? "Écoute..." : "Touchez pour écouter"))
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .purple.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: .purple.opacity(0.5), radius: 10)
                .scaleEffect(isRecording ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: isRecording)
            
            // Ultra Attractive Audio Visualizer
            if isRecording {
                AdvancedAudioVisualizer(audioPower: audioPower)
                    .frame(height: 150)
                    .transition(.scale.combined(with: .opacity))
            }
            
            // Recording Button with 3D Effect
            ZStack {
                // Multiple pulse rings
                if isRecording {
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [.purple.opacity(0.6), .blue.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                            .frame(width: 200 + CGFloat(index * 30), height: 200 + CGFloat(index * 30))
                            .scaleEffect(pulseScale)
                            .opacity(1.0 - Double(index) * 0.3)
                            .animation(
                                .easeOut(duration: 1.5)
                                .repeatForever(autoreverses: false)
                                .delay(Double(index) * 0.2),
                                value: pulseScale
                            )
                    }
                }
                
                // Glow effect
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.purple.opacity(glowIntensity * 0.6),
                                Color.blue.opacity(glowIntensity * 0.4),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 50,
                            endRadius: 150
                        )
                    )
                    .frame(width: 300, height: 300)
                    .blur(radius: 30)
                    .opacity(isRecording ? 1 : 0)
                
                // Main Button
                Button(action: onToggleRecording) {
                    ZStack {
                        // 3D Shadow effect
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.purple.opacity(0.8),
                                        Color.blue.opacity(0.8)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 140, height: 140)
                            .shadow(color: .purple.opacity(0.8), radius: 30, x: 0, y: 0)
                            .shadow(color: .blue.opacity(0.6), radius: 20, x: 0, y: 10)
                        
                        // Inner glow
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.white.opacity(0.3),
                                        Color.clear
                                    ],
                                    center: .topLeading,
                                    startRadius: 0,
                                    endRadius: 70
                                )
                            )
                            .frame(width: 140, height: 140)
                        
                        // Icon
                        Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.3), radius: 5)
                    }
                }
                .scaleEffect(isRecording ? 1.1 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isRecording)
                .disabled(isAnalyzing)
            }
            
            // Analyzing indicator
            if isAnalyzing {
                VStack(spacing: 12) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                        .shadow(color: .purple.opacity(0.5), radius: 10)
                    
                    Text("Analyse en cours...")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            if isRecording {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                    pulseScale = 1.3
                }
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    glowIntensity = 1.0
                }
            }
        }
    }
}

// MARK: - Advanced Audio Visualizer
struct AdvancedAudioVisualizer: View {
    let audioPower: Float
    @State private var animationPhase: Double = 0
    @State private var timer: Timer?
    
    var body: some View {
        ZStack {
            // Background glow
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.purple.opacity(0.2),
                            Color.blue.opacity(0.2)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .blur(radius: 20)
                .frame(height: 150)
            
            HStack(alignment: .center, spacing: 6) {
                ForEach(0..<30, id: \.self) { index in
                    let height = calculateBarHeight(for: index)
                    let glowIntensity = min(1.0, Double(audioPower) * 1.5)
                    
                    ZStack {
                        // Glow effect
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.purple.opacity(0.8 * glowIntensity),
                                        Color.blue.opacity(0.8 * glowIntensity),
                                        Color.purple.opacity(0.8 * glowIntensity)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 6, height: height)
                            .shadow(color: .purple.opacity(0.8 * glowIntensity), radius: 8, x: 0, y: 0)
                            .shadow(color: .blue.opacity(0.6 * glowIntensity), radius: 4, x: 0, y: 0)
                            .blur(radius: 2)
                        
                        // Main bar
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.purple.opacity(0.9),
                                        Color.blue.opacity(0.9),
                                        Color.purple.opacity(0.9)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 6, height: height)
                    }
                    .animation(
                        .spring(response: 0.2, dampingFraction: 0.5)
                        .delay(Double(index) * 0.01),
                        value: height
                    )
                }
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            startAnimation()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    private func calculateBarHeight(for index: Int) -> CGFloat {
        let baseHeight: CGFloat = 15
        let maxHeight: CGFloat = 120
        let powerValue = CGFloat(audioPower)
        
        let phase = Double(index) * 0.25 + animationPhase
        let variation = sin(phase * 2) * 0.4 + 0.6
        
        if audioPower > 0 {
            let height = baseHeight + (maxHeight - baseHeight) * powerValue * CGFloat(variation)
            return max(baseHeight, min(maxHeight, height))
        } else {
            let idleVariation = sin(phase * 1.5) * 0.3 + 0.7
            return baseHeight * CGFloat(idleVariation)
        }
    }
    
    private func startAnimation() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { _ in
            animationPhase += 0.15
        }
    }
}

// MARK: - Result View
struct ResultView: View {
    let result: AudioAnalysisResult
    let onReset: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Transcription Card with Glassmorphism
                if let transcription = result.transcription, !transcription.isEmpty {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack(spacing: 10) {
                                Image(systemName: "text.bubble.fill")
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.purple, .blue],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .font(.title3)
                                
                                Text("Transcription")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Text(transcription)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.9))
                                .lineSpacing(4)
                        }
                        .padding(20)
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                // Main Result Card with 3D Effect
                GlassCard {
                    VStack(spacing: 20) {
                        Text(result.type == "unknown" ? "Mystère..." : (result.title ?? "Inconnu"))
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .purple.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .multilineTextAlignment(.center)
                            .shadow(color: .purple.opacity(0.5), radius: 10)
                        
                        if let year = result.year {
                            Text(String(year))
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        HStack(spacing: 12) {
                            GlowingTag(text: result.sceneType, color: .purple)
                            GlowingTag(text: result.audioSignature.dominantEmotion, color: .orange)
                        }
                    }
                    .padding(25)
                }
                
                // Psycho-Narrative Card
                GlassCard {
                    Text(result.psychologicalImpact)
                        .font(.body)
                        .italic()
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(20)
                }
                
                // Recommendations
                VStack(alignment: .leading, spacing: 15) {
                    Text("Recommandations")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .purple.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .padding(.horizontal)
                    
                    ForEach(Array(result.recommendations.similar.enumerated()), id: \.offset) { index, movie in
                        GlassCard {
                            HStack(spacing: 15) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [.purple.opacity(0.6), .blue.opacity(0.6)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 40, height: 40)
                                    
                                    Image(systemName: "film.fill")
                                        .foregroundColor(.white)
                                        .font(.system(size: 18))
                                }
                                
                                Text(movie)
                                    .foregroundColor(.white)
                                    .font(.system(size: 16, weight: .medium))
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            .padding(16)
                        }
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.1), value: result.recommendations.similar)
                    }
                }
                .padding(.horizontal)
                
                // Reset Button
                Button(action: onReset) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 18, weight: .bold))
                        Text("Nouvelle Écoute")
                            .font(.system(size: 18, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color.purple, Color.blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: .purple.opacity(0.5), radius: 15, x: 0, y: 5)
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
            .padding(.top, 20)
        }
    }
}

// MARK: - Glass Card Component
struct GlassCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.3),
                                        Color.white.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
            )
    }
}

// MARK: - Glowing Tag
struct GlowingTag: View {
    let text: String
    let color: Color
    @State private var glowIntensity: CGFloat = 0.5
    
    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .bold))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(color.opacity(0.3))
                    .overlay(
                        Capsule()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        color.opacity(glowIntensity),
                                        color.opacity(glowIntensity * 0.5)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: color.opacity(glowIntensity * 0.8), radius: 8)
            )
            .foregroundColor(color)
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    glowIntensity = 1.0
                }
            }
    }
}

// MARK: - Particle System
class CineEarParticleSystem: ObservableObject {
    @Published var particles: [CineEarParticle] = []
    
    init() {
        for _ in 0..<50 {
            particles.append(CineEarParticle())
        }
    }
}

struct CineEarParticle: Identifiable {
    let id = UUID()
    var x: CGFloat = CGFloat.random(in: 0...1)
    var y: CGFloat = CGFloat.random(in: 0...1)
    var speed: CGFloat = CGFloat.random(in: 0.001...0.003)
    var size: CGFloat = CGFloat.random(in: 2...6)
    var opacity: Double = Double.random(in: 0.3...0.8)
}

struct CineEarParticleView: View {
    @ObservedObject var system: CineEarParticleSystem
    @State private var animationPhase: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            ForEach(system.particles) { particle in
                let hashValue = Double(particle.id.hashValue)
                let phaseOffset = animationPhase + hashValue
                let offsetX = sin(phaseOffset) * 0.1
                let offsetY = cos(phaseOffset) * 0.1
                let posX = (particle.x + offsetX) * geometry.size.width
                let posY = (particle.y + offsetY) * geometry.size.height
                let particleSize = particle.size * 2
                let purpleOpacity = particle.opacity
                let blueOpacity = particle.opacity * 0.5
                
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.purple.opacity(purpleOpacity),
                                Color.blue.opacity(blueOpacity),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: particle.size
                        )
                    )
                    .frame(width: particleSize, height: particleSize)
                    .position(x: posX, y: posY)
                    .blur(radius: 2)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
                animationPhase = .pi * 2
            }
        }
    }
}

