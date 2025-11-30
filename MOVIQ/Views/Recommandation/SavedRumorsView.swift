import SwiftUI

struct SavedRumorsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var savedRumors: [ActorRumor] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var selectedRumor: ActorRumor?
    @State private var showRumorDetail = false
    @State private var shimmerOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(hex: "0F0C29"),
                    Color(hex: "302B63"),
                    Color(hex: "24243e"),
                    Color(hex: "1a1a2e")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            if isLoading {
                // Loading state
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                        .scaleEffect(1.2)
                    Text("Loading saved rumors...")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
            } else if let error = errorMessage {
                // Error state
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.red.opacity(0.7))
                    
                    Text(error)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    
                    Button(action: loadSavedRumors) {
                        Text("Retry")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 12)
                            .background(Color.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            } else if savedRumors.isEmpty {
                // Empty state
                VStack(spacing: 20) {
                    Image(systemName: "bookmark")
                        .font(.system(size: 80))
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text("No Saved Rumors")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Save interesting rumors to access them later!")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(Array(savedRumors.enumerated()), id: \.element.id) { index, rumor in
                            SavedRumorCard(
                                rumor: rumor,
                                index: index,
                                onRumorClick: {
                                    selectedRumor = rumor
                                    showRumorDetail = true
                                },
                                onRemove: {
                                    removeRumor(rumor)
                                }
                            )
                            .transition(.asymmetric(
                                insertion: .move(edge: .bottom).combined(with: .opacity),
                                removal: .scale.combined(with: .opacity)
                            ))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack {
                    Text("Saved Rumors")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    if !savedRumors.isEmpty {
                        Text("(\(savedRumors.count))")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
        }
        .task {
            loadSavedRumors()
        }
        .navigationDestination(isPresented: $showRumorDetail) {
            if let rumor = selectedRumor {
                ActorRumorDetailView(rumor: rumor)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private func loadSavedRumors() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let rumors = try await RecommendationService.shared.getSavedRumors()
                await MainActor.run {
                    savedRumors = rumors
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to load saved rumors: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    private func removeRumor(_ rumor: ActorRumor) {
        Task {
            do {
                _ = try await RecommendationService.shared.removeSavedRumor(rumorId: rumor.id)
                await MainActor.run {
                    savedRumors.removeAll { $0.id == rumor.id }
                }
            } catch {
                print("❌ Error removing saved rumor: \(error)")
            }
        }
    }
}

struct SavedRumorCard: View {
    let rumor: ActorRumor
    let index: Int
    let onRumorClick: () -> Void
    let onRemove: () -> Void
    
    @State private var animated = false
    @State private var scale: CGFloat = 0.9
    
    var typeColors: [Color] {
        switch rumor.type {
        case "upcoming_project":
            return [Color(hex: "4DABF7"), Color(hex: "3B82F6")]
        case "trending":
            return [Color(hex: "FF6B6B"), Color(hex: "EF4444")]
        case "recent_release":
            return [Color(hex: "51CF66"), Color(hex: "22C55E")]
        default:
            return [Color(hex: "845EF7"), Color(hex: "6366F1")]
        }
    }
    
    var typeLabel: String {
        switch rumor.type {
        case "upcoming_project": return "🎬 Upcoming Project"
        case "trending": return "🔥 Trending Now"
        case "recent_release": return "✨ New Release"
        default: return "📰 Latest News"
        }
    }
    
    var body: some View {
        Button(action: onRumorClick) {
            ZStack {
                // Glassmorphism background
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        LinearGradient(
                            colors: [
                                typeColors[0].opacity(0.2),
                                typeColors[1].opacity(0.1),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 28)
                            .fill(Color.white.opacity(0.1))
                            .blur(radius: 10)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        typeColors[0].opacity(0.5),
                                        typeColors[1].opacity(0.3)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: typeColors[0].opacity(0.5), radius: 24, x: 0, y: 8)
                
                VStack(alignment: .leading, spacing: 16) {
                    // Header with actor and type
                    HStack(spacing: 12) {
                        // Actor profile
                        if let profileUrl = rumor.actorProfileUrl, let url = URL(string: profileUrl) {
                            AsyncImage(url: url) { phase in
                                if case .success(let image) = phase {
                                    image
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: typeColors,
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay(
                                            Text(rumor.actorName.prefix(2).uppercased())
                                                .font(.system(size: 20, weight: .bold))
                                                .foregroundColor(.white)
                                        )
                                }
                            }
                            .frame(width: 56, height: 56)
                            .clipShape(Circle())
                            .shadow(color: typeColors[0].opacity(0.5), radius: 8)
                        } else {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: typeColors,
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 56, height: 56)
                                .overlay(
                                    Text(rumor.actorName.prefix(2).uppercased())
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text(rumor.actorName)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                            
                            HStack(spacing: 8) {
                                Text(typeLabel)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        LinearGradient(
                                            colors: typeColors,
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                
                                if rumor.verified {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(Color(hex: "4DABF7"))
                                }
                            }
                        }
                        
                        Spacer()
                        
                        // Remove button
                        Button(action: onRemove) {
                            Image(systemName: "trash.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.red)
                                .padding(8)
                                .background(Color.red.opacity(0.2))
                                .clipShape(Circle())
                        }
                    }
                    
                    // Title
                    Text(rumor.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    // Content preview
                    Text(rumor.content)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(4)
                        .lineSpacing(4)
                    
                    // Date and tap indicator
                    HStack {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                            Text(formatRumorDate(rumor.date))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        
                        Spacer()
                        
                        Text("Tap to view →")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(typeColors[0])
                    }
                }
                .padding(24)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(scale)
        .opacity(animated ? 1.0 : 0.0)
        .offset(y: animated ? 0 : 50)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(Double(index) * 0.1)) {
                animated = true
                scale = 1.0
            }
        }
    }
    
    private func formatRumorDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d, yyyy"
            return outputFormatter.string(from: date)
        }
        
        return dateString
    }
}

