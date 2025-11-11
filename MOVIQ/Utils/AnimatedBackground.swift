import SwiftUI

struct AnimatedBackground: View {
    @State private var animateGradient = false
    
    var body: some View {
        LinearGradient(
            colors: [
                Color.primaryPurple.opacity(0.85),
                Color.black
            ],
            startPoint: animateGradient ? .topLeading : .bottomTrailing,
            endPoint: animateGradient ? .bottomTrailing : .topLeading
        )
        .animation(.easeInOut(duration: 6).repeatForever(autoreverses: true), value: animateGradient)
        .onAppear {
            animateGradient = true
        }
        .ignoresSafeArea()
    }
}

#Preview {
    AnimatedBackground()
}
