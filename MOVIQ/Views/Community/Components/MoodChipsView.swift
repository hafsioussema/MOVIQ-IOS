import SwiftUI

struct MoodChipsView: View {
    let selectedMood: Mood?
    let onMoodChange: (Mood?) -> Void
    
    private let moods: [Mood] = [.happy, .excited, .sad, .angry, .thriller, .neutral]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                // All mood button (clears filter)
                Button(action: {
                    onMoodChange(nil)
                }) {
                    HStack(spacing: 6) {
                        Text("All")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(selectedMood == nil ? 
                        LinearGradient(
                            colors: [Color(hex: "#A259FF"), Color(hex: "#6C63FF")],
                            startPoint: .leading,
                            endPoint: .trailing
                        ) : 
                        LinearGradient(
                            colors: [Color.white.opacity(0.05), Color.white.opacity(0.05)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(selectedMood == nil ? .white : Color.white.opacity(0.7))
                    .cornerRadius(18)
                }
                
                // Individual mood buttons
                ForEach(moods, id: \.self) { mood in
                    Button(action: {
                        onMoodChange(mood)
                    }) {
                        HStack(spacing: 6) {
                            Text(mood.emoji)
                                .font(.system(size: 14))
                            Text(mood.rawValue.capitalized)
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(selectedMood == mood ? 
                            LinearGradient(
                                colors: [Color(hex: "#A259FF"), Color(hex: "#6C63FF")],
                                startPoint: .leading,
                                endPoint: .trailing
                            ) : 
                            LinearGradient(
                                colors: [Color.white.opacity(0.05), Color.white.opacity(0.05)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(selectedMood == mood ? .white : Color.white.opacity(0.7))
                        .cornerRadius(18)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }
}

struct MoodChipsView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                MoodChipsView(selectedMood: .happy, onMoodChange: { _ in })
                MoodChipsView(selectedMood: nil, onMoodChange: { _ in })
            }
        }
        .previewDevice("iPhone 14")
    }
}
