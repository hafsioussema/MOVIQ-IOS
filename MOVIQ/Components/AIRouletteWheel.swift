import SwiftUI

// MARK: - AI Roulette Wheel Component
// Holographic 3D animated wheel with glow, halo, and neon effects

struct AIRouletteWheel: View {
    @State private var rotation: Double = 0
    @State private var glowOpacity: Double = 0.6
    @State private var haloScale: CGFloat = 1.0
    @State private var isSpinning: Bool = false
    
    let size: CGFloat = AIRouletteDesignTokens.Sizes.wheelDiameter
    let onSpinComplete: (() -> Void)?
    
    var body: some View {
        ZStack {
            // MARK: - Outer Halo (Dynamic Glow)
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            AIRouletteDesignTokens.Colors.neonCyan.opacity(0.4),
                            AIRouletteDesignTokens.Colors.neonPurple.opacity(0.4),
                            AIRouletteDesignTokens.Colors.neonPink.opacity(0.4),
                            AIRouletteDesignTokens.Colors.neonGold.opacity(0.4),
                            AIRouletteDesignTokens.Colors.neonCyan.opacity(0.4)
                        ]),
                        center: .center,
                        angle: .degrees(rotation)
                    ),
                    lineWidth: AIRouletteDesignTokens.Sizes.wheelHaloWidth
                )
                .frame(width: size + AIRouletteDesignTokens.Sizes.wheelHaloWidth * 2)
                .scaleEffect(haloScale)
                .opacity(glowOpacity)
            
            // MARK: - Main Wheel Circle
            Circle()
                .fill(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            AIRouletteDesignTokens.Colors.neonCyan,
                            AIRouletteDesignTokens.Colors.neonPurple,
                            AIRouletteDesignTokens.Colors.neonPink,
                            AIRouletteDesignTokens.Colors.neonGold,
                            AIRouletteDesignTokens.Colors.neonCyan
                        ]),
                        center: .center,
                        angle: .degrees(rotation)
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    AIRouletteDesignTokens.Colors.holoBright,
                                    AIRouletteDesignTokens.Colors.holoGlow
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: AIRouletteDesignTokens.Sizes.wheelBorderWidth
                        )
                )
                .shadow(color: AIRouletteDesignTokens.Colors.neonCyan.opacity(0.8), radius: 30, x: 0, y: 0)
                .shadow(color: AIRouletteDesignTokens.Colors.neonPurple.opacity(0.6), radius: 20, x: 0, y: 0)
            
            // MARK: - Wheel Segments (Radial Lines)
            Canvas { context, size in
                let segmentCount = 12
                for i in 0..<segmentCount {
                    let angle = CGFloat(i) * (360.0 / CGFloat(segmentCount))
                    let radians = angle * .pi / 180
                    
                    let startX = (size.width / 2) * cos(radians)
                    let startY = (size.height / 2) * sin(radians)
                    let endX = (size.width / 2 + 20) * cos(radians)
                    let endY = (size.height / 2 + 20) * sin(radians)
                    
                    var path = Path()
                    path.move(to: CGPoint(x: startX, y: startY))
                    path.addLine(to: CGPoint(x: endX, y: endY))
                    
                    let color = i % 2 == 0 ? 
                        AIRouletteDesignTokens.Colors.neonCyan :
                        AIRouletteDesignTokens.Colors.neonPurple
                    
                    context.stroke(
                        path,
                        with: .color(color.opacity(0.8)),
                        lineWidth: 2
                    )
                }
            }
            .frame(width: size, height: size)
            
            // MARK: - Center Orb (Glowing Core)
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            AIRouletteDesignTokens.Colors.holoBright,
                            AIRouletteDesignTokens.Colors.neonCyan.opacity(0.8),
                            AIRouletteDesignTokens.Colors.neonPurple.opacity(0.6)
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: 40
                    )
                )
                .frame(width: 60, height: 60)
                .shadow(color: AIRouletteDesignTokens.Colors.neonCyan, radius: 20, x: 0, y: 0)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    AIRouletteDesignTokens.Colors.neonCyan,
                                    AIRouletteDesignTokens.Colors.neonPurple
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
            
            // MARK: - Rotating Indicator (Top)
            VStack {
                Triangle()
                    .fill(AIRouletteDesignTokens.Colors.neonGold)
                    .frame(width: 12, height: 16)
                    .shadow(color: AIRouletteDesignTokens.Colors.neonGold, radius: 8, x: 0, y: 0)
                
                Spacer()
            }
            .frame(height: size / 2 + 30)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(rotation))
        .onAppear {
            startContinuousRotation()
            startGlowAnimation()
            startHaloAnimation()
        }
        .onTapGesture {
            if !isSpinning {
                spin {
                    onSpinComplete?()
                }
            }
        }
    }
    
    // MARK: - Animation Methods
    
    private func startContinuousRotation() {
        withAnimation(.linear(duration: AIRouletteDesignTokens.Timings.wheelRotationDuration).repeatForever(autoreverses: false)) {
            rotation = 360
        }
    }
    
    private func startGlowAnimation() {
        withAnimation(.easeInOut(duration: AIRouletteDesignTokens.Timings.glowPulseDuration).repeatForever(autoreverses: true)) {
            glowOpacity = 1.0
        }
    }
    
    private func startHaloAnimation() {
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
            haloScale = 1.2
        }
    }
    
    func spin(duration: Double = 2.5, completion: @escaping () -> Void) {
        isSpinning = true
        HapticManager.shared.spinStart()
        
        let finalRotation = rotation + 360 * 5 + Double.random(in: 0..<360)
        
        withAnimation(.easeOut(duration: duration)) {
            rotation = finalRotation
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            HapticManager.shared.spinEnd()
            isSpinning = false
            completion()
        }
    }
}

// MARK: - Triangle Shape (Indicator)

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Preview

#if DEBUG
struct AIRouletteWheel_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            AIRouletteDesignTokens.Colors.moviqDark
                .ignoresSafeArea()
            
            AIRouletteWheel(onSpinComplete: nil)
        }
    }
}
#endif
