import SwiftUI

// MARK: - AI Roulette Design Tokens
// Premium cinematic holographic design system for MOVIQ AI Roulette

struct AIRouletteDesignTokens {
    // MARK: - Colors (Neon Holographic Palette)
    
    struct Colors {
        // Primary neon colors
        static let neonCyan = Color(red: 0.0, green: 1.0, blue: 1.0)
        static let neonPurple = Color(red: 0.8, green: 0.0, blue: 1.0)
        static let neonGold = Color(red: 1.0, green: 0.84, blue: 0.0)
        static let neonPink = Color(red: 1.0, green: 0.0, blue: 0.75)
        
        // MOVIQ brand colors
        static let moviqPurple = Color(red: 0.6, green: 0.2, blue: 1.0)
        static let moviqBlue = Color(red: 0.2, green: 0.4, blue: 1.0)
        static let moviqDark = Color(red: 0.08, green: 0.08, blue: 0.12)
        
        // Holographic accents
        static let holoBright = Color(red: 0.95, green: 0.95, blue: 1.0)
        static let holoGlow = Color(red: 0.3, green: 0.8, blue: 1.0)
        
        // Feedback colors
        static let successGreen = Color(red: 0.2, green: 1.0, blue: 0.6)
        static let rejectRed = Color(red: 1.0, green: 0.2, blue: 0.4)
        static let neutralOrange = Color(red: 1.0, green: 0.6, blue: 0.2)
    }
    
    // MARK: - Gradients
    
