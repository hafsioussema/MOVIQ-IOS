import SwiftUI

struct RouletteEntryView: View {
    @State private var showRoulette = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "6B4CE5"), Color(hex: "1a1a2e")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Icône roulette
                    Image(systemName: "die.face.5.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.white)
                    
                    // Titre principal
                    Text("Movie Roulette")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    // Description
                    VStack(spacing: 15) {
                        Text("🎬 Découvre ton prochain film en swipant")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text("L'app apprend de tes choix pour te proposer des films de plus en plus adaptés à tes goûts")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 20)
                    
                    // Guide des gestes
                    VStack(spacing: 20) {
                        Text("Comment utiliser :")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        GestureCard(
                            icon: "arrow.right.circle.fill",
                            color: .green,
                            title: "Swipe DROITE",
                            description: "J'aime ce film ❤️"
                        )
                        
                        GestureCard(
                            icon: "arrow.left.circle.fill",
                            color: .red,
                            title: "Swipe GAUCHE",
                            description: "Pas intéressé 👎"
                        )
                        
                        GestureCard(
                            icon: "arrow.up.circle.fill",
                            color: .blue,
                            title: "Swipe HAUT",
                            description: "Ajouter à ma liste 💾"
                        )
                        
                        GestureCard(
                            icon: "hand.tap.fill",
                            color: .orange,
                            title: "TAP sur la carte",
                            description: "Voir les détails ℹ️"
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Avantages
                    VStack(alignment: .leading, spacing: 12) {
                        Text("✨ Avantages")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        BenefitRow(icon: "bolt.fill", text: "Découverte rapide et fun")
                        BenefitRow(icon: "brain.head.profile", text: "L'app apprend tes goûts automatiquement")
                        BenefitRow(icon: "chart.line.uptrend.xyaxis", text: "Suggestions qui s'améliorent avec le temps")
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Bouton
                    Button(action: {
                        showRoulette = true
                    }) {
                        Text("🎰 Commencer la roulette")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color(hex: "6B4CE5"))
                            .cornerRadius(15)
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                }
                .padding(.vertical, 40)
            }
        }
        .fullScreenCover(isPresented: $showRoulette) {
            MovieRouletteView()
        }
    }
}

struct GestureCard: View {
    let icon: String
    let color: Color
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct BenefitRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.yellow)
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.9))
        }
    }
}

