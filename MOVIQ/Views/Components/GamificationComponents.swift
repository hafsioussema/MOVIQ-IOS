import SwiftUI

// MARK: - Simple XP Display
struct SimpleXpDisplay: View {
    let xp: Int
    @State private var animate = false
    
    var body: some View {
        HStack(spacing: 4) {
            Text("+\(xp) XP")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.yellow)
            
            Image(systemName: "star.fill")
                .foregroundColor(.yellow)
                .font(.system(size: 16))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.yellow.opacity(0.2))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.yellow.opacity(0.5), lineWidth: 1)
        )
        .scaleEffect(animate ? 1.0 : 0.8)
        .opacity(animate ? 1.0 : 0.0)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0)) {
                animate = true
            }
        }
    }
}

// MARK: - Reward Dialog
struct GamificationRewardDialog: View {
    let result: GamificationGameResult
    let onDismiss: () -> Void
    
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }
            
            ZStack(alignment: .top) {
                // Card Background & Content
                VStack(spacing: 24) {
                    Spacer().frame(height: 30) // Space for the icon
                    
                    // Title
                    Text(result.levelUp ? "Level Up!" : "Rewards Unlocked!")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    
                    // Content Stack
                    if hasContent {
                        VStack(spacing: 16) {
                            // Level Up Info
                            if result.levelUp {
                                HStack {
                                    Image(systemName: "chart.bar.fill")
                                        .foregroundColor(.green)
                                        .font(.title3)
                                    Text("New Level: \(result.currentLevel)")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Spacer()
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                            }
                            
                            // Unlocked Badges
                            if !result.achievementsUnlocked.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Achievements Unlocked:")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    
                                    ForEach(result.achievementsUnlocked) { achievement in
                                        HStack {
                                            AsyncImage(url: URL(string: achievement.iconUrl)) { image in
                                                image.resizable().scaledToFit()
                                            } placeholder: {
                                                Circle().fill(Color.gray)
                                            }
                                            .frame(width: 30, height: 30)
                                            .clipShape(Circle())
                                            
                                            VStack(alignment: .leading) {
                                                Text(achievement.title)
                                                    .font(.subheadline.bold())
                                                    .foregroundColor(.white)
                                                Text(achievement.description)
                                                    .font(.caption)
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                        .padding(8)
                                        .background(Color.white.opacity(0.05))
                                        .cornerRadius(8)
                                    }
                                }
                            }
                            
                            // Card Drop
                            if let card = result.droppedCard {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("New Card Collected:")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    
                                    HStack {
                                        AsyncImage(url: URL(string: card.imageUrl)) { image in
                                            image.resizable().scaledToFill()
                                        } placeholder: {
                                            Rectangle().fill(Color.gray)
                                        }
                                        .frame(width: 40, height: 60)
                                        .cornerRadius(4)
                                        
                                        VStack(alignment: .leading) {
                                            Text(card.title)
                                                .font(.subheadline.bold())
                                                .foregroundColor(rarityColor(card.rarity))
                                            Text(card.rarity)
                                                .font(.caption)
                                                .foregroundColor(rarityColor(card.rarity).opacity(0.8))
                                        }
                                    }
                                    .padding(8)
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(8)
                                }
                            }
                        }
                        .padding(.horizontal)
                    } else {
                         Text("No new rewards this time.")
                            .foregroundColor(.gray)
                            .padding()
                    }
                    
                    // Button
                    Button(action: onDismiss) {
                        Text("Awesome!")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.purple)
                            .cornerRadius(25)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .background(Color(red: 0.15, green: 0.15, blue: 0.2))
                .cornerRadius(24)
                .shadow(radius: 20)
                
                // Header Icon (Level Up or Trophy) - Now outside the clipped background
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.yellow, Color.orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                        .shadow(color: .orange.opacity(0.5), radius: 10)
                    
                    Image(systemName: result.levelUp ? "arrow.up.circle.fill" : "trophy.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                }
                .offset(y: -40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 40) // Add top padding to accommodate the offset icon
            .scaleEffect(showContent ? 1.0 : 0.8)
            .opacity(showContent ? 1.0 : 0.0)
            .onAppear {
                withAnimation(.spring()) {
                    showContent = true
                }
            }
        }
        .zIndex(200)
    }
    
    var hasContent: Bool {
        result.levelUp || !result.achievementsUnlocked.isEmpty || result.droppedCard != nil
    }
    }
    
    func rarityColor(_ rarity: String) -> Color {
        switch rarity {
        case "COMMON": return Color.gray
        case "RARE": return Color.blue
        case "EPIC": return Color.purple
        case "LEGENDARY": return Color.yellow
        default: return .white
        }
    }

