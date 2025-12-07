import SwiftUI

// Shared UI components for recommendation module
enum UIConstants {
    static let cardRadius: CGFloat = 14
    static let cardPadding: CGFloat = 14
}

struct RectangleFeatureCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let gradient: [Color]

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(icon)
                .font(.system(size: 26))
                .frame(width: 56, height: 56)
                .background(.thinMaterial)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.08), lineWidth: 0.5))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(2)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.white.opacity(0.8))
                .font(.system(size: 16, weight: .semibold))
        }
        .padding(UIConstants.cardPadding)
        .background(
            RoundedRectangle(cornerRadius: UIConstants.cardRadius)
                .fill(
                    LinearGradient(
                        colors: gradient.map { $0.opacity(0.95) },
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(RoundedRectangle(cornerRadius: UIConstants.cardRadius).stroke(Color.white.opacity(0.03), lineWidth: 0.5))
        .shadow(color: gradient.first?.opacity(0.25) ?? Color.black.opacity(0.2), radius: 12, x: 0, y: 6)
    }
}

struct PrimaryButton: View {
    let title: String
    let systemImage: String?
    var isLoading: Bool = false
    var gradient: [Color] = [Color.purple, Color.pink]
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                } else {
                    if let systemImage = systemImage {
                        Image(systemName: systemImage)
                    }
                    Text(title)
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
            )
            .foregroundColor(.white)
            .shadow(color: gradient.first?.opacity(0.25) ?? Color.black.opacity(0.15), radius: 10, x: 0, y: 6)
        }
    }
}

struct CardContainer<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .background(RoundedRectangle(cornerRadius: UIConstants.cardRadius).fill(Color.white.opacity(0.05)))
            .overlay(RoundedRectangle(cornerRadius: UIConstants.cardRadius).stroke(Color.white.opacity(0.03), lineWidth: 0.5))
    }
}

// Carte liquide avec image (AsyncImage), overlay dégradé en bas et coins arrondis
struct LiquidFeatureCard: View {
    let title: String
    let subtitle: String
    let imageURL: URL?
    let gradient: [Color]
    var height: CGFloat = 150

    @State private var isPressed = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Couche de fond dégradée colorée
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        colors: gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Image distante (si dispo) avec overlay
            if let url = imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                            .overlay(
                                LinearGradient(
                                    colors: [Color.black.opacity(0.0), Color.black.opacity(0.35)],
                                    startPoint: .center,
                                    endPoint: .bottom
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                            )
                    case .empty:
                        Color.white.opacity(0.04)
                    case .failure:
                        Color.white.opacity(0.06)
                    @unknown default:
                        Color.white.opacity(0.06)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 18))
            }

            // Contenu texte
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.25), radius: 1, x: 0, y: 1)
            }
            .padding(14)
        }
        .frame(height: height)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
        )
        .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 6)
        .scaleEffect(isPressed ? 0.98 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isPressed)
        .onTapGesture {
            isPressed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                isPressed = false
            }
        }
    }
}

// Carte compacte basée sur SF Symbols (sans images)
struct IconFeatureCard: View {
    let systemIcon: String
    let title: String
    let subtitle: String
    let gradient: [Color]
    var height: CGFloat = 130

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Fond dégradé
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        colors: gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    // Overlay subtil en bas pour lisibilité du texte
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.22)],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                )

            // Symbole SF en arrière-plan (watermark)
            GeometryReader { geo in
                Image(systemName: systemIcon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width * 0.7, height: geo.size.width * 0.7)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.white.opacity(0.9), Color.white.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(0.18)
                    .offset(x: geo.size.width * 0.22, y: geo.size.height * 0.1)
            }
            .allowsHitTesting(false)
            .padding(0)

            // Textes en bas
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
            }
            .padding(12)
        }
        .frame(height: height)
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
        )
        .shadow(color: Color.black.opacity(0.18), radius: 8, x: 0, y: 5)
    }
}

// Vue pour les effets de flou
struct VisualEffectView: UIViewRepresentable {
    var effect: UIVisualEffect?
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        return UIVisualEffectView()
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = effect
    }
}

// Style de bouton personnalisé pour l'effet de pression
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
