import SwiftUI

// MARK: - Particle Model

struct Particle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGVector
    var acceleration: CGVector
    var size: CGFloat
    var opacity: Double
    var color: Color
    var rotation: Double
    var lifetime: Double
    var maxLifetime: Double
    var shape: ParticleShape
    
    mutating func update(deltaTime: Double) {
        // Update velocity with acceleration
        velocity.dx += acceleration.dx * deltaTime
        velocity.dy += acceleration.dy * deltaTime
        
        // Update position with velocity
        position.x += velocity.dx * deltaTime
        position.y += velocity.dy * deltaTime
        
        // Update lifetime
        lifetime -= deltaTime
        
        // Update opacity based on lifetime
        let progress = 1.0 - (lifetime / maxLifetime)
        opacity = max(0, 1.0 - progress)
        
        // Add rotation
        rotation += velocity.dx * 0.5
    }
    
    var isAlive: Bool {
        lifetime > 0
    }
}

// MARK: - Particle Shape

enum ParticleShape {
    case circle
    case star
    case square
    case triangle
    case popcorn
    case sparkle
}

// MARK: - Particle Engine

class ParticleEngine: ObservableObject {
    @Published var particles: [Particle] = []
    
    private var displayLink: CADisplayLink?
    private let maxParticles = 500
    
    // MARK: - Particle Emission
    
    /// Emit particles for like/success feedback
    func emitSuccessParticles(at position: CGPoint, count: Int = 30) {
        let colors: [Color] = [
            AIRouletteDesignTokens.Colors.neonGold,
            AIRouletteDesignTokens.Colors.successGreen,
            AIRouletteDesignTokens.Colors.neonCyan,
            AIRouletteDesignTokens.Colors.neonPurple
        ]
        
        let shapes: [ParticleShape] = [.star, .sparkle, .circle, .popcorn]
        
        for _ in 0..<count {
            let angle = Double.random(in: 0..<2 * .pi)
            let speed = Double.random(in: 200...400)
            let velocity = CGVector(
                dx: cos(angle) * speed,
                dy: sin(angle) * speed
            )
            
            let particle = Particle(
                position: position,
                velocity: velocity,
                acceleration: CGVector(dx: 0, dy: 100), // Gravity
                size: CGFloat.random(in: 4...12),
                opacity: 1.0,
                color: colors.randomElement() ?? AIRouletteDesignTokens.Colors.neonGold,
                rotation: Double.random(in: 0..<360),
                lifetime: Double.random(in: 0.8...1.5),
                maxLifetime: Double.random(in: 0.8...1.5),
                shape: shapes.randomElement() ?? .star
            )
            
            particles.append(particle)
        }
        
        startDisplayLink()
    }
    
    /// Emit particles for reject/dislike feedback
    func emitRejectParticles(at position: CGPoint, count: Int = 20) {
        let colors: [Color] = [
            AIRouletteDesignTokens.Colors.rejectRed,
            AIRouletteDesignTokens.Colors.neonPink,
            AIRouletteDesignTokens.Colors.neutralOrange
        ]
        
        for _ in 0..<count {
            let angle = Double.random(in: 0..<2 * .pi)
            let speed = Double.random(in: 150...300)
            let velocity = CGVector(
                dx: cos(angle) * speed,
                dy: sin(angle) * speed
            )
            
            let particle = Particle(
                position: position,
                velocity: velocity,
                acceleration: CGVector(dx: 0, dy: 80),
                size: CGFloat.random(in: 3...8),
                opacity: 1.0,
                color: colors.randomElement() ?? AIRouletteDesignTokens.Colors.rejectRed,
                rotation: Double.random(in: 0..<360),
                lifetime: Double.random(in: 0.6...1.2),
                maxLifetime: Double.random(in: 0.6...1.2),
                shape: .circle
            )
            
            particles.append(particle)
        }
        
        startDisplayLink()
    }
    
    /// Emit confetti-style particles (popcorn theme)
    func emitConfettiParticles(at position: CGPoint, count: Int = 50) {
        let colors: [Color] = [
            AIRouletteDesignTokens.Colors.neonGold,
            AIRouletteDesignTokens.Colors.neonCyan,
            AIRouletteDesignTokens.Colors.neonPurple,
            AIRouletteDesignTokens.Colors.neonPink,
            AIRouletteDesignTokens.Colors.successGreen
        ]
        
        let shapes: [ParticleShape] = [.popcorn, .star, .sparkle]
        
        for _ in 0..<count {
            let angle = Double.random(in: 0..<2 * .pi)
            let speed = Double.random(in: 250...500)
            let velocity = CGVector(
                dx: cos(angle) * speed,
                dy: sin(angle) * speed - 200 // Upward bias
            )
            
            let particle = Particle(
                position: position,
                velocity: velocity,
                acceleration: CGVector(dx: 0, dy: 200), // Strong gravity
                size: CGFloat.random(in: 6...14),
                opacity: 1.0,
                color: colors.randomElement() ?? AIRouletteDesignTokens.Colors.neonGold,
                rotation: Double.random(in: 0..<360),
                lifetime: Double.random(in: 1.0...2.0),
                maxLifetime: Double.random(in: 1.0...2.0),
                shape: shapes.randomElement() ?? .popcorn
            )
            
            particles.append(particle)
        }
        
        startDisplayLink()
    }
    
