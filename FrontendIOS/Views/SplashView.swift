import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var animateLogo = false
    @State private var animateText = false
    @State private var animateBackground = false
    
    var body: some View {
        ZStack {
            // 🌈 Fond animé
            LinearGradient(
                colors: animateBackground
                    ? [Color(hex: "#A259FF"), Color(hex: "#CBA0FF")]
                    : [Color(hex: "#CBA0FF"), Color(hex: "#A259FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateBackground)
            
            VStack(spacing: 20) {
                // 🌀 Logo Planora (tu mettras ton image ici)
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: animateLogo ? 180 : 60, height: animateLogo ? 180 : 60)
                        .scaleEffect(animateLogo ? 1.2 : 0.8)
                        .animation(.easeInOut(duration: 1.3), value: animateLogo)
                    
                    Image("planora_logo") // 🔹 mets ton logo dans Assets.xcassets
                        .resizable()
                        .scaledToFit()
                        .frame(width: 110, height: 110)
                        .opacity(animateLogo ? 1 : 0)
                        .scaleEffect(animateLogo ? 1 : 0.8)
                        .shadow(color: .white.opacity(0.3), radius: 10, x: 0, y: 5)
                        .animation(.easeOut(duration: 1.0).delay(0.3), value: animateLogo)
                }
                
                // ✨ Texte animé
                Text("Planora")
                    .font(.system(size: 38, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .opacity(animateText ? 1 : 0)
                    .offset(y: animateText ? 0 : 15)
                    .animation(.easeOut(duration: 1.0).delay(0.8), value: animateText)
                
                Text("Smart Planning, Simplified.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .opacity(animateText ? 1 : 0)
                    .offset(y: animateText ? 0 : 20)
                    .animation(.easeOut(duration: 1.2).delay(1.1), value: animateText)
            }
            .onAppear {
                animateLogo = true
                animateText = true
                animateBackground = true
                
                // ⏱️ Transition automatique vers LoginView après 3s
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    withAnimation(.easeInOut(duration: 0.8)) {
                        isActive = true
                    }
                }
            }
            
            // 🚀 Transition douce vers LoginView
            if isActive {
                LoginView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
                    .zIndex(1)
            }
        }
    }
}

#Preview {
    SplashView()
}
