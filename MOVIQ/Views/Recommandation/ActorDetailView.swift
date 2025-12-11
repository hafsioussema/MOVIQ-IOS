import SwiftUI

struct ActorDetailView: View {
    let actor: CastMember
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = true
    @State private var actorDetails: ActorDetails?
    @State private var errorMessage: String?
    @State private var shimmerOffset: CGFloat = 0
    @State private var scale: CGFloat = 0.95
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Background
            Color.black
                .ignoresSafeArea()
            
            if isLoading {
                LoadingView()
            } else if errorMessage != nil || actorDetails == nil {
                ErrorView(
                    errorMessage: errorMessage ?? "Actor details not available",
                    actor: actor,
                    onRetry: loadActorDetails
                )
            } else if let details = actorDetails {
                UltraAttractiveActorProfile(
                    actor: actor,
                    details: details,
                    shimmerOffset: shimmerOffset,
                    scale: scale,
                    dismiss: dismiss
                )
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            loadActorDetails()
            startAnimations()
        }
    }
    
    private func loadActorDetails() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let details = try await RecommendationService.shared.getActorDetails(actorId: actor.id)
                await MainActor.run {
                    actorDetails = details
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to load actor details: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    private func startAnimations() {
        // Shimmer animation
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            shimmerOffset = 1000
        }
        
        // Scale animation
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            scale = 1.0
        }
    }
}

// MARK: - Ultra Attractive Actor Profile

struct UltraAttractiveActorProfile: View {
    let actor: CastMember
    let details: ActorDetails
    let shimmerOffset: CGFloat
    let scale: CGFloat
    let dismiss: DismissAction
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Hero Header Section
                HeroHeaderSection(
                    actor: actor,
                    details: details,
                    shimmerOffset: shimmerOffset,
                    scale: scale
                )
                
                // Action Buttons (Share, Favorite, Follow)
                ActionButtonsSection(actor: actor, details: details)
                
                // Statistics Section with Interactive Cards
                StatisticsSection(details: details)
                
                // Career Timeline
                if !details.recentMovies.isEmpty {
                    CareerTimelineSection(movies: details.recentMovies)
                }
                
                // Biography Section
                if let biography = details.biography, !biography.isEmpty {
                    BiographySection(biography: biography)
                }
                
                // Personal Information
                PersonalInfoSection(details: details)
                
                // Top Genres
                if !details.topGenres.isEmpty {
                    TopGenresSection(genres: details.topGenres)
                }
                
                // Genre Distribution Chart - only show if we have real data
                if !details.genreDistribution.isEmpty || !details.topGenres.isEmpty {
                    GenreDistributionChart(details: details)
                }
                
                // Profile Images Gallery with TabView
                if !details.profileImages.isEmpty {
                    ProfileImagesGallery(images: details.profileImages)
                }
                
                // Recent Movies
                if !details.recentMovies.isEmpty {
                    RecentMoviesSection(movies: details.recentMovies)
                }
                
                // Career Rating Chart
                if !details.recentMovies.isEmpty {
                    CareerRatingChart(movies: details.recentMovies, details: details)
                }
                
                Spacer(minLength: 100)
            }
        }
        .ignoresSafeArea(.all, edges: .top)
        .overlay(alignment: .top) {
            TopActionBarWithShare(actor: actor, details: details, dismiss: dismiss)
        }
    }
}

// MARK: - Hero Header Section

