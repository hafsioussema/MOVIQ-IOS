import SwiftUI

struct RouletteEntryView: View {
    @Environment(\.dismiss) var dismiss
    @State private var showRoulette = false
    @State private var animateIcon = false
    
    var body: some View {
        ZStack {
            // Elegant gradient background
            LinearGradient(
                colors: [
                    Color(hex: "6B4CE5"),
                    Color(hex: "4A2C9A"),
                    Color(hex: "1a1a2e")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 40) {
                    // Animated roulette icon
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.1))
                            .frame(width: 200, height: 200)
                        
                        Image(systemName: "die.face.5.fill")
                            .font(.system(size: 100))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(animateIcon ? 360 : 0))
                            .animation(
                                Animation.linear(duration: 3)
                                    .repeatForever(autoreverses: false),
                                value: animateIcon
                            )
                    }
                    .padding(.top, 40)
                    
                    // Main title
                    VStack(spacing: 12) {
                        Text("Movie Roulette")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("🎬 Discover your next favorite film")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                        
                        Text("Swipe through movies and let AI learn your preferences to suggest films tailored just for you")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .padding(.top, 8)
                    }
                    
                    // Gesture guide
                    VStack(spacing: 20) {
                        Text("How to use:")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.bottom, 8)
                        
                        GestureCard(
                            icon: "arrow.right.circle.fill",
                            color: .green,
                            title: "Swipe RIGHT",
                            description: "I like this movie ❤️"
                        )
                        
                        GestureCard(
                            icon: "arrow.left.circle.fill",
                            color: .red,
                            title: "Swipe LEFT",
                            description: "Not interested 👎"
                        )
                        
                        GestureCard(
                            icon: "arrow.up.circle.fill",
                            color: .blue,
                            title: "Swipe UP",
                            description: "Add to my list 💾"
                        )
                        
                        GestureCard(
                            icon: "hand.tap.fill",
                            color: .orange,
                            title: "TAP the card",
                            description: "View details ℹ️"
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Benefits
                    VStack(alignment: .leading, spacing: 16) {
                        Text("✨ Benefits")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.bottom, 4)
                        
                        BenefitRow(icon: "bolt.fill", text: "Quick and fun discovery")
                        BenefitRow(icon: "brain.head.profile", text: "AI learns your taste automatically")
                        BenefitRow(icon: "chart.line.uptrend.xyaxis", text: "Suggestions improve over time")
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Start button
                    Button(action: {
                        showRoulette = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Text("Start Roulette")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "6B4CE5"), Color(hex: "8B6CE5")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color(hex: "6B4CE5").opacity(0.4), radius: 15, x: 0, y: 8)
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            animateIcon = true
        }
        .fullScreenCover(isPresented: $showRoulette) {
            MovieRouletteView()
        }
        .onChange(of: showRoulette) { isPresented in
            // Quand MovieRouletteView est fermé (showRoulette devient false),
            // fermer aussi RouletteEntryView pour revenir à recommendation_home
            if !isPresented {
                dismiss()
            }
        }
    }
}

struct GestureCard: View {
    let icon: String
    let color: Color
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 56, height: 56)
                
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct BenefitRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.yellow.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .foregroundColor(.yellow)
                    .font(.system(size: 18, weight: .semibold))
            }
            
            Text(text)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
        }
    }
}
