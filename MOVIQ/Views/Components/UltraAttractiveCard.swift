import SwiftUI

// MARK: - Ultra Attractive Card with Glassmorphism & Animations
struct UltraAttractiveCard: View {
    let systemIcon: String
    let title: String
    let subtitle: String
    let gradient: [Color]
    var height: CGFloat = 140
    
    @State private var isPressed = false
    @State private var particleOffset: CGFloat = 0
    @State private var glowIntensity: Double = 0.3
    
    // Stable particle positions
    private let particleData: [(x: CGFloat, y: CGFloat, size: CGFloat)] = [
        (x: 30, y: 0, size: 8),
        (x: 80, y: 30, size: 6),
        (x: 120, y: 60, size: 10),
        (x: 50, y: 90, size: 7),
        (x: 100, y: 120, size: 9)
    ]
    
    var body: some View {
        ZStack {
            // Background gradient
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Glassmorphism layer
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .opacity(0.3)
            
            // Floating particles effect
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: particleData[index].size, height: particleData[index].size)
                    .offset(
                        x: particleData[index].x,
                        y: particleOffset + particleData[index].y
                    )
                    .blur(radius: 2)
            }
            
            // Large watermark icon with gradient
            GeometryReader { geo in
                Image(systemName: systemIcon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width * 0.75, height: geo.size.width * 0.75)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.25),
                                Color.white.opacity(0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .offset(x: geo.size.width * 0.15, y: -geo.size.height * 0.05)
                    .rotationEffect(.degrees(15))
            }
            .allowsHitTesting(false)
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Spacer()
                
                // Icon badge
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 44, height: 44)
                        .blur(radius: 8)
                    
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: systemIcon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                }
                .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                
                Spacer().frame(height: 8)
                
                // Title
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: Color.black.opacity(0.3), radius: 2, x: 0, y: 1)
                
                // Subtitle
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .shadow(color: Color.black.opacity(0.2), radius: 1, x: 0, y: 1)
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            
            // Glow effect on press
            if isPressed {
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(glowIntensity), lineWidth: 2)
                    .blur(radius: 8)
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.4),
                            Color.white.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: gradient.first?.opacity(0.4) ?? Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onAppear {
            // Animate particles
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                particleOffset = -200
            }
            
            // Animate glow
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                glowIntensity = 0.6
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// MARK: - Community Card with 3D Effect
struct CommunityUltraCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let gradient: [Color]
    var height: CGFloat = 160
    
    @State private var rotationX: Double = 0
    @State private var rotationY: Double = 0
    @State private var shimmerOffset: CGFloat = -200
    
    var body: some View {
        ZStack {
            // Base gradient
            RoundedRectangle(cornerRadius: 28)
                .fill(
                    LinearGradient(
                        colors: gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Shimmer effect
            GeometryReader { geo in
                LinearGradient(
                    colors: [
                        Color.clear,
                        Color.white.opacity(0.3),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 100)
                .offset(x: shimmerOffset)
                .blur(radius: 20)
            }
            .allowsHitTesting(false)
            
            // Glassmorphism
            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)
                .opacity(0.25)
            
            // Mesh gradient overlay
            RoundedRectangle(cornerRadius: 28)
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.2),
                            Color.clear
                        ],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: 200
                    )
                )
                .blendMode(.overlay)
            
            // Content
            HStack(spacing: 16) {
                // Icon with glow
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 70, height: 70)
                        .blur(radius: 15)
                    
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 70, height: 70)
                    
                    Text(icon)
                        .font(.system(size: 32))
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(20)
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.5),
                            Color.white.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
        .shadow(color: gradient.first?.opacity(0.5) ?? Color.black.opacity(0.3), radius: 25, x: 0, y: 12)
        .rotation3DEffect(
            .degrees(rotationX),
            axis: (x: 1, y: 0, z: 0),
            perspective: 0.5
        )
        .rotation3DEffect(
            .degrees(rotationY),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.5
        )
        .onAppear {
            // Shimmer animation
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                shimmerOffset = 400
            }
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    rotationY = Double(value.translation.width / 20)
                    rotationX = Double(-value.translation.height / 20)
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        rotationX = 0
                        rotationY = 0
                    }
                }
        )
    }
}

// MARK: - Preview
struct UltraAttractiveCard_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            AuroraBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                UltraAttractiveCard(
                    systemIcon: "brain.head.profile",
                    title: "Suggestion",
                    subtitle: "Personalized movie",
                    gradient: [Color(hex: "667eea"), Color(hex: "764ba2")]
                )
                .frame(width: 170)
                
                CommunityUltraCard(
                    icon: "🎬",
                    title: "Community News",
                    subtitle: "Latest updates from the cinema world",
                    gradient: [Color(hex: "f093fb"), Color(hex: "f5576c")]
                )
                .padding(.horizontal)
            }
        }
    }
}
