import SwiftUI

// Floating mood badge for top-right corner
struct MoodBadgeFloating: View {
    let mood: Mood
    let size: CGFloat
    
    init(mood: Mood, size: CGFloat = 50) {
        self.mood = mood
        self.size = size
    }
    
    var body: some View {
        ZStack {
            // Outer glow rings
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            mood.color.opacity(0.4),
                            mood.color.opacity(0.2),
                            mood.color.opacity(0.05),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: size * 0.3,
                        endRadius: size * 0.9
                    )
                )
                .frame(width: size * 1.8, height: size * 1.8)
                .blur(radius: 8)
            
            // Middle glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            mood.color.opacity(0.6),
                            mood.color.opacity(0.3)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.5
                    )
                )
                .frame(width: size * 1.2, height: size * 1.2)
                .blur(radius: 4)
            
            // Main circle with gradient border
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "#1E0A3A").opacity(0.95),
                            Color(hex: "#2D0F56").opacity(0.9)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    mood.color.opacity(0.8),
                                    mood.color.opacity(0.5)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )
            
            // SF Symbol Icon
            Image(systemName: mood.icon)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            mood.color.opacity(0.9),
                            mood.color.opacity(0.7)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: mood.color.opacity(0.5), radius: 4, x: 0, y: 2)
        }
        .frame(width: size * 1.8, height: size * 1.8)
    }
}

struct MoodBadge_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 40) {
                HStack(spacing: 40) {
                    MoodBadgeFloating(mood: .happy, size: 50)
                    MoodBadgeFloating(mood: .sad, size: 50)
                    MoodBadgeFloating(mood: .thriller, size: 50)
                }
                
                HStack(spacing: 40) {
                    MoodBadgeFloating(mood: .excited, size: 60)
                    MoodBadgeFloating(mood: .angry, size: 60)
                    MoodBadgeFloating(mood: .neutral, size: 60)
                }
            }
            .padding()
        }
    }
}

