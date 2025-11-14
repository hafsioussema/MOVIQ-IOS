import SwiftUI

struct TagButton: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void
    
    init(text: String, isSelected: Bool = false, action: @escaping () -> Void = {}) {
        self.text = text
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(hex: "#3D2355").opacity(0.6))
                .foregroundColor(.white)
                .cornerRadius(20)
        }
    }
}

struct TagButton_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            HStack {
                TagButton(text: "#Amazing", isSelected: false, action: {})
                TagButton(text: "#Trending", isSelected: true, action: {})
                Spacer()
            }
            .padding()
        }
        .previewDevice("iPhone 14")
    }
}
