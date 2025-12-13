import UIKit

// MARK: - Haptic Manager
// Manages all haptic feedback for AI Roulette Cinematic

class HapticManager {
    static let shared = HapticManager()
    
    private let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let selectionGenerator = UISelectionFeedbackGenerator()
    private let notificationGenerator = UINotificationFeedbackGenerator()
    
    private init() {
        impactGenerator.prepare()
        selectionGenerator.prepare()
        notificationGenerator.prepare()
    }
    
    // MARK: - Haptic Patterns
    
    /// Light tap for wheel rotation tick
    func wheelTick() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Medium impact for card swipe success
    func swipeSuccess() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        // Double tap for extra confirmation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
    }
    
    /// Heavy impact for card swipe reject
    func swipeReject() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    /// Neutral feedback for hesitation/bounce
    func swipeHesitation() {
        selectionGenerator.selectionChanged()
    }
    
    /// Success notification (like confirmed)
    func likeConfirmed() {
        notificationGenerator.notificationOccurred(.success)
    }
    
    /// Error notification (no more movies)
    func errorOccurred() {
        notificationGenerator.notificationOccurred(.error)
    }
    
    /// Warning notification (low confidence)
    func warningOccurred() {
        notificationGenerator.notificationOccurred(.warning)
    }
    
    /// Soft impact for particle generation
    func particleGenerated() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Rapid vibration pattern for wheel spin start
    func spinStart() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
    }
    
    /// Rapid vibration pattern for wheel spin end
    func spinEnd() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
    }
    
    /// Complex pattern for AI decision made
    func aiDecisionMade() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        
        // Pulse pattern: medium, light, medium
        generator.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let lightGen = UIImpactFeedbackGenerator(style: .light)
            lightGen.impactOccurred()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let mediumGen = UIImpactFeedbackGenerator(style: .medium)
            mediumGen.impactOccurred()
        }
    }
    
    /// Continuous vibration for loading state
    func loadingVibration(count: Int = 3) {
        for i in 0..<count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) {
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
            }
        }
    }
}
