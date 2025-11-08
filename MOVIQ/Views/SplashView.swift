import SwiftUI
import AVKit

struct SplashView: View {
    @StateObject private var appViewModel = AppViewModel()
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
            } else {
                // ✅ Main content based on authentication state
                if appViewModel.isCheckingAuth {
                    loadingView
                } else if appViewModel.isAuthenticated {
                    if appViewModel.shouldShowOnboarding {
                        OnboardingView(username: appViewModel.userProfile?.username ?? "")
                            .environmentObject(appViewModel)
                            .transition(.opacity)
                    } else {
                        HomeView()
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
        .onAppear {
            startAnimations()
        }
    }

    // MARK: - Splash Screen
    private var splashScreen: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()

            LinearGradient(
                colors: [
                    Color.black.opacity(0.55),
                    Color.primaryPurple.opacity(0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                // 🌀 Logo MOVIQ
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color.primaryPurple.opacity(0.6),
                                    Color.blue.opacity(0.4),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 10,
                                endRadius: 150
                            )
                        )
                        .frame(width: animateLogo ? 320 : 140, height: animateLogo ? 320 : 140)
                        .blur(radius: animateGlow ? 60 : 30)
                        .scaleEffect(animateGlow ? 1.1 : 0.9)
                        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateGlow)

                    Image("moviq_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: animateLogo ? 200 : 90, height: animateLogo ? 200 : 90)
                        .opacity(animateLogo ? 1 : 0)
                        .scaleEffect(exitAnimation ? 3.0 : (animateLogo ? 1 : 0.6))
                        .shadow(color: .white.opacity(0.8), radius: 35)
                        .shadow(color: .primaryPurple.opacity(0.9), radius: 45)
                        .animation(.easeOut(duration: 1.2), value: animateLogo)
                        .animation(.easeInOut(duration: 0.8), value: exitAnimation)
                }

                // ✨ Texte MOVIQ
                VStack(spacing: 8) {
                    Text("MOVIQ")
                        .font(.system(size: 50, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(animateText ? 1 : 0)
                        .scaleEffect(animateText ? 1 : 0.8)
                        .shadow(color: .primaryPurple.opacity(0.9), radius: 20)
                        .animation(.easeOut(duration: 1.0).delay(0.5), value: animateText)

                    Text("Connecting unique talents with opportunity.")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                        .opacity(animateText ? 1 : 0)
                        .offset(y: animateText ? 0 : 15)
                        .animation(.easeOut(duration: 1.0).delay(0.8), value: animateText)
                }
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

#Preview {
    SplashView()
}
