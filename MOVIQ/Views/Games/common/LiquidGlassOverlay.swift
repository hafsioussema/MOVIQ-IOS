import SwiftUI

struct LiquidGlass: View {
    var body: some View {
        RadialGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.25),
                Color.white.opacity(0.05),
                Color.clear
            ]),
            center: .center,
            startRadius: 20,
            endRadius: 500
        )
        .blendMode(.screen)
        .allowsHitTesting(false)
    }
}

