import SwiftUI

enum FollowedTab {
    case actors, rumors, upcoming
}

struct FollowedActorsAndRumorsView: View {
    @State private var selectedTab: FollowedTab
    @State private var followedActors: [ActorDetails] = []
    @State private var rumors: [ActorRumor] = []
    @State private var upcomingMovies: [Movie] = []
    @State private var isLoadingRumors = false
    @State private var isLoadingUpcoming = false
    @State private var selectedActor: CastMember?
    @State private var showActorDetail = false
    @State private var selectedRumor: ActorRumor?
    @State private var showRumorDetail = false
    @State private var selectedMovie: Movie?
    @State private var showMovieDetail = false
    @State private var savedRumorsCount = 0
    @Environment(\.dismiss) var dismiss
    
    init(initialTab: FollowedTab = .actors) {
        _selectedTab = State(initialValue: initialTab)
    }
    
    var body: some View {
        ZStack {
            // Animated gradient background
            AnimatedGradientBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Magical Header with animated tabs
                AnimatedTabsHeader(
                    selectedTab: $selectedTab,
                    followedActorsCount: followedActors.count,
                    rumorsCount: rumors.count,
                    upcomingMoviesCount: upcomingMovies.count,
                    savedRumorsCount: savedRumorsCount,
                    onBackClick: { dismiss() }
                )
                
                // Content with smooth transitions
                ZStack {
                    switch selectedTab {
                    case .actors:
                        if followedActors.isEmpty {
                            EmptyActorsState()
                                .transition(.opacity)
                        } else {
                            MagicalActorsView(
                                actors: followedActors,
                                onActorClick: { actor in
                                    selectedActor = CastMember(
                                        id: actor.id,
                                        name: actor.name,
                                        character: "",
                                        profilePath: actor.profilePath
                                    )
                                    showActorDetail = true
                                },
                                onUnfollow: { actor in
                                    FollowedActorsManager.shared.removeFollowedActor(actorId: actor.id)
                                    loadFollowedActors()
                                }
                            )
                            .transition(.opacity)
                        }
                    case .rumors:
                        if isLoadingRumors {
                            LoadingRumorsState()
                                .transition(.opacity)
                        } else if rumors.isEmpty {
                            EmptyRumorsState(hasActors: !followedActors.isEmpty)
                                .transition(.opacity)
                        } else {
                            MagicalRumorsFeed(
                                rumors: rumors,
                                onRumorClick: { rumor in
                                    selectedRumor = rumor
                                    showRumorDetail = true
                                },
                                onActorClick: { rumor in
                                    selectedActor = CastMember(
                                        id: rumor.actorId,
                                        name: rumor.actorName,
                                        character: "",
                                        profilePath: rumor.actorProfileUrl?.replacingOccurrences(of: "https://image.tmdb.org/t/p/w185", with: "")
                                    )
                                    showActorDetail = true
                                }
                            )
                            .transition(.opacity)
                        }
                    case .upcoming:
                        if isLoadingUpcoming {
                            LoadingUpcomingState()
                                .transition(.opacity)
                        } else if upcomingMovies.isEmpty {
                            EmptyUpcomingState()
                                .transition(.opacity)
                        } else {
                            MagicalUpcomingMoviesView(
                                movies: upcomingMovies,
                                onMovieClick: { movie in
                                    selectedMovie = movie
                                    showMovieDetail = true
                                }
                            )
                            .transition(.opacity)
                        }
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: selectedTab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .task {
            // First, sync local actors to backend (migrate existing data)
            let localActors = FollowedActorsManager.shared.getFollowedActors()
            if !localActors.isEmpty {
                print("📤 Found \(localActors.count) local actors, syncing to backend first...")
                await FollowedActorsManager.shared.syncToBackend()
            }
            
            // Then, load from backend (this will merge with local)
            do {
                let syncedActors = await FollowedActorsManager.shared.syncFromBackend()
                await MainActor.run {
                    followedActors = syncedActors
                    print("✅ Loaded \(followedActors.count) actors (from backend)")
                }
            } catch {
                // If sync fails, use local cache
                print("⚠️ Backend sync failed, using local cache: \(error)")
                followedActors = FollowedActorsManager.shared.getFollowedActors()
            }
            
            // Load saved rumors count
            do {
                let saved = try await RecommendationService.shared.getSavedRumors()
                await MainActor.run {
                    savedRumorsCount = saved.count
                }
            } catch {
                print("⚠️ Failed to load saved rumors count: \(error)")
            }
        }
        .onChange(of: selectedTab) { newTab in
            if newTab == .rumors && rumors.isEmpty && !followedActors.isEmpty {
                loadRumors()
            } else if newTab == .upcoming && upcomingMovies.isEmpty {
                loadUpcomingMovies()
            }
        }
        .navigationDestination(isPresented: $showActorDetail) {
            if let actor = selectedActor {
                ActorDetailView(actor: actor)
            }
        }
        .navigationDestination(isPresented: $showRumorDetail) {
            if let rumor = selectedRumor {
                ActorRumorDetailView(rumor: rumor)
            }
        }
        .navigationDestination(isPresented: $showMovieDetail) {
            if let movie = selectedMovie {
                MovieDetailView(movie: movie)
            }
        }
    }
    
    private func loadFollowedActors() {
        followedActors = FollowedActorsManager.shared.getFollowedActors()
    }
    
    private func loadRumors() {
        isLoadingRumors = true
        
        Task {
            do {
                let actorIds = followedActors.map { $0.id }
                let fetchedRumors = try await RecommendationService.shared.getActorRumors(actorIds: actorIds)
                await MainActor.run {
                    rumors = fetchedRumors
                    isLoadingRumors = false
                }
            } catch {
                await MainActor.run {
                    isLoadingRumors = false
                    print("Error loading rumors: \(error)")
                }
            }
        }
    }
    
    private func loadUpcomingMovies() {
        isLoadingUpcoming = true
        
        Task {
            do {
                let fetchedMovies = try await RecommendationService.shared.getUpcomingMovies(limit: 20)
                await MainActor.run {
                    upcomingMovies = fetchedMovies
                    isLoadingUpcoming = false
                    print("✅ Loaded \(upcomingMovies.count) upcoming movies")
                }
            } catch {
                await MainActor.run {
                    isLoadingUpcoming = false
                    print("❌ Error loading upcoming movies: \(error)")
                }
            }
        }
    }
}

// MARK: - Animated Gradient Background
struct AnimatedGradientBackground: View {
    @State private var gradientOffset: CGFloat = 0
    
    var body: some View {
        LinearGradient(
            colors: [
                Color(hex: "0F0C29"),
                Color(hex: "302B63"),
                Color(hex: "24243e"),
                Color(hex: "1a1a2e")
            ],
            startPoint: UnitPoint(
                x: 0.5 + 0.5 * cos(gradientOffset),
                y: 0.5 + 0.5 * sin(gradientOffset)
            ),
            endPoint: UnitPoint(
                x: 0.5 - 0.5 * cos(gradientOffset),
                y: 0.5 - 0.5 * sin(gradientOffset)
            )
        )
        .onAppear {
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: true)) {
                gradientOffset = .pi * 2
            }
        }
    }
}

// MARK: - Animated Tabs Header
struct AnimatedTabsHeader: View {
    @Binding var selectedTab: FollowedTab
    let followedActorsCount: Int
    let rumorsCount: Int
    let upcomingMoviesCount: Int
    let savedRumorsCount: Int
    let onBackClick: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Top bar with back button
            HStack {
                Button(action: onBackClick) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.1))
                            .frame(width: 48, height: 48)
                        
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                
                Spacer()
                
