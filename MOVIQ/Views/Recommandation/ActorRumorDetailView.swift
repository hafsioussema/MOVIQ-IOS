import SwiftUI
import LinkPresentation

struct ActorRumorDetailView: View {
    let rumor: ActorRumor
    @Environment(\.dismiss) private var dismiss
    @State private var shimmerOffset: CGFloat = 0
    @State private var animated = false
    @State private var isBookmarked = false
    @State private var isLoadingBookmark = false
    @State private var showBookmarkSuccess = false
    @State private var showShareSuccess = false
    @State private var showShareSheet = false
    @State private var showActorDetail = false
    @State private var bookmarkScale: CGFloat = 1.0
    @State private var shareRotation: Double = 0
    
    private var typeColors: [Color] {
        switch rumor.type {
        case "upcoming_project":
            return [Color(hex: "4DABF7"), Color(hex: "3B82F6"), Color(hex: "2563EB")]
        case "trending":
            return [Color(hex: "FF6B6B"), Color(hex: "EF4444"), Color(hex: "DC2626")]
        case "recent_release":
            return [Color(hex: "51CF66"), Color(hex: "22C55E"), Color(hex: "16A34A")]
        default:
            return [Color(hex: "845EF7"), Color(hex: "6366F1"), Color(hex: "4F46E5")]
        }
    }
    