struct HeroHeaderSection: View {
    let actor: CastMember
    let details: ActorDetails
    let shimmerOffset: CGFloat
    let scale: CGFloat
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Background Image with Blur
            if let profileUrl = details.profileUrl, let url = URL(string: profileUrl) {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 400)
                            .blur(radius: 20)
                    }
                }
            }
            
            // Gradient Overlay
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.clear,
                    Color.black.opacity(0.7),
                    Color.black
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Content
            VStack(spacing: 20) {
                Spacer(minLength: 60)
                
                // Profile Image with Animation
                ZStack {
                    if let profileUrl = details.profileUrl, let url = URL(string: profileUrl) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 180, height: 180)
                            .clipShape(Circle())
                    case .empty:
                                ProgressView()
                                    .tint(.white)
                            default:
                        Circle()
                            .fill(Color(hex: actor.backgroundColor))
                                    .frame(width: 180, height: 180)
                            .overlay(
                                Text(actor.initials)
                                            .font(.system(size: 64, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            }
                        }
                    } else if let profileUrl = actor.profileUrl, let url = URL(string: profileUrl) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 180, height: 180)
                                    .clipShape(Circle())
                            default:
                                Circle()
                                    .fill(Color(hex: actor.backgroundColor))
                                    .frame(width: 180, height: 180)
                            .overlay(
                                        Text(actor.initials)
                                            .font(.system(size: 64, weight: .bold))
                                            .foregroundColor(.white)
                            )
                            }
                        }
                    } else {
                        Circle()
                            .fill(Color(hex: actor.backgroundColor))
                            .frame(width: 180, height: 180)
                            .overlay(
                                Text(actor.initials)
                                    .font(.system(size: 64, weight: .bold))
                                    .foregroundColor(.white)
                            )
                    }
                    
                    // Shimmer Effect
                                Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.clear,
                                    Color.white.opacity(0.3),
                                    Color.clear
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: 180, height: 180)
                        .offset(x: shimmerOffset - 200)
                }
                .scaleEffect(scale)
                .shadow(color: .black.opacity(0.5), radius: 30, x: 0, y: 15)
                
                // Name
                Text(details.name)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                // Known For
                if let knownFor = details.knownForDepartment, !knownFor.isEmpty {
                    Text(knownFor)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                // Character
                if !actor.character.isEmpty {
                    Text("as \(actor.character)")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer(minLength: 20)
            }
            .padding(.horizontal, 24)
        }
        .frame(height: 400)
    }
}

// MARK: - Statistics Section

struct StatisticsSection: View {
    let details: ActorDetails
    @State private var selectedStat: Int? = nil
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Statistics")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
            
            HStack(spacing: 12) {
                ActorStatCard(
                    icon: "film",
                    value: "\(details.totalMovies)",
                    label: "Movies",
                    isSelected: selectedStat == 0,
                    onTap: { selectedStat = selectedStat == 0 ? nil : 0 }
                )
                
                ActorStatCard(
                    icon: "star.fill",
                    value: details.averageRating,
                    label: "Avg Rating",
                    isSelected: selectedStat == 1,
                    onTap: { selectedStat = selectedStat == 1 ? nil : 1 }
                )
                
                ActorStatCard(
                    icon: "chart.line.uptrend.xyaxis",
                    value: String(format: "%.1f", details.popularity),
                    label: "Popularity",
                    isSelected: selectedStat == 2,
                    onTap: { selectedStat = selectedStat == 2 ? nil : 2 }
                )
            }
            .padding(.horizontal, 16)
            
            // Expanded Stat Details
            if let stat = selectedStat {
                StatDetailView(stat: stat, details: details)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.vertical, 16)
    }
}

struct ActorStatCard: View {
    let icon: String
    let value: String
    let label: String
    var isSelected: Bool = false
    var onTap: (() -> Void)? = nil
    
    var body: some View {
        Button(action: { onTap?() }) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                .font(.title3)
                    .foregroundColor(isSelected ? .blue : .white)
                
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color.white.opacity(0.2) : Color.white.opacity(0.1))
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Biography Section

struct BiographySection: View {
    let biography: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Biography")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(biography)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(6)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

// MARK: - Personal Info Section

struct PersonalInfoSection: View {
    let details: ActorDetails
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Personal Information")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            if let birthday = details.birthday {
                InfoRow(icon: "calendar", label: "Birthday", value: formatDate(birthday))
            }
            
            if let deathday = details.deathday {
                InfoRow(icon: "heart.fill", label: "Death Date", value: formatDate(deathday))
            }
            
            if let placeOfBirth = details.placeOfBirth, !placeOfBirth.isEmpty {
                InfoRow(icon: "mappin.circle.fill", label: "Place of Birth", value: placeOfBirth)
            }
            