                Text("My Favorites")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .tracking(0.5)
                
                Spacer()
                
                // Saved Rumors Button (only show in RUMORS tab)
                if selectedTab == .rumors {
                    NavigationLink(destination: SavedRumorsView()) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: "4DABF7").opacity(0.2))
                                .frame(width: 48, height: 48)
                            
                            Image(systemName: "bookmark.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "4DABF7"))
                            
                            // Badge with count
                            if savedRumorsCount > 0 {
                                ZStack {
                                    Circle()
                                        .fill(Color.red)
                                        .frame(width: 20, height: 20)
                                    
                                    Text(savedRumorsCount > 99 ? "99+" : "\(savedRumorsCount)")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .offset(x: 16, y: -16)
                            }
                        }
                    }
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 48, height: 48)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [
                        Color(hex: "1a1a2e").opacity(0.95),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            
            // Animated tabs
            HStack(spacing: 4) {
                ForEach([(FollowedTab.actors, "Actors", followedActorsCount),
                         (FollowedTab.rumors, "Rumors", rumorsCount),
                         (FollowedTab.upcoming, "Upcoming", upcomingMoviesCount)], id: \.0) { tab, label, count in
                    RumorsTabButton(
                        label: label,
                        count: count,
                        isSelected: selectedTab == tab,
                        action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedTab = tab
                            }
                        }
                    )
                }
            }
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.1))
            )
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }
}