    /// Emit subtle glow particles
    func emitGlowParticles(at position: CGPoint, count: Int = 15) {
        let colors: [Color] = [
            AIRouletteDesignTokens.Colors.neonCyan,
            AIRouletteDesignTokens.Colors.holoGlow,
            AIRouletteDesignTokens.Colors.neonPurple
        ]
        
        for _ in 0..<count {
            let angle = Double.random(in: 0..<2 * .pi)
            let speed = Double.random(in: 50...150)
            let velocity = CGVector(
                dx: cos(angle) * speed,
                dy: sin(angle) * speed
            )
            
            let particle = Particle(
                position: position,
                velocity: velocity,
                acceleration: CGVector(dx: 0, dy: 0),
                size: CGFloat.random(in: 2...6),
                opacity: 0.8,
                color: colors.randomElement() ?? AIRouletteDesignTokens.Colors.neonCyan,
                rotation: 0,
                lifetime: Double.random(in: 0.5...1.0),
                maxLifetime: Double.random(in: 0.5...1.0),
                shape: .sparkle
            )
            
            particles.append(particle)
        }
        
        startDisplayLink()
    }
    
    // MARK: - Display Link Management
    
    private func startDisplayLink() {
        guard displayLink == nil else { return }
        
        let displayLink = CADisplayLink(
            target: self,
            selector: #selector(update)
        )
        displayLink.preferredFramesPerSecond = 60
        displayLink.add(to: .main, forMode: .common)
        self.displayLink = displayLink
    }
    
    @objc private func update() {
        let deltaTime = 1.0 / 60.0 // 60 FPS
        
        for i in particles.indices {
            particles[i].update(deltaTime: deltaTime)
        }
        
        // Remove dead particles
        particles.removeAll { !$0.isAlive }
        
        // Stop display link if no particles
        if particles.isEmpty {
            displayLink?.invalidate()
            displayLink = nil
        }
        
        // Limit particle count
        if particles.count > maxParticles {
            particles.removeFirst(particles.count - maxParticles)
        }
    }
    
    func clear() {
        particles.removeAll()
        displayLink?.invalidate()
        displayLink = nil
    }
    
    deinit {
        displayLink?.invalidate()
    }
}

// MARK: - Particle View

struct ParticleView: View {
    @ObservedObject var engine: ParticleEngine
    
    var body: some View {
        Canvas { context, size in
            for particle in engine.particles {
                var path = Path()
                
                switch particle.shape {
                case .circle:
                    path.addEllipse(in: CGRect(
                        x: particle.position.x - particle.size / 2,
                        y: particle.position.y - particle.size / 2,
                        width: particle.size,
                        height: particle.size
                    ))
                    
                case .star:
                    path = createStarPath(at: particle.position, size: particle.size)
                    
                case .square:
                    path.addRect(CGRect(
                        x: particle.position.x - particle.size / 2,
                        y: particle.position.y - particle.size / 2,
                        width: particle.size,
                        height: particle.size
                    ))
                    
                case .triangle:
                    path = createTrianglePath(at: particle.position, size: particle.size)
                    
                case .popcorn:
                    path = createPopcornPath(at: particle.position, size: particle.size)
                    
                case .sparkle:
                    path = createSparklePath(at: particle.position, size: particle.size)
                }
                
                var contextCopy = context
                contextCopy.opacity = particle.opacity
                contextCopy.fill(path, with: .color(particle.color))
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Shape Creators
    
    private func createStarPath(at position: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        let points = 5
        let radius = size / 2
        let innerRadius = radius * 0.4
        
        for i in 0..<points * 2 {
            let angle = CGFloat(i) * .pi / CGFloat(points)
            let r = i % 2 == 0 ? radius : innerRadius
            let x = position.x + r * sin(angle)
            let y = position.y - r * cos(angle)
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
    
    private func createTrianglePath(at position: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        let height = size * 0.866
        path.move(to: CGPoint(x: position.x, y: position.y - height / 2))
        path.addLine(to: CGPoint(x: position.x + size / 2, y: position.y + height / 2))
        path.addLine(to: CGPoint(x: position.x - size / 2, y: position.y + height / 2))
        path.closeSubpath()
        return path
    }
    
    private func createPopcornPath(at position: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        // Simple popcorn shape: multiple circles clustered
        let r = size / 3
        path.addEllipse(in: CGRect(x: position.x - r, y: position.y - r, width: r * 2, height: r * 2))
        path.addEllipse(in: CGRect(x: position.x + r / 2, y: position.y - r / 2, width: r * 2, height: r * 2))
        path.addEllipse(in: CGRect(x: position.x - r / 2, y: position.y + r / 2, width: r * 2, height: r * 2))
        return path
    }
    
    private func createSparklePath(at position: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        let r = size / 2
        // Cross pattern
        path.move(to: CGPoint(x: position.x - r, y: position.y))
        path.addLine(to: CGPoint(x: position.x + r, y: position.y))
        path.move(to: CGPoint(x: position.x, y: position.y - r))
        path.addLine(to: CGPoint(x: position.x, y: position.y + r))
        return path
    }
}
