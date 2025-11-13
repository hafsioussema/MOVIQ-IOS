import SwiftUI

struct ReactionButton: View {
    let systemName: String
    var count: Int = 0
    var tint: Color = Color(hex: "#A259FF")

    @State private var isPressed = false
    @State private var localCount: Int

    init(systemName: String, count: Int = 0, tint: Color = Color(hex: "#A259FF")) {
        self.systemName = systemName
        self.count = count
        self.tint = tint
        _localCount = State(initialValue: count)
    }

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed.toggle()
                localCount = isPressed ? localCount + 1 : max(0, localCount - 1)
            }
        }) {
            HStack(spacing: 8) {
                Image(systemName: isPressed ? "\(systemName).fill" : systemName)
                    .font(.system(size: 20, weight: .regular))
                    .foregroundColor(isPressed ? tint : Color.white.opacity(0.7))
                    .scaleEffect(isPressed ? 1.15 : 1.0)

                if localCount > 0 {
                    Text("\(localCount >= 1000 ? String(format: "%.1fk", Double(localCount) / 1000.0) : "\(localCount)")")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.9))
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ReactionButton_Previews: PreviewProvider {
    static var previews: some View {
        ZStack { Color.black.opacity(0.9).edgesIgnoringSafeArea(.all)
            HStack { ReactionButton(systemName: "heart.fill", count: 12); ReactionButton(systemName: "bubble.right.fill", count: 3, tint: .green) }
        }
        .previewLayout(.sizeThatFits)
    }
}