// MARK: - Tab Button
struct RumorsTabButton: View {
    let label: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(label)
                    .font(.system(size: 16, weight: isSelected ? .bold : .medium))
                    .foregroundColor(.white.opacity(isSelected ? 1.0 : 0.6))
                    .tracking(0.5)
                
                Text("\(count)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(isSelected ? 0.3 : 0.15))
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                Group {
                    if isSelected {
                        LinearGradient(
                            colors: [
                                Color(hex: "6366F1"),
                                Color(hex: "8B5CF6"),
                                Color(hex: "EC4899")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        LinearGradient(
                            colors: [Color.clear, Color.clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    }
                }
            )
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Magical Actors View
struct MagicalActorsView: View {
    let actors: [ActorDetails]
    let onActorClick: (ActorDetails) -> Void
    let onUnfollow: (ActorDetails) -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(Array(actors.enumerated()), id: \.element.id) { index, actor in
                    MagicalActorCard(
                        actor: actor,
                        index: index,
                        onActorClick: { onActorClick(actor) },
                        onUnfollow: { onUnfollow(actor) }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Magical Actor Card
struct MagicalActorCard: View {
    let actor: ActorDetails
    let index: Int
    let onActorClick: () -> Void
    let onUnfollow: () -> Void
    
    @State private var isPressed = false
    @State private var animated = false
    @State private var rotationAngle: Double = 0
    
    // Extracted sub-views to simplify type checking
    private var profileImageView: some View {
        ZStack {
            // Animated border gradient
            Circle()
                .fill(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "6366F1"),
                            Color(hex: "8B5CF6"),
                            Color(hex: "EC4899"),
                            Color(hex: "6366F1")
                        ]),
                        center: .center,
                        angle: .degrees(rotationAngle)
                    )
                )
                .frame(width: 104, height: 104)
                .blur(radius: 2)
            
            // Profile image
            if let profileUrl = actor.profileUrl, let url = URL(string: profileUrl) {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        placeholderImage
                    }
                }
                .frame(width: 100, height: 100)
                .clipShape(Circle())
            } else {
                placeholderImage
            }
        }
    }
    
    private var placeholderImage: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [Color(hex: "6366F1"), Color(hex: "8B5CF6")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 100, height: 100)
            .overlay(
                Text(actor.name.prefix(2).uppercased())
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            )
    }
    
    private var actorInfoView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(actor.name)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .tracking(0.3)
            
            if let department = actor.knownForDepartment, !department.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "briefcase.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "8B5CF6"))
                    
                    Text(department)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "film.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "EC4899"))
                    
                    Text("\(actor.totalMovies)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("films")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                if actor.averageRating != "0.0" {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.yellow)
                        
                        Text(actor.averageRating)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(Color.white.opacity(0.15))
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.15),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .shadow(color: Color(hex: "6366F1").opacity(0.5), radius: 24, x: 0, y: 12)
    }
    
