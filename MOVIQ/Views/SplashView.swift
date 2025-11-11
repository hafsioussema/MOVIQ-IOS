import SwiftUI
import AVKit

struct SplashView: View {
    @StateObject private var appViewModel = AppViewModel()
    @AppStorage("hasSeenIntroOnboarding") private var hasSeenIntroOnboarding = false
    @State private var showSplash = true
    @State private var animateLogo = false
    @State private var animateText = false
    @State private var animateGlow = false
    @State private var exitAnimation = false

    var body: some View {
        ZStack {
            if showSplash {
                splashScreen
                    .transition(.opacity)
            } else if !hasSeenIntroOnboarding {
                // 🎬 Show intro onboarding on first launch
                IntroOnboardingView(hasSeenIntro: $hasSeenIntroOnboarding)
                    .transition(.opacity)
            } else {
                // ✅ Main content based on authentication state
                if appViewModel.isCheckingAuth {
                    loadingView
                } else if appViewModel.isAuthenticated {
                    if appViewModel.shouldShowOnboarding {
                        CompleteOnboardingView(username: appViewModel.userProfile?.username ?? "")
                            .environmentObject(appViewModel)
                            .transition(.opacity)
                    } else {
                        MainView()
                            .environmentObject(appViewModel)
                            .transition(.opacity)
                    }
                } else {
                    LoginView()
                        .environmentObject(appViewModel)
                        .transition(.opacity)
                }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: showSplash)
        .animation(.easeInOut(duration: 0.5), value: hasSeenIntroOnboarding)
        .onAppear {
            startAnimations()
        }
    }

    // MARK: - Splash Screen
    private var splashScreen: some View {
        ZStack {
            // 🎥 Fond vidéo
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()

            // 🌫️ Dégradé amélioré avec plus de profondeur
            LinearGradient(
                colors: [
                    Color.black.opacity(0.7),
                    Color.primaryPurple.opacity(0.4),
                    Color.black.opacity(0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // ✨ Particules flottantes d'arrière-plan
            if animateLogo {
                ForEach(0..<8, id: \.self) { index in
                    Circle()
                        .fill(Color.primaryPurple.opacity(0.2))
                        .frame(width: CGFloat.random(in: 20...60))
                        .offset(
                            x: CGFloat.random(in: -150...150),
                            y: CGFloat.random(in: -300...300)
                        )
                        .blur(radius: 20)
                        .scaleEffect(animateGlow ? 1.3 : 0.7)
                        .animation(
                            .easeInOut(duration: Double.random(in: 2...4))
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                            value: animateGlow
                        )
                }
            }

            VStack(spacing: 50) {
                Spacer()
                
                // 🌀 Logo MOVIQ avec animations améliorées
                ZStack {
                    // Cercle extérieur pulsant
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.primaryPurple.opacity(0.6),
                                    Color.blue.opacity(0.4),
                                    Color.cyan.opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .frame(width: animateLogo ? 240 : 120, height: animateLogo ? 240 : 120)
                        .blur(radius: 2)
                        .scaleEffect(animateGlow ? 1.15 : 0.95)
                        .opacity(animateGlow ? 0.8 : 0.4)
                        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateGlow)
                    
                    // Glow principal
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color.primaryPurple.opacity(0.7),
                                    Color.blue.opacity(0.5),
                                    Color.cyan.opacity(0.3),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 10,
                                endRadius: 140
                            )
                        )
                        .frame(width: animateLogo ? 280 : 100, height: animateLogo ? 280 : 100)
                        .blur(radius: animateGlow ? 50 : 25)
                        .scaleEffect(animateGlow ? 1.2 : 0.9)
                        .animation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true), value: animateGlow)
                    
                    // Logo avec effet de rebond
                    Image("moviq_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: animateLogo ? 160 : 80, height: animateLogo ? 160 : 80)
                        .opacity(animateLogo ? 1 : 0)
                        .shadow(color: .white.opacity(0.9), radius: 30)
                        .shadow(color: .primaryPurple.opacity(0.9), radius: 40)
                        .shadow(color: .cyan.opacity(0.6), radius: 50)
                        .rotationEffect(.degrees(animateLogo ? 0 : -10))
                        .animation(.spring(response: 0.8, dampingFraction: 0.6, blendDuration: 0.3), value: animateLogo)
                        .scaleEffect(exitAnimation ? 1.3 : 1)
                        .opacity(exitAnimation ? 0 : 1)
                }

                // ✨ Texte MOVIQ avec effet gradient animé
                VStack(spacing: 12) {
                    ZStack {
                        // Effet de glow derrière le texte
                        Text("MOVIQ")
                            .font(.system(size: 58, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color.primaryPurple.opacity(0.8),
                                        Color.blue.opacity(0.8)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .blur(radius: 15)
                            .opacity(0.8)
                        
                        // Texte principal avec gradient animé
                        Text("MOVIQ")
                            .font(.system(size: 58, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color.white,
                                        Color.primaryPurple.opacity(0.9),
                                        Color.cyan.opacity(0.8),
                                        Color.white
                                    ],
                                    startPoint: animateGlow ? .leading : .trailing,
                                    endPoint: animateGlow ? .trailing : .leading
                                )
                            )
                            .shadow(color: .primaryPurple.opacity(0.9), radius: 25)
                            .shadow(color: .white.opacity(0.5), radius: 15)
                    }
                    .opacity(animateText ? 1 : 0)
                    .scaleEffect(animateText ? 1 : 0.7)
                    .offset(y: animateText ? 0 : 20)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: animateText)
                    .scaleEffect(exitAnimation ? 1.2 : 1)
                    .opacity(exitAnimation ? 0 : 1)

                    // Tagline avec effet de typing
                    HStack(spacing: 4) {
                        Text("Connecting")
                            .foregroundColor(.white.opacity(0.95))
                        Text("unique talents")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.primaryPurple, .cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .fontWeight(.semibold)
                        Text("with opportunity.")
                            .foregroundColor(.white.opacity(0.95))
                    }
                    .font(.system(size: 16))
                    .opacity(animateText ? 1 : 0)
                    .offset(y: animateText ? 0 : 15)
                    .animation(.easeOut(duration: 0.8).delay(0.6), value: animateText)
                    .opacity(exitAnimation ? 0 : 1)
                    
                    // Barre de chargement
                    if animateText {
                        LoadingBar()
                            .padding(.top, 20)
                            .opacity(exitAnimation ? 0 : 1)
                    }
                }
                
                Spacer()
            }
        }
    }

