//
//  IntroOnboardingView.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  Informational onboarding shown on first app launch

import SwiftUI
import AVKit

struct IntroOnboardingView: View {
    @Binding var hasSeenIntro: Bool
    @State private var currentPage = 0
    @State private var animateContent = false
    @State private var autoAdvanceTimer: Timer?
    
    var body: some View {
        ZStack {
            // 🎬 Fond d'affiches de films animées (version simplifiée)
            SimpleMovieBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 40)
                
                // 🌀 Logo MOVIQ en haut (petit et discret)
                ZStack {
                    // Fallback si le logo n'existe pas
                    Text("MOVIQ")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .primaryPurple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    // Logo image si disponible
                    Image("moviq_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50, height: 50)
                }
                .shadow(color: .white.opacity(0.3), radius: 10)
                .opacity(animateContent ? 1 : 0)
                .scaleEffect(animateContent ? 1 : 0.8)
                
                Spacer()
                    .frame(height: 12)
                
                // 🧭 Pages d'onboarding (prend tout l'espace)
                TabView(selection: $currentPage) {
                    ForEach(Array(introPages.enumerated()), id: \.offset) { index, page in
                        IntroPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
                .animation(.easeInOut, value: currentPage)
                .onChange(of: currentPage) { oldValue, newValue in
                    // Si on glisse au-delà de la dernière page, terminer l'onboarding
                    if currentPage >= introPages.count {
                        completeIntro()
                    } else {
                        // Relancer le timer pour la nouvelle page
                        startAutoAdvanceTimer()
                    }
                }
                
                Spacer()
                    .frame(height: 36)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateContent = true
            }
            // Démarrer le timer automatique
            startAutoAdvanceTimer()
        }
        .onDisappear {
            // Nettoyer le timer quand la vue disparaît
            autoAdvanceTimer?.invalidate()
        }
    }
    
    private func startAutoAdvanceTimer() {
        // Invalider le timer existant
        autoAdvanceTimer?.invalidate()
        
        // Créer un nouveau timer de 4 secondes
        autoAdvanceTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: false) { _ in
            withAnimation {
                if currentPage < introPages.count - 1 {
                    // Passer à la page suivante
                    currentPage += 1
                } else {
                    // Dernière page atteinte, terminer l'onboarding
                    completeIntro()
                }
            }
        }
    }
    
    private func completeIntro() {
        withAnimation {
            hasSeenIntro = true
        }
    }
}

// MARK: - Intro Page View
struct IntroPageView: View {
    let page: IntroPage
    @State private var animate = false
    @State private var iconScale = false
    @State private var iconRotate = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Icon/Symbol with enhanced animations
            ZStack {
                // Outer glow circle
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.primaryPurple.opacity(0.4),
                                Color.blue.opacity(0.2),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 90
                        )
                    )
                    .frame(width: 110, height: 110)
                    .blur(radius: 18)
                    .scaleEffect(animate ? 1.12 : 0.95)
                    .opacity(animate ? 0.8 : 0.55)
                
                // Inner glow
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.primaryPurple.opacity(0.3),
                                Color.blue.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 90, height: 90)
                    .blur(radius: 10)
                    .scaleEffect(iconScale ? 1.06 : 0.97)
                
                // Icon with gradient
                Image(systemName: page.iconName)
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .primaryPurple.opacity(0.9), .blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .white.opacity(0.5), radius: 20)
                    .shadow(color: .primaryPurple.opacity(0.8), radius: 30)
                    .scaleEffect(animate ? 1 : 0.8)
                    .opacity(animate ? 1 : 0)
                    .rotationEffect(.degrees(iconRotate ? 0 : -5))
            }
            .frame(height: 110)
            
            Spacer()
                .frame(height: 16)
            
            // Title
            Text(page.title)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .opacity(animate ? 1 : 0)
                .offset(y: animate ? 0 : 16)
            
            Spacer()
                .frame(height: 10)
            
            // Description
            Text(page.description)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, 28)
                .opacity(animate ? 1 : 0)
                .offset(y: animate ? 0 : 14)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                animate = true
            }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true).delay(0.5)) {
                iconScale = true
            }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) {
                iconRotate = true
            }
        }
        .onDisappear {
            animate = false
        }
    }
}

// MARK: - Intro Page Model
struct IntroPage: Identifiable {
    let id = UUID()
    let iconName: String
    let title: String
    let description: String
}

// MARK: - Intro Pages Data
let introPages = [
    IntroPage(
        iconName: "film.stack",
        title: "Welcome to MOVIQ",
        description: "The intelligent cinema platform that revolutionizes your movie experience with AI, social features, and interactive entertainment."
    ),
    IntroPage(
        iconName: "brain.head.profile",
        title: "AI-Powered Recommendations",
        description: "Get personalized movie suggestions based on your mood, emotions, and preferences. Let AI understand what you want to watch."
    ),
    IntroPage(
        iconName: "camera.viewfinder",
        title: "Visual Recognition",
        description: "Identify movies instantly from screenshots or scenes. Point your camera and discover films in seconds."
    ),
    IntroPage(
        iconName: "bubble.left.and.bubble.right",
        title: "Smart Chatbot",
        description: "Chat with our AI assistant about movies, get recommendations, discuss plot details, and explore cinema like never before."
    ),
    IntroPage(
        iconName: "person.3",
        title: "Social Community",
        description: "Connect with fellow cinema lovers, share reviews, create lists, and discover what's trending in your network."
    ),
    IntroPage(
        iconName: "gamecontroller",
        title: "Multiplayer Games",
        description: "Challenge friends with cinema quizzes, trivia games, and interactive challenges. Make movie discovery fun!"
    )
]

#Preview {
    IntroOnboardingView(hasSeenIntro: .constant(false))
}