            if !details.alsoKnownAs.isEmpty {
                InfoRow(icon: "info.circle.fill", label: "Also Known As", value: details.alsoKnownAs.joined(separator: ", "))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(.white.opacity(0.7))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                
                Text(value)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Top Genres Section

struct TopGenresSection: View {
    let genres: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Genres")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(genres, id: \.self) { genre in
                        GenreChip(genre: genre)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

struct GenreChip: View {
    let genre: String
    
    var body: some View {
        Text(genre)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.15))
            )
    }
}

// MARK: - Profile Images Gallery

struct ProfileImagesGallery: View {
    let images: [ProfileImage]
    @State private var selectedIndex = 0
    @State private var showFullScreen = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Gallery")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                if images.count > 5 {
                    Button(action: { showFullScreen = true }) {
                        Text("View All (\(images.count))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
            
            // Main Image Pager
            if !images.isEmpty {
                TabView(selection: $selectedIndex) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        if let urlString = image.url, let url = URL(string: urlString) {
                            AsyncImage(url: url) { phase in
                                if case .success(let img) = phase {
                                    img
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 300)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                        .onTapGesture {
                                            showFullScreen = true
                                        }
                                } else {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(height: 300)
                                }
                            }
                            .tag(index)
                        }
                    }
                }
                .tabViewStyle(.page)
                .frame(height: 300)
                
                // Thumbnail Strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(images.prefix(10).enumerated()), id: \.offset) { index, image in
                            if let urlString = image.url, let url = URL(string: urlString) {
                                AsyncImage(url: url) { phase in
                                    if case .success(let img) = phase {
                                        img
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 60, height: 90)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(selectedIndex == index ? Color.blue : Color.clear, lineWidth: 2)
                                            )
                                            .onTapGesture {
                                                selectedIndex = index
                                            }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.top, 12)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

// MARK: - Recent Movies Section

struct RecentMoviesSection: View {
    let movies: [ActorMovie]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Movies")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(movies) { movie in
                        NavigationLink(destination: MovieDetailView(movie: movie.toMovie())) {
                            ActorMovieCard(movie: movie)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

struct ActorMovieCard: View {
    let movie: ActorMovie
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 140, height: 200)
                            .clipped()
                    } else {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 140, height: 200)
                    }
                }
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 140, height: 200)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                if !movie.character.isEmpty {
                    Text(movie.character)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }
                
                if movie.rating > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", movie.rating))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(12)
            .frame(width: 140, alignment: .leading)
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Loading & Error Views

struct LoadingView: View {
    var body: some View {
        VStack {
            Spacer()
            ProgressView()
                .tint(.white)
                .scaleEffect(1.5)
            Spacer()
        }
    }
}

struct ErrorView: View {
    let errorMessage: String
    let actor: CastMember
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Text(errorMessage)
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Button(action: onRetry) {
                Text("Retry")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.2))
                    )
            }
            Spacer()
        }
    }
}

// MARK: - Helper Functions

private func formatDate(_ dateString: String) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    
    if let date = formatter.date(from: dateString) {
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: date)
    }
    
    return dateString
}


// MARK: - Top Action Bar

struct TopActionBarWithShare: View {
    let actor: CastMember
    let details: ActorDetails
    let dismiss: DismissAction
    @State private var isFavorite = false
    @State private var showShareSheet = false
    
    var body: some View {
        HStack {
            // Back Button
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Circle().fill(Color.black.opacity(0.6)))
            }
            .padding(.leading, 20)
            
            Spacer()
            
            // Share and Favorite Buttons
            HStack(spacing: 8) {
                Button(action: { showShareSheet = true }) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title3)
                        .foregroundColor(.white)
                        .padding(12)
                        .background(Circle().fill(Color.black.opacity(0.6)))
                }
                
                Button(action: { isFavorite.toggle() }) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.title3)
                        .foregroundColor(isFavorite ? .red : .white)
                        .padding(12)
                        .background(Circle().fill(Color.black.opacity(0.6)))
                }
            }
            .padding(.trailing, 20)
        }
        .padding(.top, 50)
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(activityItems: createShareItems(actor: actor, details: details))
        }
    }
    
    private func createShareItems(actor: CastMember, details: ActorDetails) -> [Any] {
        var shareText = "🎬 \(details.name)\n\n"
        
        if let biography = details.biography, !biography.isEmpty {
            let bioPreview = biography.count > 200 ? String(biography.prefix(200)) + "..." : biography
            shareText += "\(bioPreview)\n\n"
        }
        
        shareText += "📊 Statistics:\n"
        shareText += "• \(details.totalMovies) movies\n"
        shareText += "• Average rating: \(details.averageRating)/10\n"
        shareText += "• Popularity: \(String(format: "%.1f", details.popularity))\n\n"
        
        if !details.topGenres.isEmpty {
            shareText += "🎭 Top Genres: \(details.topGenres.joined(separator: ", "))\n\n"
        }
        
        if !details.recentMovies.isEmpty {
            shareText += "🎥 Recent Movies:\n"
            details.recentMovies.prefix(5).forEach { movie in
                let rating = movie.rating > 0 ? " ⭐ \(String(format: "%.1f", movie.rating))" : ""
                shareText += "• \(movie.title)\(rating)\n"
            }
            shareText += "\n"
        }
        
        if let profileUrl = details.profileUrl {
            shareText += "View profile: \(profileUrl)\n\n"
        }
        
        shareText += "Shared from MOVIQ 🎬"
        
        return [shareText]
    }
}