    // MARK: - Loading View
    private var loadingView: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 20) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .primaryPurple))
                    .scaleEffect(1.5)
                Text("Loading...")
                    .foregroundColor(.white)
                    .font(.subheadline)
            }
        }
    }

    // MARK: - Animations
    private func startAnimations() {
        animateLogo = true
        animateText = true
        animateGlow = true

        // 🔁 Exit animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
            withAnimation(.easeInOut(duration: 0.8)) {
                exitAnimation = true
            }
        }

        // 🚀 Transition vers le contenu principal
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) {
            withAnimation(.easeInOut(duration: 0.9)) {
                showSplash = false
            }
        }
    }
}

// MARK: - Loading Bar Component
struct LoadingBar: View {
    @State private var loadingProgress: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 8) {
            // Barre de progression
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 4)
                    
                    // Progress avec gradient
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.primaryPurple,
                                    Color.cyan,
                                    Color.blue
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * loadingProgress, height: 4)
                        .shadow(color: .primaryPurple.opacity(0.8), radius: 8)
                        .animation(.easeInOut(duration: 2.5), value: loadingProgress)
                }
            }
            .frame(height: 4)
            .frame(maxWidth: 200)
            
            // Texte de chargement
            Text("Loading...")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
                .fontWeight(.medium)
        }
        .onAppear {
            withAnimation {
                loadingProgress = 1.0
            }
        }
    }
}

#Preview {
    SplashView()
}
