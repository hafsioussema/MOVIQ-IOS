import SwiftUI

struct MultiplayerSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMode: MultiplayerMode? = nil
    
    enum MultiplayerMode: Hashable {
        case local
        case online
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.23, green: 0.0, blue: 0.27),
                    Color(red: 0.29, green: 0.0, blue: 0.51)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Multiplayer")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Balance for centering
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                Text("Choose your multiplayer mode")
                    .foregroundColor(.white.opacity(0.7))
                    .font(.system(size: 16))
                    .padding(.horizontal, 20)
                
                Spacer()
                
                // Local Multiplayer Card
                Button(action: {
                    selectedMode = .local
                }) {
                    MultiplayerModeCard(
                        icon: "person.2.fill",
                        title: "Local",
                        description: "Play with friends on the same device. Take turns answering questions.",
                        gradientColors: [
                            Color(red: 0.72, green: 0.42, blue: 1.0),
                            Color(red: 0.60, green: 0.25, blue: 1.0)
                        ]
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                // Online Multiplayer Card
                Button(action: {
                    selectedMode = .online
                }) {
                    MultiplayerModeCard(
                        icon: "globe",
                        title: "Online",
                        description: "1v1 realtime match. Challenge players from around the world on their own devices.",
                        gradientColors: [
                            Color(red: 0.25, green: 0.72, blue: 1.0),
                            Color(red: 0.15, green: 0.50, blue: 0.85)
                        ]
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                Spacer()
            }
            
            // Navigation Links
            NavigationLink(
                destination: LocalMultiplayerFlowView(),
                tag: MultiplayerMode.local,
                selection: $selectedMode,
                label: { EmptyView() }
            )
            .hidden()
            
            NavigationLink(
                destination: OnlineMultiplayerView(),
                tag: MultiplayerMode.online,
                selection: $selectedMode,
                label: { EmptyView() }
            )
            .hidden()
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - Multiplayer Mode Card
private struct MultiplayerModeCard: View {
    let icon: String
    let title: String
    let description: String
    let gradientColors: [Color]
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 20) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(3)
            }
            
            Spacer()
            
            // Arrow
            Image(systemName: "chevron.right")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: gradientColors.map { $0.opacity(0.5) },
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
        )
        .padding(.horizontal, 20)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    }
}