    var body: some View {
        Button(action: onActorClick) {
            HStack(spacing: 16) {
                profileImageView
                actorInfoView
                Spacer()
                
                Button(action: onUnfollow) {
                    ZStack {
                        Circle()
                            .fill(Color.red.opacity(0.15))
                            .frame(width: 48, height: 48)
                        
                        Image(systemName: "person.badge.minus")
                            .font(.system(size: 20))
                            .foregroundColor(.red)
                    }
                }
            }
            .padding(20)
            .background(cardBackground)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .opacity(animated ? 1.0 : 0.0)
        .offset(y: animated ? 0 : 50)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.1)) {
                animated = true
            }
            
            // Animate border rotation
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                rotationAngle = 360
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// MARK: - Magical Rumors Feed
struct MagicalRumorsFeed: View {
    let rumors: [ActorRumor]
    let onRumorClick: (ActorRumor) -> Void
    let onActorClick: (ActorRumor) -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(Array(rumors.enumerated()), id: \.element.id) { index, rumor in
                    MagicalRumorCard(
                        rumor: rumor,
                        index: index,
                        onRumorClick: { onRumorClick(rumor) },
                        onActorClick: { onActorClick(rumor) }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Magical Rumor Card
struct MagicalRumorCard: View {
    let rumor: ActorRumor
    let index: Int
    let onRumorClick: () -> Void
    let onActorClick: () -> Void
    
    @State private var isPressed = false
    @State private var animated = false
    
    private var typeColors: [Color] {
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
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isPressed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    isPressed = false
                    onRumorClick()
                }
            }
        }) {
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
                        .shadow(color: Color(hex: "6366F1").opacity(0.3), radius: 8, x: 0, y: 4)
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
                    
                    VStack(alignment: .leading, spacing: 4) {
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
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: typeColors,
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                )
                            
                            if rumor.verified {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "4DABF7"))
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Text(formatRumorDate(rumor.date))
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                // Title with gradient
                Text(rumor.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                // Content (preview only)
                Text(rumor.content)
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.9))
                    .lineSpacing(4)
                    .lineLimit(4)
                
                if rumor.content.count > 150 {
                    HStack(spacing: 4) {
                        Text("Read more")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(typeColors[0])
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(typeColors[0])
                    }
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
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.gray.opacity(0.3))
                        }
                    }
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 6)
                }
                
                // Action button with gradient
                Button(action: onActorClick) {
                    HStack {
                        Image(systemName: "person.fill")
                            .font(.system(size: 18))
                        Text("View Profile")
                            .font(.system(size: 15, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: typeColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.white.opacity(0.1))
                    .background(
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
                    )
                    .shadow(color: typeColors[0].opacity(0.5), radius: 24, x: 0, y: 12)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .opacity(animated ? 1.0 : 0.0)
        .offset(y: animated ? 0 : 80)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.1)) {
                animated = true
            }
        }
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
            outputFormatter.dateFormat = "MMM d"
            return outputFormatter.string(from: date)
        }
        
        let simpleFormatter = DateFormatter()
        simpleFormatter.dateFormat = "yyyy-MM-dd"
        if let date = simpleFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d"
            return outputFormatter.string(from: date)
        }
        
        return dateString
    }
}

// MARK: - Empty States
struct EmptyActorsState: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "6366F1").opacity(0.3),
                                Color(hex: "8B5CF6").opacity(0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "person.badge.plus")
                    .font(.system(size: 64))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Text("No Followed Actors")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text("Start following your favorite actors to see them here and get personalized news!")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)
            
            Spacer()
        }
    }
}

