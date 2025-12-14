import SwiftUI

struct AchievementsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = GamificationViewModel()
    @State private var selectedTab = 0 // 0 = Unlocked, 1 = Locked
    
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
                
                VStack(spacing: 0) {
                    // Custom Tabs
                    HStack {
                        AchievementsTabButton(title: "Unlocked", isSelected: selectedTab == 0) { selectedTab = 0 }
                        AchievementsTabButton(title: "Locked", isSelected: selectedTab == 1) { selectedTab = 1 }
                    }
                    .padding()
                    
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .tint(Color(red: 184/255, green: 107/255, blue: 255/255))
                            .scaleEffect(1.5)
                        Spacer()
                    } else {
                        let items = selectedTab == 0 ? viewModel.getUnlockedAchievements() : viewModel.getLockedAchievements()
                        
                        if items.isEmpty {
                            Spacer()
                            Text(selectedTab == 0 ? "No achievements unlocked yet.\nKeep playing!" : "You unlocked everything!")
                                .multilineTextAlignment(.center)
                                .foregroundColor(.gray)
                                .padding()
                            Spacer()
                        } else {
                            List {
                                ForEach(items) { achievement in
                                    AchievementItem(achievement: achievement, isUnlocked: selectedTab == 0)
                                        .listRowBackground(Color.clear)
                                        .listRowSeparator(.hidden)
                                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                }
                            }
                            .listStyle(.plain)
                            .scrollContentBackground(.hidden)
                        }
                    }
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                viewModel.loadData()
            }
        }
    }
}

// MARK: - Tab Button Component
struct AchievementsTabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(isSelected ? .white : .gray)
                
                Rectangle()
                    .fill(isSelected ? Color(red: 184/255, green: 107/255, blue: 255/255) : Color.clear)
                    .frame(height: 2)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Achievement Item Component
struct AchievementItem: View {
    let achievement: Achievement
    let isUnlocked: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color(red: 184/255, green: 107/255, blue: 255/255).opacity(0.2) : Color.white.opacity(0.05))
                    .frame(width: 56, height: 56)
                
                if isUnlocked && achievement.iconUrl.hasPrefix("http") {
                    AsyncImage(url: URL(string: achievement.iconUrl)) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        Color.clear
                    }
                    .frame(width: 32, height: 32)
                } else {
                    Text(achievement.iconUrl.count <= 2 ? achievement.iconUrl : "🏆")
                        .font(.title)
                        .opacity(isUnlocked ? 1 : 0.2)
                }
                
                if !isUnlocked {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.headline)
                    .foregroundColor(isUnlocked ? .white : .gray)
                
                Text(achievement.description)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                // Rewards
                if let reward = achievement.reward {
                    HStack(spacing: 8) {
                        if reward.xp > 0 {
                            Text("+\(reward.xp) XP")
                                .font(.caption).bold()
                                .foregroundColor(Color(red: 76/255, green: 175/255, blue: 80/255)) // #4CAF50
                        }
                        if reward.badgeId != nil {
                            Text("Badge Reward")
                                .font(.caption).bold()
                                .foregroundColor(Color(red: 255/255, green: 193/255, blue: 7/255)) // #FFC107
                        }
                    }
                    .padding(.top, 4)
                }
            }
            Spacer()
        }
        .padding()
        .background(Color(red: 30/255, green: 30/255, blue: 30/255)) // #1E1E1E
        .cornerRadius(16)
    }
}
