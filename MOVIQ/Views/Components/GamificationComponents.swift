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
        Group {
            if !hasContent {
                Color.clear.onAppear {
                    onDismiss()
                }
            } else {
                ZStack {
                    // Confetti Layer (between background and card)
                    if result.levelUp {
                        ConfettiOverlay()
                            .zIndex(195) 
                    }
                    
                    // Dimmed background
                    Color.black.opacity(0.8)
                        .ignoresSafeArea()
                        .onTapGesture {
                            onDismiss()
                        }
                        .zIndex(190)
                    
                    ZStack(alignment: .top) {
                        // Card Background & Content
                        VStack(spacing: 24) {
                            Spacer().frame(height: 30) // Space for the icon
                            
                            // Title
                            Text(result.levelUp ? "Level Up!" : "Rewards Unlocked!")
                                .font(.title.bold()) // Larger title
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
                                            
                                            HStack(spacing: 16) {
                                                AsyncImage(url: URL(string: card.imageUrl)) { image in
                                                    image.resizable().scaledToFill()
                                                } placeholder: {
                                                    Rectangle().fill(Color.gray)
                                                }
                                                .frame(width: 50, height: 75) // Larger Thumbnail
                                                .cornerRadius(6)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 6)
                                                        .stroke(rarityColor(card.rarity), lineWidth: 1.5) // Rarity Stroke
                                                )
                                                .shadow(color: rarityColor(card.rarity).opacity(0.5), radius: 8) // Rarity Glow
                                                
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(card.title)
                                                        .font(.headline.bold()) // Stronger title
                                                        .foregroundColor(rarityColor(card.rarity))
                                                        .lineLimit(2)
                                                        .minimumScaleFactor(0.9)
                                                    Text(card.rarity.uppercased())
                                                        .font(.caption.bold())
                                                        .foregroundColor(rarityColor(card.rarity).opacity(0.8))
                                                }
                                            }
                                            .padding(12) // More padding
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color.black.opacity(0.3)) // Darker contrast
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                            )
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
                                    .font(.headline.bold())
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color(red: 184/255, green: 107/255, blue: 255/255)) // Match app purple
                                    .cornerRadius(25)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                        }
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 46/255, green: 0, blue: 79/255), // Deep purple
                                    Color(red: 26/255, green: 0, blue: 51/255)  // Darker base
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(24)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color.white.opacity(0.15), lineWidth: 1.2)
                        )
                        .shadow(color: Color(red: 184/255, green: 107/255, blue: 255/255).opacity(0.35), radius: 30, x: 0, y: 0) // Purple Glow behind popup
                        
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
                                .frame(width: 100, height: 100) // Larger circle
                                .shadow(color: .orange.opacity(0.6), radius: 20) // Stronger, larger glow
                            
                            Image(systemName: result.levelUp ? "arrow.up.circle.fill" : "trophy.fill")
                                .font(.system(size: 50)) // Larger icon
                                .foregroundColor(.white)
                        }
                        .offset(y: -50) // Adjusted offset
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
                    .zIndex(200)
                }
            }
        }
        .zIndex(200)
    }
    
    var hasContent: Bool {
        result.levelUp || !result.achievementsUnlocked.isEmpty || result.droppedCard != nil
    }
}

// MARK: - Confetti Overlay
struct ConfettiOverlay: View {
    var body: some View {
        LottieView(filename: "Confetti", loopMode: .playOnce)
            .ignoresSafeArea()
            .allowsHitTesting(false)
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

