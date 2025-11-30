import SwiftUI

struct EmotionButton: View {
    let emoji: String
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(emoji)
                    .font(.system(size: 18))
                Text(label)
                    .font(.system(size: 14, weight: .semibold))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                isSelected ? 
                    Color(hex: "#A259FF").opacity(0.4) : 
                    Color(hex: "#3D2355").opacity(0.3)
            )
            .foregroundColor(.white)
            .cornerRadius(25)
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(isSelected ? Color(hex: "#A259FF") : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct EmotionButton_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            HStack(spacing: 12) {
                EmotionButton(emoji: "😊", label: "Happy", isSelected: true, action: {})
                EmotionButton(emoji: "😢", label: "Sad", isSelected: false, action: {})
                EmotionButton(emoji: "😡", label: "Angry", isSelected: false, action: {})
                Spacer()
            }
            .padding()
        }
        .previewDevice("iPhone 14")
    }
}
