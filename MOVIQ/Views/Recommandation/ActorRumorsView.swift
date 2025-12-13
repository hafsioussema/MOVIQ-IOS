import SwiftUI

struct ActorRumorsView: View {
    @State private var rumors: [ActorRumor] = []
    @State private var isLoading = true
    @State private var selectedActor: CastMember?
    @State private var showActorDetail = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [
                        Color(hex: "1a1a2e"),
                        Color(hex: "16213e"),
                        Color(hex: "0f3460")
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
                        Text("Loading rumors...")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                } else if rumors.isEmpty {
                    // Empty state
                    VStack(spacing: 16) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 64))
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("No Rumors Available")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("Follow actors to see their latest news and updates")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                } else {
                    // Rumors list
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(rumors) { rumor in
                                UltraAttractiveRumorCard(
                                    rumor: rumor,
                                    onActorClick: {
                                        selectedActor = CastMember(
                                            id: rumor.actorId,
                                            name: rumor.actorName,
                                            character: "",
                                            profilePath: rumor.actorProfileUrl?.replacingOccurrences(of: "https://image.tmdb.org/t/p/w185", with: "")
                                        )
                                        showActorDetail = true
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Actor Rumors & News")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                    }
                }
            }
            .onAppear {
                loadRumors()
            }
            .navigationDestination(isPresented: $showActorDetail) {
                if let actor = selectedActor {
                    ActorDetailView(actor: actor)
                }
            }
            .navigationBarBackButtonHidden(true)
        }
    }
    
    private func loadRumors() {
        isLoading = true
        
        Task {
            do {
                let followedActors = FollowedActorsManager.shared.getFollowedActors()
                if !followedActors.isEmpty {
                    let actorIds = followedActors.map { $0.id }
                    let fetchedRumors = try await RecommendationService.shared.getActorRumors(actorIds: actorIds)
                    await MainActor.run {
                        rumors = fetchedRumors
                        isLoading = false
                    }
                } else {
                    await MainActor.run {
                        isLoading = false
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    print("Error loading rumors: \(error)")
                }
            }
        }
    }
}

struct UltraAttractiveRumorCard: View {
    let rumor: ActorRumor
    let onActorClick: () -> Void
    @State private var isExpanded = false
    @State private var isPressed = false
    
    private var typeColor: Color {
        switch rumor.type {
        case "upcoming_project":
            return Color(hex: "4DABF7")
        case "trending":
            return Color(hex: "FF6B6B")
        case "recent_release":
            return Color(hex: "51CF66")
        default:
            return Color(hex: "845EF7")
        }
    }
    
    private var typeEmoji: String {
        switch rumor.type {
        case "upcoming_project":
            return "🎬"
        case "trending":
            return "🔥"
        case "recent_release":
            return "✨"
        default:
            return "📰"
        }
    }
    
    private var typeLabel: String {
        switch rumor.type {
        case "upcoming_project":
            return "Upcoming"
        case "trending":
            return "Trending"
        case "recent_release":
            return "New Release"
        default:
            return "News"
        }
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isExpanded.toggle()
            }
        }) {
            VStack(alignment: .leading, spacing: 12) {
                // Header with actor info
                HStack(spacing: 12) {
                    // Actor profile image
                    if let profileUrl = rumor.actorProfileUrl, let url = URL(string: profileUrl) {
                        AsyncImage(url: url) { phase in
                            if case .success(let image) = phase {
                                image
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Circle()
                                    .fill(Color.gray.opacity(0.3))
                                    .overlay(
                                        Text(rumor.actorName.prefix(2).uppercased())
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                            }
                        }
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Text(rumor.actorName.prefix(2).uppercased())
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(rumor.actorName)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 8) {
                            // Type badge
                            HStack(spacing: 4) {
                                Text(typeEmoji)
                                    .font(.system(size: 12))
                                Text(typeLabel)
                                    .font(.system(size: 11, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(typeColor.opacity(0.3))
                            )
                            
                            if rumor.verified {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "4DABF7"))
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Date
                    Text(formatRumorDate(rumor.date))
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                // Title
                Text(rumor.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                
                // Content
                Text(rumor.content)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(isExpanded ? nil : 3)
                
                // Expand indicator
                if rumor.content.count > 100 {
                    Text(isExpanded ? "Show less" : "Show more")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(typeColor)
                        .padding(.top, 4)
                }
                
                // Image if available
                if let imageUrl = rumor.imageUrl, let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { phase in
                        if case .success(let image) = phase {
                            image
                                .resizable()
                                .scaledToFill()
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.3))
                        }
                    }
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                // Action button
                Button(action: onActorClick) {
                    HStack {
                        Image(systemName: "person.fill")
                            .font(.system(size: 14))
                        Text("View \(rumor.actorName)'s Profile")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(typeColor.opacity(0.3))
                    )
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [typeColor.opacity(0.3), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .shadow(color: typeColor.opacity(0.3), radius: 10, x: 0, y: 5)
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
    
    private func formatRumorDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateStyle = .medium
            outputFormatter.timeStyle = .none
            return outputFormatter.string(from: date)
        }
        
        // Fallback for simple date format
        let simpleFormatter = DateFormatter()
        simpleFormatter.dateFormat = "yyyy-MM-dd"
        if let date = simpleFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateStyle = .medium
            return outputFormatter.string(from: date)
        }
        
        return dateString
    }
}

#Preview {
    ActorRumorsView()
}