struct EmptyRumorsState: View {
    let hasActors: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "EC4899").opacity(0.3),
                                Color(hex: "8B5CF6").opacity(0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "newspaper.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Text(hasActors ? "No Rumors Yet" : "No Rumors Available")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(hasActors ?
                "Stay tuned! News and updates from your followed actors will appear here soon." :
                "Follow actors to see their latest news, upcoming projects, and trending updates!")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)
            
            Spacer()
        }
    }
}

struct LoadingRumorsState: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "6366F1")))
                .scaleEffect(1.2)
            
            Text("Loading rumors...")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))
        }
    }
}

struct LoadingUpcomingState: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "6366F1")))
                .scaleEffect(1.2)
            
            Text("Loading upcoming movies...")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))
        }
    }
}

struct EmptyUpcomingState: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "4DABF7").opacity(0.3),
                                Color(hex: "3B82F6").opacity(0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "film.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Text("No Upcoming Movies")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text("Check back soon for new upcoming releases!")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)
            
            Spacer()
        }
    }
}

// MARK: - Magical Upcoming Movies View
struct MagicalUpcomingMoviesView: View {
    let movies: [Movie]
    let onMovieClick: (Movie) -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(Array(movies.enumerated()), id: \.element.id) { index, movie in
                    MagicalUpcomingMovieCard(
                        movie: movie,
                        index: index,
                        onMovieClick: { onMovieClick(movie) }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Magical Upcoming Movie Card
struct MagicalUpcomingMovieCard: View {
    let movie: Movie
    let index: Int
    let onMovieClick: () -> Void
    
    @State private var isPressed = false
    @State private var animated = false
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(Color.white.opacity(0.15))
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.15),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .shadow(color: Color(hex: "4DABF7").opacity(0.5), radius: 24, x: 0, y: 12)
    }
    
    var body: some View {
        Button(action: {
            print("🎬 Clicked on upcoming movie: \(movie.title) (ID: \(movie.id))")
            onMovieClick()
        }) {
            HStack(spacing: 16) {
                // Movie Poster
                if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                    AsyncImage(url: url) { phase in
                        if case .success(let image) = phase {
                            image
                                .resizable()
                                .scaledToFill()
                        } else {
                            placeholderPoster
                        }
                    }
                    .frame(width: 100, height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    placeholderPoster
                }
                
                // Movie Info
                VStack(alignment: .leading, spacing: 8) {
                    Text(movie.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .tracking(0.3)
                        .lineLimit(2)
                    
                    if let releaseDate = movie.releaseDate {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "4DABF7"))
                            
                            Text(formatReleaseDate(releaseDate))
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    
                    if movie.rating > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.yellow)
                            
                            Text(String(format: "%.1f", movie.rating))
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    
                    if !movie.genre.isEmpty {
                        HStack(spacing: 8) {
                            ForEach(movie.genre.prefix(2), id: \.self) { genre in
                                Text(genre)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(Color(hex: "4DABF7"))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        Capsule()
                                            .fill(Color(hex: "4DABF7").opacity(0.2))
                                    )
                            }
                        }
                        .padding(.top, 4)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(20)
            .background(cardBackground)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .opacity(animated ? 1.0 : 0.0)
        .offset(y: animated ? 0 : 50)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.1)) {
                animated = true
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
    
    private var placeholderPoster: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(
                LinearGradient(
                    colors: [Color(hex: "4DABF7"), Color(hex: "3B82F6")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 100, height: 150)
            .overlay(
                Text(movie.title.prefix(2).uppercased())
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            )
    }
    
    private func formatReleaseDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        if let date = formatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d, yyyy"
            return outputFormatter.string(from: date)
        }
        
        return dateString
    }
}

#Preview {
    FollowedActorsAndRumorsView()
}
