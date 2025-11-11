import SwiftUI

struct RecommandationHomeView: View {
    var body: some View {
        ZStack {
            AnimatedBackground() // 🌌 le fond dynamique

            VStack(spacing: 25) {
                Text("🎬 Module Recommandation")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .shadow(color: .purple.opacity(0.5), radius: 10)
                
                NavigationLink(destination: SuggestionView()) {
                    RecoButton(title: "🧠 Suggestions intelligentes")
                }
                NavigationLink(destination: ChatbotView()) {
                    RecoButton(title: "💬 Chatbot Cinéma")
                }
                NavigationLink(destination: VisionView()) {
                    RecoButton(title: "🎥 Vision & Analyse d’images")
                }
                NavigationLink(destination: StatsView()) {
                    RecoButton(title: "📊 Statistiques de visionnage")
                }
            }
            .padding()
        }
        .navigationTitle("Recommandation")
    }
}

struct RecoButton: View {
    let title: String
    var body: some View {
        Text(title)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [.purple.opacity(0.9), .pink.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(14)
            .shadow(color: .purple.opacity(0.6), radius: 10, y: 5)
    }
}


#Preview {
    RecommandationHomeView()
}
