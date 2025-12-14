import SwiftUI

struct AuroraBackground: View {
    @State private var animate = false
    
    // Premium Vibrant Colors
    private let colors = [
        Color(hex: "#FF0080"), // Hot Pink
        Color(hex: "#7928CA"), // Deep Violet
        Color(hex: "#00DFD8"), // Cyan/Teal
        Color(hex: "#4A00E0"), // Electric Blue
        Color(hex: "#FF4D4D")  // Soft Red/Orange Accent
    ]
    
    var body: some View {
        ZStack {
            // 1. Deep Space Background (Lighter/Clearer)
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "#1E1235"), // Lighter Deep Purple
                    Color(hex: "#381A5C"), // Lighter Rich Violet
                    Color(hex: "#231966")  // Lighter Navy Blue
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // 2. Animated Glowing Orbs (The "Aurora")
            GeometryReader { geometry in
                ZStack {
                    // Orb 1: Cyan/Teal (Top Left movement)
                    EllipticalGradient(colors: [colors[2], .clear], center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
                        .frame(width: geometry.size.width * 1.2, height: geometry.size.width * 1.2)
                        .offset(x: animate ? -100 : 100, y: animate ? -150 : 50)
                        .opacity(0.6)
                        .blur(radius: 80)
                        .animation(.easeInOut(duration: 8).repeatForever(autoreverses: true), value: animate)
                    
                    // Orb 2: Deep Violet (Bottom Right movement)
                    EllipticalGradient(colors: [colors[1], .clear], center: .center, startRadiusFraction: 0, endRadiusFraction: 0.6)
                        .frame(width: geometry.size.width, height: geometry.size.width)
                        .offset(x: animate ? 150 : -50, y: animate ? 200 : -50)
                        .opacity(0.5)
                        .blur(radius: 60)
                        .animation(.easeInOut(duration: 12).repeatForever(autoreverses: true), value: animate)
                    
                    // Orb 3: Hot Pink (Center pulsating)
                    EllipticalGradient(colors: [colors[0], .clear], center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
                        .frame(width: geometry.size.width * 0.8, height: geometry.size.width * 0.8)
                        .offset(x: animate ? -50 : 50, y: animate ? 50 : -50)
                        .opacity(0.4)
                        .blur(radius: 70)
                        .scaleEffect(animate ? 1.2 : 0.9)
                        .animation(.easeInOut(duration: 7).repeatForever(autoreverses: true), value: animate)
                    
                    // Orb 4: Electric Blue (Crossing)
                    EllipticalGradient(colors: [colors[3], .clear], center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
                        .frame(width: geometry.size.width * 1.1, height: geometry.size.width * 1.1)
                        .offset(x: animate ? 100 : -100, y: animate ? -100 : 150)
                        .opacity(0.4)
                        .blur(radius: 60)
                        .blendMode(.plusLighter) // Enhances brightness where they overlap
                        .animation(.easeInOut(duration: 10).repeatForever(autoreverses: true), value: animate)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .ignoresSafeArea()
            
            // 3. Subtle Particle/Star Field
            StarField()
                .opacity(0.7)
                .ignoresSafeArea()
            
            // 4. Overlay for depth (Vignette)
            RadialGradient(
                gradient: Gradient(colors: [.clear, .black.opacity(0.1)]),
                center: .center,
                startRadius: 200,
                endRadius: 800
            )
            .ignoresSafeArea()
        }
        .onAppear {
            animate.toggle()
        }
    }
}

// MARK: - Helper Views

struct EllipticalGradient: View {
    var colors: [Color]
    var center: UnitPoint
    var startRadiusFraction: CGFloat
    var endRadiusFraction: CGFloat
    
    var body: some View {
        GeometryReader { geometry in
            RadialGradient(
                gradient: Gradient(colors: colors),
                center: center,
                startRadius: geometry.size.width * startRadiusFraction,
                endRadius: geometry.size.width * endRadiusFraction
            )
        }
    }
}

struct StarField: View {
    var body: some View {
        GeometryReader { geometry in
            ForEach(0..<20) { i in
                AuroraStarView(screenSize: geometry.size)
            }
        }
    }
}

struct AuroraStarView: View {
    let screenSize: CGSize
    @State private var opacity: Double = Double.random(in: 0.3...1.0)
    @State private var scale: CGFloat = CGFloat.random(in: 0.5...1.5)
    
    // Random position fixed per view init
    private let position: CGPoint
    
    init(screenSize: CGSize) {
        self.screenSize = screenSize
        self.position = CGPoint(
            x: CGFloat.random(in: 0...screenSize.width),
            y: CGFloat.random(in: 0...screenSize.height)
        )
    }
    
    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 2, height: 2)
            .position(position)
            .opacity(opacity)
            .scaleEffect(scale)
            .shadow(color: .white, radius: 2, x: 0, y: 0) // Glow effect
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: Double.random(in: 2...4))
                        .repeatForever(autoreverses: true)
                ) {
                    opacity = Double.random(in: 0.3...1.0)
                    scale = CGFloat.random(in: 0.5...1.5)
                }
            }
    }
}

struct AuroraBackground_Previews: PreviewProvider {
    static var previews: some View {
        AuroraBackground()
    }
}