// MARK: - Action Buttons Section

struct ActionButtonsSection: View {
    let actor: CastMember
    let details: ActorDetails
    @State private var isFollowing = false
    @State private var showShareSheet = false
    
    init(actor: CastMember, details: ActorDetails) {
        self.actor = actor
        self.details = details
        _isFollowing = State(initialValue: FollowedActorsManager.shared.isActorFollowed(actorId: details.id))
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Share Button
            Button(action: { showShareSheet = true }) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .medium))
                    Text("Share")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.15))
                )
            }
            
            // Follow Button
            Button(action: { 
                isFollowing.toggle()
                if isFollowing {
                    FollowedActorsManager.shared.saveFollowedActor(details)
                } else {
                    FollowedActorsManager.shared.removeFollowedActor(actorId: details.id)
                }
            }) {
                HStack {
                    Image(systemName: isFollowing ? "person.fill.checkmark" : "person.badge.plus")
                        .font(.system(size: 16, weight: .medium))
                    Text(isFollowing ? "Following" : "Follow")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isFollowing ? Color.blue : Color.white.opacity(0.15))
                )
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(activityItems: createShareItems(actor: actor, details: details))
        }
    }
    
    private func createShareItems(actor: CastMember, details: ActorDetails) -> [Any] {
        var shareText = "🎬 \(details.name)\n\n"
        
        if let biography = details.biography, !biography.isEmpty {
            let bioPreview = biography.count > 200 ? String(biography.prefix(200)) + "..." : biography
            shareText += "\(bioPreview)\n\n"
        }
        
        shareText += "📊 Statistics:\n"
        shareText += "• \(details.totalMovies) movies\n"
        shareText += "• Average rating: \(details.averageRating)/10\n"
        shareText += "• Popularity: \(String(format: "%.1f", details.popularity))\n\n"
        
        if !details.topGenres.isEmpty {
            shareText += "🎭 Top Genres: \(details.topGenres.joined(separator: ", "))\n\n"
        }
        
        if !details.recentMovies.isEmpty {
            shareText += "🎥 Recent Movies:\n"
            details.recentMovies.prefix(5).forEach { movie in
                let rating = movie.rating > 0 ? " ⭐ \(String(format: "%.1f", movie.rating))" : ""
                shareText += "• \(movie.title)\(rating)\n"
            }
            shareText += "\n"
        }
        
        if let profileUrl = details.profileUrl {
            shareText += "View profile: \(profileUrl)\n\n"
        }
        
        shareText += "Shared from MOVIQ 🎬"
        
        return [shareText]
    }
}

// MARK: - Stat Detail View

struct StatDetailView: View {
    let stat: Int
    let details: ActorDetails
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            switch stat {
            case 0:
                Text("Total Movies")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text("\(details.totalMovies) movies in total")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
            case 1:
                Text("Average Rating")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text("Average rating of \(details.averageRating) across all movies")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
            case 2:
                Text("Popularity Score")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text("Popularity score of \(String(format: "%.1f", details.popularity))")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
            default:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.15))
        )
        .padding(.horizontal, 16)
    }
}

// MARK: - Career Timeline Section

struct CareerTimelineSection: View {
    let movies: [ActorMovie]
    
