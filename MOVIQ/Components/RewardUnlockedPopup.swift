import SwiftUI

struct RewardUnlockedPopup: View {
    let reward: String
    let bonusSpinsAwarded: Int
    let newSpinsRemaining: Int
    @Binding var isPresented: Bool
    
    @State private var scale: CGFloat = 0
    @State private var opacity: Double = 0
    @State private var particleEmission = false
    @State private var confettiPosition: CGFloat = 0
    
    var rewardTitle: String {
        switch reward {
        case let s where s.contains("spins_5"): return "🎲 Maître des 5 Spins"
        case let s where s.contains("spins_max"): return "⚡ Champion de la Roulette!"
        case let s where s.contains("streak_7"): return "🔥 Semaine Complète"
        case let s where s.contains("streak_30"): return "👑 Champion 30 Jours"
        default: return "🏆 Récompense Débloquée!"
        }
    }
    
    var rewardDescription: String {
        switch reward {
        case let s where s.contains("spins_5"): 
            return "Vous avez utilisé 5 spins! Gardez votre dynamique!"
        case let s where s.contains("spins_max"): 
            return "Vous avez utilisé TOUS vos spins! Revêtez demain!"
        case let s where s.contains("streak_7"): 
            return "7 jours consécutifs! Vous êtes une machine!"
        case let s where s.contains("streak_30"): 
            return "30 jours! Vous êtes une LÉGENDE!"
        default: 
            return "Beau travail! Continuez ainsi!"
        }
    }
    
    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black
                .opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isPresented = false
                    }
                }
            
            VStack(spacing: 20) {
                // Confetti effect (animated circles)
                ForEach(0..<10, id: \.self) { index in
                    ConfettiParticle(
                        emoji: ["🎉", "🎊", "⭐", "✨", "🌟"][index % 5],
                        delay: Double(index) * 0.05,
                        duration: 2.0
                    )
                }
                
                VStack(spacing: 16) {
                    // Animated trophy icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 1, green: 0.85, blue: 0),
                                        Color(red: 1, green: 0.65, blue: 0)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                        
                        Text("🏆")
                            .font(.system(size: 60))
                            .scaleEffect(scale * 1.1)
                            .rotationEffect(.degrees(Double(scale) * 360))
                    }
                    
                    VStack(spacing: 8) {
                        Text(rewardTitle)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text(rewardDescription)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                    }
                    
                    // Bonus spins display
                    if bonusSpinsAwarded > 0 {
                        VStack(spacing: 4) {
                            Text("+\(bonusSpinsAwarded) Spins Bonus!")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
                            
                            Text("Vous avez maintenant \(newSpinsRemaining) spins")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .background(Color(red: 1, green: 0.85, blue: 0).opacity(0.15))
                        .cornerRadius(12)
                    }
                    
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isPresented = false
                        }
                    }) {
                        Text("Continuer 🎮")
                            .font(.system(size: 14, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .foregroundColor(Color(red: 0.1, green: 0.1, blue: 0.18))
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.42, green: 0.30, blue: 0.90),
                                        Color(red: 0.55, green: 0.42, blue: 0.90)
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                    }
                }
                .padding(20)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.15, green: 0.15, blue: 0.25),
                            Color(red: 0.12, green: 0.12, blue: 0.22)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(20)
                .padding(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.42, green: 0.30, blue: 0.90).opacity(0.5),
                                    Color(red: 1, green: 0.85, blue: 0).opacity(0.3)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .padding(20)
                )
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1
                opacity = 1
            }
        }
    }
}

struct ConfettiParticle: View {
    let emoji: String
    let delay: Double
    let duration: Double
    
    @State private var isAnimating = false
    
    var body: some View {
        Text(emoji)
            .font(.system(size: 32))
            .offset(
                x: CGFloat.random(in: -100...100),
                y: isAnimating ? 400 : -50
            )
            .opacity(isAnimating ? 0 : 1)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: duration).delay(delay)
                ) {
                    isAnimating = true
                }
            }
    }
}

#Preview {
    ZStack {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.1, green: 0.1, blue: 0.18),
                Color(red: 0.09, green: 0.13, blue: 0.24)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        
        RewardUnlockedPopup(
            reward: "streak_7",
            bonusSpinsAwarded: 5,
            newSpinsRemaining: 15,
            isPresented: .constant(true)
        )
    }
}