    private var typeLabel: String {
        switch rumor.type {
        case "upcoming_project":
            return "🎬 Upcoming Project"
        case "trending":
            return "🔥 Trending Now"
        case "recent_release":
            return "✨ New Release"
        default:
            return "📰 Latest News"
        }
    }
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(hex: "0F0C29"),
                    Color(hex: "302B63"),
                    Color(hex: "24243e"),
                    Color(hex: "1a1a2e")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Hero Image Section
                    ZStack(alignment: .topLeading) {
                        // Background Image
                        if let imageUrl = rumor.imageUrl, let url = URL(string: imageUrl) {
                            AsyncImage(url: url) { phase in
                                if case .success(let image) = phase {
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 400)
                                        .clipped()
                                } else {
                                    LinearGradient(
                                        colors: typeColors,
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    .frame(height: 400)
                                }
                            }
                        } else {
                            LinearGradient(
                                colors: typeColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .frame(height: 400)
                        }
                        
                        // Gradient Overlay
                        LinearGradient(
                            colors: [
                                Color.clear,
                                Color.black.opacity(0.7),
                                Color.black
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 400)
                        
                        // Shimmer Effect
                        LinearGradient(
                            colors: [
                                Color.clear,
                                Color.white.opacity(0.1),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(height: 400)
                        .offset(x: shimmerOffset - 400)
                        
                        // Back Button
                        Button(action: { dismiss() }) {
                            ZStack {
                                Circle()
                                    .fill(Color.black.opacity(0.5))
                                    .frame(width: 44, height: 44)
                                
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(16)
                        
                        // Type Badge
                        VStack {
                            HStack {
                                Spacer()
                                
                                HStack(spacing: 8) {
                                    Text(typeLabel)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    if rumor.verified {
                                        Image(systemName: "checkmark.seal.fill")
                                            .font(.system(size: 16))
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    LinearGradient(
                                        colors: typeColors,
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .scaleEffect(animated ? 1.0 : 0.8)
                                .opacity(animated ? 1.0 : 0.0)
                            }
                            
                            Spacer()
                        }
                        .padding(16)
                    }
                    .frame(height: 400)
                    
                    // Content Section
                    VStack(alignment: .leading, spacing: 24) {
                        // Actor Profile Section
                        HStack(spacing: 16) {
                            // Actor Avatar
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
                                                    .font(.system(size: 24, weight: .bold))
                                                    .foregroundColor(.white)
                                            )
                                    }
                                }
                                .frame(width: 64, height: 64)
                                .clipShape(Circle())
                                .shadow(color: Color.black.opacity(0.3), radius: 12, x: 0, y: 6)
                            } else {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: typeColors,
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 64, height: 64)
                                    .overlay(
                                        Text(rumor.actorName.prefix(2).uppercased())
                                            .font(.system(size: 24, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                                    .shadow(color: Color.black.opacity(0.3), radius: 12, x: 0, y: 6)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(rumor.actorName)
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text(formatRumorDate(rumor.date))
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            Spacer()
                            
                            // Actor Detail Button
                            Button(action: { showActorDetail = true }) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.1))
                                        .frame(width: 44, height: 44)
                                    
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        
                        // Title
                        Text(rumor.title)
                            .font(.system(size: 28, weight: .heavy))
                            .foregroundColor(.white)
                            .lineSpacing(8)
                        
                        // Source and Date
                        HStack(spacing: 12) {
                            // Source Badge
                            HStack(spacing: 8) {
                                Image(systemName: "newspaper.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(typeColors[0])
                                
                                Text(rumor.source)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            // Date Badge
                            HStack(spacing: 8) {
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(typeColors[1])
                                
                                Text(formatRumorDateFull(rumor.date))
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        
                        // Content
                        Text(rumor.content)
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.9))
                            .lineSpacing(8)
                        
                        // Action Buttons with animations
                        HStack(spacing: 12) {
                            // Share Button with animation
                            Button(action: {
                                showShareSheet = true
                                showShareSuccess = true
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                                    shareRotation = 360
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                    showShareSuccess = false
                                    shareRotation = 0
                                }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 18))
                                        .rotationEffect(.degrees(shareRotation))
                                    Text(showShareSuccess ? "Shared!" : "Share")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(showShareSuccess ? typeColors[1] : Color.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .scaleEffect(showShareSuccess ? 0.95 : 1.0)
                            }
                            
                            // Bookmark Button with animation
                            Button(action: {
                                Task {
                                    isLoadingBookmark = true
                                    let wasBookmarked = isBookmarked
                                    isBookmarked.toggle()
                                    
                                    do {
                                        if isBookmarked {
                                            let success = try await RecommendationService.shared.saveRumor(rumor)
                                            if success {
                                                showBookmarkSuccess = true
                                                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                                                    bookmarkScale = 1.3
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                                    showBookmarkSuccess = false
                                                    withAnimation {
                                                        bookmarkScale = 1.0
                                                    }
                                                }
                                            } else {
                                                isBookmarked = wasBookmarked
                                            }
                                        } else {
                                            let success = try await RecommendationService.shared.removeSavedRumor(rumorId: rumor.id)
                                            if !success {
                                                isBookmarked = wasBookmarked
                                            }
                                        }
                                    } catch {
                                        print("❌ Error saving/removing rumor: \(error)")
                                        isBookmarked = wasBookmarked
                                    }
                                    isLoadingBookmark = false
                                }
                            }) {
                                HStack(spacing: 8) {
                                    if isLoadingBookmark {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            .scaleEffect(0.8)
                                    } else {
                                        Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                                            .font(.system(size: 18))
                                    }
                                    Text(isLoadingBookmark ? "Saving..." : (isBookmarked ? "Saved" : "Save"))
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(isBookmarked ? typeColors[0] : Color.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .scaleEffect(bookmarkScale)
                            }
                            .disabled(isLoadingBookmark)
                        }
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 40, style: .continuous)
                            .fill(Color(hex: "1a1a2e"))
                    )
                    .offset(y: -40)
                    .scaleEffect(animated ? 1.0 : 0.9)
                    .opacity(animated ? 1.0 : 0.0)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showActorDetail) {
                ActorDetailView(
                    actor: CastMember(
                        id: rumor.actorId,
                        name: rumor.actorName,
                        character: "",
                        profilePath: rumor.actorProfileUrl?.replacingOccurrences(of: "https://image.tmdb.org/t/p/w185", with: "")
                    )
                )
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(activityItems: createShareItems(for: rumor))
            }
        }
        .task {
            // Check if rumor is saved on load
            do {
                isBookmarked = try await RecommendationService.shared.isRumorSaved(rumorId: rumor.id)
            } catch {
                print("❌ Error checking if rumor is saved: \(error)")
            }
        }
        .onAppear {
            // Entry animation
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                animated = true
            }
            
            // Shimmer animation
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                shimmerOffset = 1000
            }
        }
    }
    
    private func formatRumorDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d"
            return outputFormatter.string(from: date)
        }
        
        return dateString
    }
    
    private func formatRumorDateFull(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
            return outputFormatter.string(from: date)
        }
        
        return dateString
    }
    
    private func createShareItems(for rumor: ActorRumor) -> [Any] {
        let typeEmoji: String
        switch rumor.type {
        case "upcoming_project":
            typeEmoji = "🎬"
        case "trending":
            typeEmoji = "🔥"
        case "recent_release":
            typeEmoji = "✨"
        default:
            typeEmoji = "📰"
        }
        
        var shareText = "\(typeEmoji) \(rumor.title)\n\n"
        shareText += "\(rumor.content)\n\n"
        shareText += "👤 \(rumor.actorName)\n"
        
        if let imageUrl = rumor.imageUrl {
            shareText += "\n📷 \(imageUrl)\n"
        }
        
        shareText += "\nShared from MOVIQ 🎬"
        
        return [shareText]
    }
}

