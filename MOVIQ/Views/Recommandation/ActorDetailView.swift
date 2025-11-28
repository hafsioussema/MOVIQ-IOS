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
                
                // Statistics Section
                StatisticsSection(details: details)
                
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
                
                // Profile Images Gallery
                if !details.profileImages.isEmpty {
                    ProfileImagesGallery(images: details.profileImages)
                }
                
                // Recent Movies
                if !details.recentMovies.isEmpty {
                    RecentMoviesSection(movies: details.recentMovies)
                }
                
                Spacer(minLength: 100)
            }
        }
        .ignoresSafeArea(.all, edges: .top)
        .overlay(alignment: .topLeading) {
            // Back Button
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Circle().fill(Color.black.opacity(0.6)))
            }
            .padding(.leading, 20)
            .padding(.top, 50)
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
    
    var body: some View {
        HStack(spacing: 12) {
            ActorStatCard(
                icon: "film",
                value: "\(details.totalMovies)",
                label: "Movies"
            )
            
            ActorStatCard(
                icon: "star.fill",
                value: details.averageRating,
                label: "Avg Rating"
            )
            
            ActorStatCard(
                icon: "chart.line.uptrend.xyaxis",
                value: String(format: "%.1f", details.popularity),
                label: "Popularity"
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }
}

struct ActorStatCard: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white)
            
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
                .fill(Color.white.opacity(0.1))
        )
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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Gallery")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(images.prefix(10).enumerated()), id: \.offset) { _, image in
                        if let urlString = image.url, let url = URL(string: urlString) {
                            AsyncImage(url: url) { phase in
                                if case .success(let img) = phase {
                                    img
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 120, height: 180)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                }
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

