import SwiftUI

struct NebulaButton: View {
    let title: String
    var icon: String? = nil
    var isEnabled: Bool = true
    var isLoading: Bool = false
    var isSecondary: Bool = false
    var height: CGFloat = 50
    var cornerRadius: CGFloat = 25
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            NebulaVisuals(
                title: title,
                icon: icon,
                isEnabled: isEnabled,
                isLoading: isLoading,
                isSecondary: isSecondary,
                height: height,
                cornerRadius: cornerRadius
            )
        }
        .buttonStyle(NebulaScaleButtonStyle())
        .disabled(isLoading || !isEnabled)
    }
}

// MARK: - Reusable Visuals for Nebula Style (NavigationLinks, etc.)
struct NebulaVisuals: View {
    let title: String
    var icon: String? = nil
    var isEnabled: Bool = true
    var isLoading: Bool = false
    var isSecondary: Bool = false
    var height: CGFloat = 50
    var cornerRadius: CGFloat = 25
    
    var body: some View {
        ZStack {
            if isSecondary {
                // Secondary Style: Glassy/Bordered
                Color.white.opacity(0.1)
            } else {
                // 1. Professional Gradient (Deep Royal Purple -> Vibrant Brand Purple)
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#4A00E0"), // Deep Electric Purple
                        Color(hex: "#8E2DE2")  // Rich Violet
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
                
                // 2. Subtle Top Highlight (Studio Light Effect)
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0.2),
                        Color.clear
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            
            // 3. Content
            if isLoading {
                ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
            } else {
                HStack(spacing: 12) {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.headline)
                    }
                    Text(title)
                        .font(.system(size: 17, weight: .semibold, design: .default)) // Cleaner font
                        .tracking(0.5)
                }
                .foregroundColor(.white)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background(isSecondary ? Color.clear : Color(hex: "#4A00E0")) // Fallback
        .cornerRadius(cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: isSecondary ? 
                            [Color.white.opacity(0.3), Color.white.opacity(0.3)] : 
                            [Color.white.opacity(0.3), Color.white.opacity(0.0)]
                        ),
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: isSecondary ? 1.5 : 1
                )
        )
        // Elegant shadow, not neon glow
        .shadow(color: Color.black.opacity(isSecondary ? 0.1 : 0.25), radius: 10, x: 0, y: 5)
        .opacity(isEnabled ? 1.0 : 0.5) // Dim if disabled
    }
}

// Custom Button Style for press animation
struct NebulaScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct NebulaButton_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack {
                NebulaButton(title: "Get Started", action: {})
                NebulaButton(title: "Loading", isLoading: true, action: {})
            }
            .padding()
        }
    }
}