    // Group movies by career periods
    private var careerPeriods: [(period: String, movies: [ActorMovie], color: Color)] {
        let sortedMovies = movies.sorted { ($0.releaseDate ?? "") < ($1.releaseDate ?? "") }
        
        guard !sortedMovies.isEmpty else { return [] }
        
        let totalYears = getYearsDifference(from: sortedMovies.first?.releaseDate, to: sortedMovies.last?.releaseDate)
        
        if totalYears < 5 {
            return [("Career Start", sortedMovies, .blue)]
        } else if totalYears < 10 {
            let midPoint = sortedMovies.count / 2
            return [
                ("Early Career", Array(sortedMovies.prefix(midPoint)), .blue),
                ("Rising Star", Array(sortedMovies.suffix(from: midPoint)), .purple)
            ]
        } else {
            // Divide into early, breakthrough, peak
            let thirdPoint = sortedMovies.count / 3
            let twoThirds = (sortedMovies.count * 2) / 3
            return [
                ("Early Years", Array(sortedMovies.prefix(thirdPoint)), .blue),
                ("Breakthrough", Array(sortedMovies[thirdPoint..<twoThirds]), .purple),
                ("Peak Performance", Array(sortedMovies.suffix(from: twoThirds)), .orange)
            ]
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.title2)
                    .foregroundColor(.white)
                Text("Career Timeline")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 24) {
                ForEach(Array(careerPeriods.enumerated()), id: \.offset) { index, period in
                    CareerPeriodView(
                        period: period.period,
                        movies: period.movies,
                        color: period.color,
                        isLast: index == careerPeriods.count - 1
                    )
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
        )
        .padding(.horizontal, 16)
    }
    
    private func getYearsDifference(from startDate: String?, to endDate: String?) -> Int {
        guard let start = startDate, let end = endDate else { return 0 }
        let startYear = Int(start.prefix(4)) ?? 0
        let endYear = Int(end.prefix(4)) ?? 0
        return endYear - startYear
    }
}

struct CareerPeriodView: View {
    let period: String
    let movies: [ActorMovie]
    let color: Color
    let isLast: Bool
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Period Header
            Button(action: { withAnimation(.spring()) { isExpanded.toggle() }}) {
                HStack {
                    // Period indicator
                    Circle()
                        .fill(color)
                        .frame(width: 16, height: 16)
                        .overlay(
                            Circle()
                                .stroke(color.opacity(0.3), lineWidth: 4)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(period)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            Label("\(movies.count) films", systemImage: "film")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.7))
                            
                            if let avgRating = calculateAverageRating() {
                                Label(String(format: "%.1f", avgRating), systemImage: "star.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(.yellow)
                            }
                            
                            if let years = getYearRange() {
                                Text(years)
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Expanded movies list
            if isExpanded {
                VStack(spacing: 8) {
                    ForEach(movies.prefix(5)) { movie in
                        TimelineMovieRow(movie: movie)
                    }
                    
                    if movies.count > 5 {
                        Text("+ \(movies.count - 5) more films")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.5))
                            .padding(.top, 4)
                    }
                }
                .padding(.leading, 32)
            }
            
            // Connection line to next period
            if !isLast {
                Rectangle()
                    .fill(color.opacity(0.3))
                    .frame(width: 2, height: 20)
                    .padding(.leading, 7)
            }
        }
    }
    
    private func calculateAverageRating() -> Double? {
        let ratedMovies = movies.filter { $0.rating > 0 }
        guard !ratedMovies.isEmpty else { return nil }
        return ratedMovies.map { $0.rating }.reduce(0, +) / Double(ratedMovies.count)
    }
    
    private func getYearRange() -> String? {
        let years = movies.compactMap { movie -> Int? in
            guard let date = movie.releaseDate else { return nil }
            return Int(date.prefix(4))
        }
        guard let min = years.min(), let max = years.max() else { return nil }
        return min == max ? "\(min)" : "\(min) - \(max)"
    }
}

struct TimelineMovieRow: View {
    let movie: ActorMovie
    
    var body: some View {
        HStack(spacing: 12) {
            // Movie poster thumbnail
            if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 40, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    } else {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 40, height: 60)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(movie.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                if !movie.character.isEmpty {
                    Text(movie.character)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(1)
                }
                
                if let year = movie.releaseDate?.prefix(4) {
                    Text(String(year))
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            
            Spacer()
            
            if movie.rating > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.yellow)
                    Text(String(format: "%.1f", movie.rating))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.05))
        )
    }
}

// MARK: - Genre Distribution Chart

struct GenreDistributionChart: View {
    let details: ActorDetails
    
    // Use real genre distribution if available
    private var genreData: [GenreCount] {
        if !details.genreDistribution.isEmpty {
            return details.genreDistribution
        }
        
        // If backend doesn't provide genreDistribution, we can't show accurate data
        // Return empty to hide the chart
        return []
    }
    
