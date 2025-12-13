import SwiftUI

// MARK: - Swipe Direction

enum SwipeDirection {
    case left  // Dislike
    case right // Like
    case none
}

// MARK: - Swipe Engine

class SwipeEngine: ObservableObject {
    @Published var swipeOffset: CGFloat = 0
    @Published var swipeRotation: Double = 0
    @Published var swipeOpacity: Double = 1.0
    @Published var swipeDirection: SwipeDirection = .none
    @Published var isHesitating: Bool = false
    
    private var lastVelocity: CGFloat = 0
    private var dragStartX: CGFloat = 0
    private let swipeThreshold: CGFloat = 100
    private let hesitationThreshold: CGFloat = 30
    
    // MARK: - Drag Handling
    
    func onDragChanged(value: DragGesture.Value) {
        let translation = value.translation.width
        dragStartX = value.startLocation.x
        
        swipeOffset = translation
        swipeRotation = Double(translation) * 0.1
        
        // Determine direction
        if translation > hesitationThreshold {
            swipeDirection = .right
            HapticManager.shared.swipeHesitation()
        } else if translation < -hesitationThreshold {
            swipeDirection = .left
            HapticManager.shared.swipeHesitation()
        } else {
            swipeDirection = .none
        }
        
        // Calculate opacity based on swipe distance
        let maxDistance: CGFloat = 200
        let distance = abs(translation)
        swipeOpacity = max(0.3, 1.0 - (distance / maxDistance) * 0.7)
        
        // Detect hesitation (small movements)
        isHesitating = abs(translation) < hesitationThreshold && translation != 0
    }
    
    func onDragEnded(value: DragGesture.Value) {
        let translation = value.translation.width
        lastVelocity = value.velocity.width
        
        // Determine if swipe is complete
        let isSwipeComplete = abs(translation) > swipeThreshold || abs(lastVelocity) > 1000
        
        if isSwipeComplete {
            let isLike = translation > 0
            completeSwipe(isLike: isLike)
        } else {
            // Bounce back
            bounceBack()
        }
    }
    
    // MARK: - Swipe Completion
    
    private func completeSwipe(isLike: Bool) {
        let direction = isLike ? "right" : "left"
        let finalOffset: CGFloat = isLike ? 500 : -500
        
        // Haptic feedback
        if isLike {
            HapticManager.shared.swipeSuccess()
            HapticManager.shared.likeConfirmed()
        } else {
            HapticManager.shared.swipeReject()
        }
        
        // Animate swipe out
        withAnimation(AIRouletteDesignTokens.Springs.bouncySpring) {
            swipeOffset = finalOffset
            swipeRotation = isLike ? 20 : -20
            swipeOpacity = 0
        }
    }
    
    private func bounceBack() {
        HapticManager.shared.swipeHesitation()
        
        withAnimation(AIRouletteDesignTokens.Springs.elasticSpring) {
            swipeOffset = 0
            swipeRotation = 0
            swipeOpacity = 1.0
            swipeDirection = .none
            isHesitating = false
        }
    }
    
    // MARK: - Reset
    
    func reset() {
        swipeOffset = 0
        swipeRotation = 0
        swipeOpacity = 1.0
        swipeDirection = .none
        isHesitating = false
        lastVelocity = 0
    }
    
    // MARK: - AI Decision (Automatic Swipe)
    
    func performAISwipe(isLike: Bool, duration: Double = 0.6) {
        HapticManager.shared.aiDecisionMade()
        
        let finalOffset: CGFloat = isLike ? 500 : -500
        
        withAnimation(.easeOut(duration: duration)) {
            swipeOffset = finalOffset
            swipeRotation = isLike ? 25 : -25
            swipeOpacity = 0
        }
    }
}

// MARK: - Swipe Gesture View Modifier

struct SwipeGestureModifier: ViewModifier {
    @ObservedObject var engine: SwipeEngine
    let onSwipeComplete: (Bool) -> Void
    
    func body(content: Content) -> some View {
        content
            .gesture(
                DragGesture()
                    .onChanged { value in
                        engine.onDragChanged(value: value)
                    }
                    .onEnded { value in
                        engine.onDragEnded(value: value)
                        
                        // Determine if swipe was completed
                        let translation = value.translation.width
                        let isSwipeComplete = abs(translation) > 100 || abs(value.velocity.width) > 1000
                        
                        if isSwipeComplete {
                            let isLike = translation > 0
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                onSwipeComplete(isLike)
                            }
                        }
                    }
            )
    }
}

extension View {
    func swipeGesture(
        engine: SwipeEngine,
        onSwipeComplete: @escaping (Bool) -> Void
    ) -> some View {
        modifier(SwipeGestureModifier(engine: engine, onSwipeComplete: onSwipeComplete))
    }
}

// MARK: - Swipe Feedback Overlay

struct SwipeFeedbackOverlay: View {
    @ObservedObject var engine: SwipeEngine
    @ObservedObject var particleEngine: ParticleEngine
    
    var body: some View {
        ZStack {
            // Like indicator (right)
            if engine.swipeDirection == .right {
                VStack {
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 40))
                                .foregroundColor(AIRouletteDesignTokens.Colors.successGreen)
                            
                            Text("LIKE")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(AIRouletteDesignTokens.Colors.successGreen)
                        }
                        
                        Spacer()
                    }
                    .padding(24)
                    
                    Spacer()
                }
                .opacity(min(1.0, Double(abs(engine.swipeOffset)) / 150.0))
            }
            
            // Dislike indicator (left)
            if engine.swipeDirection == .left {
                VStack {
                    HStack {
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 8) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(AIRouletteDesignTokens.Colors.rejectRed)
                            
                            Text("PASS")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(AIRouletteDesignTokens.Colors.rejectRed)
                        }
                        .padding(24)
                    }
                    
                    Spacer()
                }
                .opacity(min(1.0, Double(abs(engine.swipeOffset)) / 150.0))
            }
            
            // Hesitation indicator
            if engine.isHesitating {
                VStack {
                    HStack {
                        Spacer()
                        
                        VStack(spacing: 8) {
                            Image(systemName: "questionmark.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(AIRouletteDesignTokens.Colors.neutralOrange)
                            
                            Text("Thinking...")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(AIRouletteDesignTokens.Colors.neutralOrange)
                        }
                        .padding(16)
                        .background(AIRouletteDesignTokens.Colors.moviqDark.opacity(0.8))
                        .cornerRadius(12)
                        
                        Spacer()
                    }
                    .padding(24)
                    
                    Spacer()
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Preview

#if DEBUG
struct SwipeEngine_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            AIRouletteDesignTokens.Colors.moviqDark
                .ignoresSafeArea()
            
            VStack {
                Text("Swipe left or right")
                    .foregroundColor(.white)
                
                Spacer()
                
                RoundedRectangle(cornerRadius: 20)
                    .fill(AIRouletteDesignTokens.Colors.moviqPurple)
                    .frame(height: 300)
                    .padding(24)
                
                Spacer()
            }
        }
    }
}
#endif
