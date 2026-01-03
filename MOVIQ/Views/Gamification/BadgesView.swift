import SwiftUI

struct BadgesView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = GamificationViewModel()
    
    // Grid layout
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [
                        Color.black,
                        Color(red: 59/255, green: 10/255, blue: 69/255), // #3B0A45
                        Color(red: 75/255, green: 0, blue: 130/255)   // #4B0082
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack {
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .tint(Color(red: 184/255, green: 107/255, blue: 255/255)) // #B86BFF
                            .scaleEffect(1.5)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(viewModel.allBadges) { badge in
                                    BadgeItem(
                                        badge: badge,
                                        isOwned: isOwned(badge),
                                        isEquipped: isEquipped(badge)
                                    ) {
                                        if isOwned(badge) && !isEquipped(badge) {
                                            if let _ = AuthService.shared.getToken() {
                                                // Try to get userId from AuthService or UserDefaults
                                                let userId = AuthService.shared.getUserId() ?? UserDefaults.standard.string(forKey: "userId") ?? "me"
                                                viewModel.equipBadge(userId: userId, badgeId: badge.id) 
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(16)
                        }
                    }
                }
            }
            .navigationTitle("Select Badge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                viewModel.loadData()
            }
            .alert(item: Binding<AlertItem?>(
                get: { viewModel.errorMessage.map { AlertItem(message: $0) } },
                set: { viewModel.errorMessage = $0?.message }
            )) { item in
                Alert(title: Text("Error"), message: Text(item.message), dismissButton: .default(Text("OK")))
            }
        }
    }
    
    private func isOwned(_ badge: Badge) -> Bool {
        guard let profile = viewModel.profile else { return false }
        return profile.badges.contains { $0.id == badge.id }
    }
    
    private func isEquipped(_ badge: Badge) -> Bool {
        return viewModel.profile?.equippedBadge?.id == badge.id
    }
}

struct BadgeItem: View {
    let badge: Badge
    let isOwned: Bool
    let isEquipped: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                ZStack {
                    // Badge Icon / Image
                    if badge.iconUrl.count <= 2 {
                        // Emoji case
                        Text(badge.iconUrl)
                            .font(.system(size: 40))
                            .opacity(isOwned ? 1 : 0.2)
                    } else {
                        // Image URL case
                        AsyncImage(url: URL(string: badge.iconUrl)) { image in
                            image.resizable().scaledToFit()
                        } placeholder: {
                            Color.clear
                        }
                        .frame(width: 50, height: 50)
                        .opacity(isOwned ? 1 : 0.2)
                    }
                    
                    // Lock Overlay
                    if !isOwned {
                        Image(systemName: "lock.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.5))
                    }
                    
                    // Equipped Checkmark
                    if isEquipped {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .background(Circle().fill(Color.white))
                                    .font(.system(size: 20))
                            }
                        }
                    }
                }
                .frame(width: 64, height: 64)
                
                Text(badge.name)
                    .font(.caption)
                    .fontWeight(isEquipped ? .bold : .regular)
                    .foregroundColor(isOwned ? .white : .gray)
                    .lineLimit(1)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(Color(red: 30/255, green: 30/255, blue: 30/255))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isEquipped ? Color.green : (isOwned ? Color.gray.opacity(0.3) : Color.clear), lineWidth: isEquipped ? 2 : 1)
            )
        }
        .disabled(!isOwned)
    }
}

struct AlertItem: Identifiable {
    var id = UUID()
    var message: String
}