    private let colorPalette: [Color] = [
        Color(red: 1.0, green: 0.3, blue: 0.3),    // Red
        Color(red: 0.3, green: 0.6, blue: 1.0),    // Blue
        Color(red: 0.3, green: 0.9, blue: 0.5),    // Green
        Color(red: 1.0, green: 0.8, blue: 0.2),    // Yellow
        Color(red: 0.8, green: 0.3, blue: 1.0),    // Purple
        Color(red: 1.0, green: 0.5, blue: 0.2),    // Orange
        Color(red: 0.3, green: 0.9, blue: 0.9),    // Cyan
        Color(red: 1.0, green: 0.4, blue: 0.7),    // Pink
    ]
    
    var body: some View {
        // Only show if we have real data
        if genreData.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "chart.pie.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                    Text("Genre Distribution")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                
                // Total movies info
                HStack {
                    Text("\(details.totalMovies) films analyzed")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                }
                
                // Genre bars with real data
                VStack(spacing: 16) {
                    ForEach(Array(genreData.prefix(8).enumerated()), id: \.element.genre) { index, genreCount in
                        GenreBarRow(
                            genreCount: genreCount,
                            color: colorPalette[index % colorPalette.count],
                            totalMovies: details.totalMovies
                        )
                    }
                }
                
                // Pie chart visualization
                if genreData.count > 1 {
                    GenrePieChart(genreData: Array(genreData.prefix(6)))
                        .frame(height: 220)
                        .padding(.top, 12)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .padding(.horizontal, 16)
        }
    }
}

struct GenreBarRow: View {
    let genreCount: GenreCount
    let color: Color
    let totalMovies: Int
    @State private var animatedWidth: CGFloat = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Color indicator
                Circle()
                    .fill(color)
                    .frame(width: 12, height: 12)
                
                // Genre name
                Text(genreCount.genre)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Count and percentage
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(genreCount.count) films")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(String(format: "%.1f%%", genreCount.percentage))
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            
            // Animated progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 10)
                    
                    // Foreground with gradient
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.6)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: geometry.size.width * animatedWidth,
                            height: 10
                        )
                }
            }
            .frame(height: 10)
            .onAppear {
                withAnimation(.easeOut(duration: 1.0)) {
                    animatedWidth = CGFloat(genreCount.percentage / 100.0)
                }
            }
        }
    }
}

struct GenrePieChart: View {
    let genreData: [GenreCount]
    
    private let colorPalette: [Color] = [
        Color(red: 1.0, green: 0.3, blue: 0.3),
        Color(red: 0.3, green: 0.6, blue: 1.0),
        Color(red: 0.3, green: 0.9, blue: 0.5),
        Color(red: 1.0, green: 0.8, blue: 0.2),
        Color(red: 0.8, green: 0.3, blue: 1.0),
        Color(red: 1.0, green: 0.5, blue: 0.2),
    ]
    
    var body: some View {
        HStack(spacing: 24) {
            // Pie chart
            ZStack {
                ForEach(Array(genreData.enumerated()), id: \.element.genre) { index, genreCount in
                    PieSlice(
                        startAngle: startAngle(for: index),
                        endAngle: endAngle(for: index),
                        color: colorPalette[index % colorPalette.count]
                    )
                }
            }
            .frame(width: 160, height: 160)
            
            // Legend
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(genreData.enumerated()), id: \.element.genre) { index, genreCount in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(colorPalette[index % colorPalette.count])
                            .frame(width: 10, height: 10)
                        
                        Text(genreCount.genre)
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text(String(format: "%.0f%%", genreCount.percentage))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
    }
    
    private func startAngle(for index: Int) -> Angle {
        let total = genreData.prefix(index).reduce(0.0) { $0 + $1.percentage }
        return Angle(degrees: total * 3.6 - 90)
    }
    
    private func endAngle(for index: Int) -> Angle {
        let total = genreData.prefix(index + 1).reduce(0.0) { $0 + $1.percentage }
        return Angle(degrees: total * 3.6 - 90)
    }
}

struct PieSlice: View {
    let startAngle: Angle
    let endAngle: Angle
    let color: Color
    @State private var animatedEndAngle: Angle
    
    init(startAngle: Angle, endAngle: Angle, color: Color) {
        self.startAngle = startAngle
        self.endAngle = endAngle
        self.color = color
        _animatedEndAngle = State(initialValue: startAngle)
    }
    