    struct Gradients {
        // Holographic wheel gradient
        static let wheelGradient = LinearGradient(
            gradient: Gradient(colors: [
                Colors.neonCyan,
                Colors.neonPurple,
                Colors.neonPink,
                Colors.neonGold,
                Colors.neonCyan
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        // Card background gradient
        static let cardGradient = LinearGradient(
            gradient: Gradient(colors: [
                Colors.moviqDark.opacity(0.8),
                Colors.moviqPurple.opacity(0.3)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        // Success glow gradient
        static let successGradient = RadialGradient(
            gradient: Gradient(colors: [
                Colors.successGreen.opacity(0.8),
                Colors.successGreen.opacity(0.0)
            ]),
            center: .center,
            startRadius: 0,
            endRadius: 100
        )
        
        // Reject glow gradient
        static let rejectGradient = RadialGradient(
            gradient: Gradient(colors: [
                Colors.rejectRed.opacity(0.8),
                Colors.rejectRed.opacity(0.0)
            ]),
            center: .center,
            startRadius: 0,
            endRadius: 100
        )
        
        // Neon sweep gradient (for rotating animations)
        static func neonSweepGradient(rotation: Double) -> AngularGradient {
            AngularGradient(
                gradient: Gradient(colors: [
                    Colors.neonCyan,
                    Colors.neonPurple,
                    Colors.neonPink,
                    Colors.neonGold,
                    Colors.neonCyan
                ]),
                center: .center,
                angle: .degrees(rotation)
            )
        }
    }
    
    // MARK: - Shadows & Glows
    
    struct Effects {
        // Holographic glow shadow - using shadow modifier values
        static let holoGlowColor = Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.6)
        static let holoGlowRadius: CGFloat = 20
        
        // Neon purple glow
        static let purpleGlowColor = Color(red: 0.8, green: 0.0, blue: 1.0).opacity(0.5)
        static let purpleGlowRadius: CGFloat = 15
        
        // Volumetric shadow for cards
        static let volumetricShadowColor = Color.black.opacity(0.4)
        static let volumetricShadowRadius: CGFloat = 30
    }
    
    // MARK: - Animation Timings
    
    struct Timings {
        // Wheel rotation
        static let wheelRotationDuration: Double = 8.0
        static let wheelSpinDuration: Double = 2.5
        
        // Card animations
        static let cardSwipeDuration: Double = 0.4
        static let cardScaleDuration: Double = 0.3
        static let cardFadeDuration: Double = 0.25
        
        // Particle animations
        static let particleLifetime: Double = 1.5
        static let particleSpawnRate: Double = 0.02
        
        // Haptic feedback
        static let hapticDuration: Double = 0.1
        
        // Glow pulse
        static let glowPulseDuration: Double = 2.0
        
        // Transition between cards
        static let transitionDuration: Double = 0.5
    }
    
    // MARK: - Sizes
    
    struct Sizes {
        // Wheel dimensions
        static let wheelDiameter: CGFloat = 280
        static let wheelBorderWidth: CGFloat = 8
        static let wheelHaloWidth: CGFloat = 40
        
        // Card dimensions
        static let cardWidth: CGFloat = 280
        static let cardHeight: CGFloat = 420
        static let cardCornerRadius: CGFloat = 24
        
        // Particle sizes
        static let particleSmall: CGFloat = 4
        static let particleMedium: CGFloat = 8
        static let particleLarge: CGFloat = 12
        
        // Spacing
        static let spacingSmall: CGFloat = 8
        static let spacingMedium: CGFloat = 16
        static let spacingLarge: CGFloat = 24
    }
    
    // MARK: - Spring Animations
    
    struct Springs {
        // Bouncy spring for card swipe
        static let bouncySpring = Animation.spring(
            response: 0.5,
            dampingFraction: 0.6,
            blendDuration: 0.2
        )
        
        // Smooth spring for scale
        static let smoothSpring = Animation.spring(
            response: 0.4,
            dampingFraction: 0.8,
            blendDuration: 0.15
        )
        
        // Elastic spring for hesitation
        static let elasticSpring = Animation.spring(
            response: 0.6,
            dampingFraction: 0.5,
            blendDuration: 0.25
        )
        
        // Smooth easing for transitions
        static let smoothEasing = Animation.easeInOut(duration: 0.4)
    }
    
    // MARK: - Opacity Values
    
    struct Opacity {
        static let full: Double = 1.0
        static let high: Double = 0.8
        static let medium: Double = 0.6
        static let low: Double = 0.3
        static let veryLow: Double = 0.1
        static let none: Double = 0.0
    }
}

// MARK: - Easing Functions

struct EasingFunctions {
    // Cubic easing
    static func easeInCubic(_ t: Double) -> Double {
        t * t * t
    }
    
    static func easeOutCubic(_ t: Double) -> Double {
        let t = t - 1
        return t * t * t + 1
    }
    
    static func easeInOutCubic(_ t: Double) -> Double {
        if t < 0.5 {
            return 4 * t * t * t
        } else {
            let t = 2 * t - 2
            return 0.5 * t * t * t + 1
        }
    }
    
    // Elastic easing
    static func easeOutElastic(_ t: Double) -> Double {
        let c5 = (2 * .pi) / 4.5
        return t == 0 ? 0 : t == 1 ? 1 : pow(2, -10 * t) * sin((t * 10 - 0.75) * c5) + 1
    }
    
    // Bounce easing
    static func easeOutBounce(_ t: Double) -> Double {
        let n1 = 7.5625
        let d1 = 2.75
        
        if t < 1 / d1 {
            return n1 * t * t
        } else if t < 2 / d1 {
            return n1 * (t - 1.5 / d1) * (t - 1.5 / d1) + 0.75
        } else if t < 2.5 / d1 {
            return n1 * (t - 2.25 / d1) * (t - 2.25 / d1) + 0.9375
        } else {
            return n1 * (t - 2.625 / d1) * (t - 2.625 / d1) + 0.984375
        }
    }
}

// MARK: - Animation Modifiers

extension Animation {
    static var holoSpin: Animation {
        Animation.linear(duration: AIRouletteDesignTokens.Timings.wheelRotationDuration)
            .repeatForever(autoreverses: false)
    }
    
    static var cardSwipe: Animation {
        AIRouletteDesignTokens.Springs.bouncySpring
    }
    
    static var glowPulse: Animation {
        Animation.easeInOut(duration: AIRouletteDesignTokens.Timings.glowPulseDuration)
            .repeatForever(autoreverses: true)
    }
}
