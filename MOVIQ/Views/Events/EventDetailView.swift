import SwiftUI

struct EventDetailView: View {
    let eventId: String
    @StateObject private var viewModel = EventsViewModel()
    @Environment(\.dismiss) private var dismiss
    
    // Fixed 3 columns for better density and poster display
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        ZStack {
            // 🎥 Video Background
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            // 🌑 Dark Overlay
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            // 🌟 Main Content
            if viewModel.isLoadingDetails {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.5)
            } else if let errorMessage = viewModel.errorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 50))
                        .foregroundColor(.yellow)
                    Text(errorMessage)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                    Button("Retry") {
                        viewModel.loadEventDetails(eventId: eventId)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color(hex: "E91E63"))
                    .foregroundColor(.white)
                    .cornerRadius(25)
                }
            } else if let eventDetails = viewModel.eventDetails {
                ScrollView {
                    // Header Image
                    EventHeaderView(event: eventDetails.event) {
                        dismiss()
                    }
                    
                    VStack(alignment: .leading, spacing: 32) {
                        // About Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("About the Event")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            if !eventDetails.event.description.isEmpty {
                                Text(eventDetails.event.description)
                                    .font(.body)
                                    .foregroundColor(.white.opacity(0.7))
                                    .lineSpacing(4)
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Categories Grid
                        if !eventDetails.categories.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Awards & Nominees")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 20)
                                
                                let flattenedNominations = getUniqueNominations(from: eventDetails.categories)
                                
                                LazyVGrid(columns: columns, spacing: 24) {
                                    ForEach(flattenedNominations) { item in
                                        if let movieData = item.nomination.movieData {
                                            NavigationLink(destination: MovieDetailView(movie: Movie(
                                                id: movieData.id,
                                                title: movieData.title,
                                                posterPath: movieData.posterUrl
                                            ))) {
                                                NominationShowcaseCard(
                                                    nomination: item.nomination,
                                                    categoryName: item.categoryName
                                                )
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                        } else {
                                            NominationShowcaseCard(
                                                nomination: item.nomination,
                                                categoryName: item.categoryName
                                            )
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        
                        Spacer(minLength: 80)
                    }
                }
                .scrollIndicators(.hidden)
                .ignoresSafeArea(edges: .top)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadEventDetails(eventId: eventId)
        }
    }
}

struct GridNomination: Identifiable {
    let id = UUID()
    let categoryName: String
    let nomination: AwardNomination
}

extension EventDetailView {
    func getUniqueNominations(from categories: [CategoryWithNominations]) -> [GridNomination] {
        let all = categories.flatMap { cat in
            cat.nominations.map { nom in GridNomination(categoryName: cat.category.name, nomination: nom) }
        }
        
        var seen = Set<String>()
        return all.filter { item in
            let key = "\(item.categoryName)-\(item.nomination.nomineeName)"
            if seen.contains(key) { return false }
            seen.insert(key)
            return true
        }
    }
}

// MARK: - Components

struct EventHeaderView: View {
    let event: Event
    let onBack: () -> Void
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background Image
            if let bannerUrl = event.bannerUrl, let url = URL(string: bannerUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle().fill(Color(hex: "2D2D3A"))
                }
                .frame(width: UIScreen.main.bounds.width, height: 320)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [.black.opacity(0.3), .black.opacity(0.95)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            } else {
                Rectangle()
                    .fill(Color(hex: "2D2D3A"))
                    .frame(width: UIScreen.main.bounds.width, height: 320)
                    .overlay(
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.9)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            
            // Back Button (Top Left)
            VStack {
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }
                    Spacer()
                }
                .padding(.top, 60) // Safe area
                .padding(.horizontal, 20)
                
                Spacer()
            }
            
            // Content (Bottom Left)
            VStack(alignment: .leading, spacing: 8) {
                // Badges
                HStack(spacing: 8) {
                    if let status = event.status {
                        StatusBadge(status: status)
                    }
                    
                    Text("\(event.type.rawValue)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                        .foregroundColor(.white)
                }
                
                Text(event.name)
                    .font(.system(size: 36, weight: .black))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 4)
                    .lineLimit(2)
                
                HStack(spacing: 16) {
                    Label("\(event.edition)\(ordinalSuffix(for: event.edition)) Edition", systemImage: "trophy.fill")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Label(formatDate(event.startDate), systemImage: "calendar")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(20)
            .padding(.bottom, 20)
        }
        .frame(width: UIScreen.main.bounds.width, height: 320)
    }
    
    func formatDate(_ dateString: String) -> String {
       let inputFormatter = DateFormatter()
       inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
       if let date = inputFormatter.date(from: dateString) {
           let outputFormatter = DateFormatter()
           outputFormatter.dateFormat = "MMMM yyyy"
           return outputFormatter.string(from: date)
       }
       return ""
    }
    
    func ordinalSuffix(for number: Int) -> String {
        let ones = number % 10
        let tens = (number / 10) % 10
        if tens == 1 { return "th" }
        switch ones {
        case 1: return "st"
        case 2: return "nd"
        case 3: return "rd"
        default: return "th"
        }
    }
}

// CategoryHeaderView removed

struct NominationShowcaseCard: View {
    let nomination: AwardNomination
    let categoryName: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Poster Container
            // We use a Color.clear to force the aspect ratio layout strictly, 
            // then overlay the image. This prevents layout jumps or incorrect sizing.
            ZStack {
                Color.clear
                    .aspectRatio(2/3, contentMode: .fit)
                
                if let posterUrl = nomination.movieData?.posterUrl, let url = URL(string: posterUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .empty:
                            Rectangle()
                                .fill(Color(hex: "2D2D3A"))
                                .overlay(ProgressView().tint(.white))
                        case .failure:
                            Rectangle()
                                .fill(Color(hex: "2D2D3A"))
                                .overlay(
                                    Image(systemName: "film")
                                        .font(.largeTitle)
                                        .foregroundColor(.white.opacity(0.2))
                                )
                        @unknown default:
                            Rectangle().fill(Color(hex: "2D2D3A"))
                        }
                    }
                    .layoutPriority(-1) // Ensure image doesn't expand parent, but fills it
                } else {
                    Rectangle()
                        .fill(Color(hex: "2D2D3A"))
                        .overlay(
                            Image(systemName: "film")
                                .font(.largeTitle)
                                .foregroundColor(.white.opacity(0.2))
                        )
                }
                
                // Winner Badge
                if nomination.isWinner {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "trophy.circle.fill")
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(Color.white, Color(hex: "FFD700"))
                                .font(.system(size: 20))
                                .background(Circle().fill(Color.black.opacity(0.5)))
                        }
                        Spacer()
                    }
                    .padding(4)
                }
            }
            .background(Color(hex: "2D2D3A")) // Fallback background
            .cornerRadius(8)
            .clipped() // Clip any overflow from scaledToFill
            
            // Info
            VStack(alignment: .leading, spacing: 2) {
                if let categoryName = categoryName {
                    Text(categoryName.uppercased())
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundColor(Color(hex: "E91E63"))
                        .lineLimit(1)
                }
                
                Text(nomination.nomineeName)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                if let movieTitle = nomination.movieData?.title {
                    Text(movieTitle)
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

struct StatusBadge: View {
    let status: EventStatus
    
    var body: some View {
        Text(status.rawValue.uppercased())
            .font(.caption)
            .fontWeight(.bold)
            .foregroundColor(statusColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.2))
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(statusColor.opacity(0.5), lineWidth: 1)
            )
    }
    
    private var statusColor: Color {
        switch status {
        case .upcoming: return Color(hex: "4CAF50")
        case .ongoing: return Color(hex: "2196F3")
        case .finished: return Color(hex: "9E9E9E")
        }
    }
}