    var body: some View {
        Path { path in
            let center = CGPoint(x: 80, y: 80)
            path.move(to: center)
            path.addArc(
                center: center,
                radius: 80,
                startAngle: startAngle,
                endAngle: animatedEndAngle,
                clockwise: false
            )
            path.closeSubpath()
        }
        .fill(color)
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animatedEndAngle = endAngle
            }
        }
    }
}

// MARK: - Career Rating Chart

struct CareerRatingChart: View {
    let movies: [ActorMovie]
    let details: ActorDetails
    
    private var sortedMovies: [ActorMovie] {
        movies.sorted { ($0.releaseDate ?? "") < ($1.releaseDate ?? "") }
    }
    
    private var maxRating: Double {
        movies.map { $0.rating }.max() ?? 10.0
    }
    
    // Decade statistics
    private var decadeStatistics: [DecadeStats] {
        if !details.decadeStats.isEmpty {
            return details.decadeStats
        }
        
        // Fallback: calculate from movies
        return calculateDecadeStats()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "chart.xyaxis.line")
                    .font(.title2)
                    .foregroundColor(.white)
                Text("Career Evolution")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            
            // Decade stats cards
            if !decadeStatistics.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(decadeStatistics) { stat in
                            DecadeStatCard(stat: stat)
                        }
                    }
                }
            }
            
            // Rating evolution chart
            VStack(alignment: .leading, spacing: 12) {
                Text("Rating Trend")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                
                GeometryReader { geometry in
                    ChartContentView(
                        sortedMovies: sortedMovies,
                        maxRating: maxRating,
                        geometry: geometry
                    )
                }
                .frame(height: 200)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.05))
                )
            }
            
            // Career insights
            CareerInsightsView(movies: movies, decadeStats: decadeStatistics)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .padding(.horizontal, 16)
    }
    
    private func calculateDecadeStats() -> [DecadeStats] {
        var decadeMap: [String: (movies: [ActorMovie], ratings: [Double], genres: [String: Int])] = [:]
        
        for movie in movies {
            guard let year = movie.releaseDate?.prefix(4),
                  let yearInt = Int(year) else { continue }
            
            let decade = "\(yearInt / 10 * 10)s"
            
            if decadeMap[decade] == nil {
                decadeMap[decade] = ([], [], [:])
            }
            
            decadeMap[decade]?.movies.append(movie)
            if movie.rating > 0 {
                decadeMap[decade]?.ratings.append(movie.rating)
            }
        }
        
        return decadeMap.map { decade, data in
            let avgRating = data.ratings.isEmpty ? 0.0 : data.ratings.reduce(0, +) / Double(data.ratings.count)
            let bestMovie = data.movies.max(by: { $0.rating < $1.rating })?.title
            
            return DecadeStats(
                decade: decade,
                movieCount: data.movies.count,
                averageRating: avgRating,
                topGenre: "Drama", // Default
                bestMovie: bestMovie
            )
        }.sorted { $0.decade < $1.decade }
    }
}

struct DecadeStatCard: View {
    let stat: DecadeStats
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Decade label
            Text(stat.decade)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Divider()
                .background(Color.white.opacity(0.3))
            
            // Stats
            VStack(alignment: .leading, spacing: 8) {
                StatRow(icon: "film", label: "Films", value: "\(stat.movieCount)")
                
                StatRow(
                    icon: "star.fill",
                    label: "Avg Rating",
                    value: String(format: "%.1f", stat.averageRating),
                    valueColor: getRatingColor(stat.averageRating)
                )
                
                if !stat.topGenre.isEmpty {
                    StatRow(icon: "theatermasks", label: "Top Genre", value: stat.topGenre)
                }
            }
            
            // Best movie
            if let bestMovie = stat.bestMovie, !bestMovie.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Best Film")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text(bestMovie)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .frame(width: 180)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private func getRatingColor(_ rating: Double) -> Color {
        if rating >= 7.5 { return .green }
        if rating >= 6.0 { return .yellow }
        return .orange
    }
}

struct StatRow: View {
    let icon: String
    let label: String
    let value: String
    var valueColor: Color = .white
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 16)
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(valueColor)
        }
    }
}

struct CareerInsightsView: View {
    let movies: [ActorMovie]
    let decadeStats: [DecadeStats]
    
    private var insights: [String] {
        var results: [String] = []
        
        // Most productive decade
        if let mostProductive = decadeStats.max(by: { $0.movieCount < $1.movieCount }) {
            results.append("📈 Most productive in \(mostProductive.decade) with \(mostProductive.movieCount) films")
        }
        
        // Best rated decade
        if let bestRated = decadeStats.max(by: { $0.averageRating < $1.averageRating }) {
            results.append("⭐ Highest ratings in \(bestRated.decade) (avg \(String(format: "%.1f", bestRated.averageRating)))")
        }
        
        // Career span
        let years = movies.compactMap { movie -> Int? in
            guard let date = movie.releaseDate else { return nil }
            return Int(date.prefix(4))
        }
        if let minYear = years.min(), let maxYear = years.max() {
            let span = maxYear - minYear
            if span > 0 {
                results.append("🎬 \(span)-year career spanning \(minYear) to \(maxYear)")
            }
        }
        
        // High rated movies percentage
        let highRated = movies.filter { $0.rating >= 7.0 }.count
        if movies.count > 0 {
            let percentage = (Double(highRated) / Double(movies.count)) * 100
            results.append("🏆 \(Int(percentage))% of films rated 7.0+")
        }
        
        return results
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Career Insights")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(alignment: .leading, spacing: 10) {
                ForEach(insights, id: \.self) { insight in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 6, height: 6)
                            .padding(.top, 6)
                        
                        Text(insight)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.05))
            )
        }
        .padding(.top, 8)
    }
}

private struct ChartContentView: View {
    let sortedMovies: [ActorMovie]
    let maxRating: Double
    let geometry: GeometryProxy
    
    var body: some View {
        ZStack {
            // Grid lines
            ForEach(0..<5, id: \.self) { i in
                let y = geometry.size.height / 4 * CGFloat(i)
                Path { path in
                    path.move(to: CGPoint(x: 20, y: y))
                    path.addLine(to: CGPoint(x: geometry.size.width - 20, y: y))
                }
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
            }
            
            // Rating line and points
            if sortedMovies.count > 1 {
                RatingLineView(
                    sortedMovies: sortedMovies,
                    maxRating: maxRating,
                    geometry: geometry
                )
            }
        }
    }
}

private struct RatingLineView: View {
    let sortedMovies: [ActorMovie]
    let maxRating: Double
    let geometry: GeometryProxy
    
    var body: some View {
        ZStack {
            // Rating line
            Path { path in
                for (index, movie) in sortedMovies.enumerated() {
                    let point = calculatePoint(for: index, movie: movie)
                    if index == 0 {
                        path.move(to: point)
                    } else {
                        path.addLine(to: point)
                    }
                }
            }
            .stroke(Color.blue, lineWidth: 3)
            
            // Points
            ForEach(Array(sortedMovies.enumerated()), id: \.offset) { index, movie in
                let point = calculatePoint(for: index, movie: movie)
                Circle()
                    .fill(Color.blue)
                    .frame(width: 12, height: 12)
                    .position(point)
            }
        }
    }
    
    private func calculatePoint(for index: Int, movie: ActorMovie) -> CGPoint {
        let x = 20 + (geometry.size.width - 40) / CGFloat(sortedMovies.count - 1) * CGFloat(index)
        let y = 20 + (geometry.size.height - 40) - ((movie.rating / maxRating) * (geometry.size.height - 40))
        return CGPoint(x: x, y: y)
    }
}

// MARK: - ActorMovie Extension

extension ActorMovie {
    func toMovie() -> Movie {
        return Movie(
            id: self.id,
            title: self.title,
            overview: nil,
            genres: [],
            duration: nil,
            releaseDate: self.releaseDate,
            posterPath: self.posterPath,
            backdropPath: nil,
            rating: self.rating,
            actors: nil,
            director: nil,
            tmdbId: Int(self.id),
            trailerUrl: nil,
            cast: nil,
            budget: nil,
            revenue: nil,
            originalLanguage: nil,
            dominantColor: nil,
            recommendationReason: nil,
            relevanceScore: nil
        )
    }
}

// MARK: - Preview

struct ActorDetailView_Previews: PreviewProvider {
    static var previews: some View {
        ActorDetailView(actor: CastMember(
            id: 1,
            name: "Leonardo DiCaprio",
            character: "Dom Cobb",
            profilePath: "/wo2hJpn04vbtmh0B9utCFdsQhxM.jpg"
        ))
        .preferredColorScheme(.dark)
    }
}

