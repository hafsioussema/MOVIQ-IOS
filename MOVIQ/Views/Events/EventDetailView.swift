import SwiftUI

struct EventDetailView: View {
    let eventId: String
    @StateObject private var viewModel = EventsViewModel()
    @State private var selectedCategoryId: String?
    @State private var showLeaderboard = false
    
    var body: some View {
        ZStack {
            // 🎥 Video Background
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            // 🌑 Dark Overlay
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            contentView
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showLeaderboard = true }) {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.white)
                }
            }
        }
        .sheet(isPresented: $showLeaderboard) {
            EventLeaderboardView(eventId: eventId)
        }
        .onAppear {
            viewModel.loadEventDetails(eventId: eventId)
            Task {
                await viewModel.loadUserPredictions(eventId: eventId)
            }
            viewModel.loadUserParticipation(eventId: eventId)
        }
        .alert(item: Binding<AlertError?>(
            get: { viewModel.errorMessage.map { AlertError(message: $0) } },
            set: { _ in viewModel.errorMessage = nil }
        )) { error in
            Alert(title: Text("Error"), message: Text(error.message), dismissButton: .default(Text("OK")))
        }
    }
    
    struct AlertError: Identifiable {
        let id = UUID()
        let message: String
    }
    
    @ViewBuilder
    private var contentView: some View {
        if viewModel.isLoadingDetails {
            ProgressView()
                .tint(.white)
        } else if let errorMessage = viewModel.errorMessage {
            VStack {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundColor(.yellow)
                Text(errorMessage)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding()
                Button("Retry") {
                    viewModel.loadEventDetails(eventId: eventId)
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
        } else if let eventDetails = viewModel.eventDetails {
            ScrollView {
                VStack(spacing: 24) {
                    EventHeaderView(event: eventDetails.event)
                    
                    if let participation = viewModel.userParticipation {
                        UserStatsCard(participation: participation)
                    }
                    
                    VStack(spacing: 16) {
                        ForEach(eventDetails.categories) { categoryWithNominations in
                             CategorySectionView(
                                category: categoryWithNominations.category,
                                nominations: categoryWithNominations.nominations,
                                userPrediction: userPrediction(for: categoryWithNominations.category.id),
                                isExpanded: selectedCategoryId == categoryWithNominations.category.id,
                                onExpandToggle: {
                                    withAnimation {
                                        toggleCategory(categoryId: categoryWithNominations.category.id)
                                    }
                                },
                                onPredictionClick: { nominationId in
                                    makePrediction(
                                        categoryId: categoryWithNominations.category.id,
                                        nominationId: nominationId
                                    )
                                },
                                isMakingPrediction: viewModel.isMakingPrediction
                            )
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 50)
                }
            }
            .scrollIndicators(.hidden)
        }
    }
    
    private func userPrediction(for categoryId: String) -> Prediction? {
        viewModel.userPredictions?.predictions.first { $0.categoryId == categoryId }
    }
    
    private func toggleCategory(categoryId: String) {
        selectedCategoryId = selectedCategoryId == categoryId ? nil : categoryId
    }
    
    private func makePrediction(categoryId: String, nominationId: String) {
        viewModel.makePrediction(
            eventId: eventId,
            categoryId: categoryId,
            nominationId: nominationId
        )
    }
}

struct EventHeaderView: View {
    let event: Event
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // 🖼️ Immersive Banner
            if let bannerUrl = event.bannerUrl, let url = URL(string: bannerUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color(hex: "2D2D3A"))
                        .overlay(Image(systemName: "movie").foregroundColor(.gray))
                }
                .frame(height: 220) // Reduced height further
                .clipped()
                .overlay(
                    Rectangle()
                        .fill(  // Add top gradient for status bar readability
                            LinearGradient(
                                colors: [.black.opacity(0.6), .clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                )
            } else {
                Rectangle()
                    .fill(Color(hex: "2D2D3A"))
                    .frame(height: 220)
            }
            
            // 🌑 Gradient Overlay
            LinearGradient(
                colors: [
                    .clear,
                    Color(hex: "14141F").opacity(0.4),
                    Color(hex: "14141F").opacity(0.95),
                    Color(hex: "14141F")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // 📝 Content
            VStack(alignment: .leading, spacing: 8) {
                if let status = event.status {
                    StatusBadge(status: status)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(event.name)
                        .font(.system(size: 28, weight: .black))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 4)
                    
                    Text("\(event.edition)\(ordinalSuffix(for: event.edition)) Edition")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Text(event.description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(3)
            }
            .padding(24)
        }
        .frame(height: 220)
        // Clip bottom corners
        .clipShape(CustomCorner(radius: 32, corners: [.bottomLeft, .bottomRight]))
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

struct UserStatsCard: View {
    let participation: UserEventParticipation
    
    var body: some View {
        ZStack {
            // Gradient Background
            LinearGradient(
                colors: [Color(hex: "9C27B0"), Color(hex: "E91E63")],
                startPoint: .leading,
                endPoint: .trailing
            )
            
            HStack {
                StatItem(label: "POINTS", value: "\(participation.totalPoints)", icon: "star.fill", iconColor: Color(hex: "FFD700"))
                
                Divider()
                    .frame(height: 40)
                    .background(Color.white.opacity(0.3))
                
                StatItem(label: "PREDICTION", value: "\(participation.correctPredictions)/\(participation.totalPredictions)", icon: "brain.head.profile", iconColor: .white)
                
                Divider()
                    .frame(height: 40)
                    .background(Color.white.opacity(0.3))
                
                StatItem(label: "RANK", value: "#\(participation.rank)", icon: "trophy.fill", iconColor: .white)
            }
            .padding(20)
        }
        .cornerRadius(20)
        .padding(.horizontal, 16)
        .shadow(radius: 8)
    }
}

struct StatItem: View {
    let label: String
    let value: String
    let icon: String
    let iconColor: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(iconColor)
            
            Text(value)
                .font(.system(size: 20, weight: .black))
                .foregroundColor(.white)
            
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .tracking(1)
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
    }
}

struct CategorySectionView: View {
    let category: AwardCategory
    let nominations: [AwardNomination]
    let userPrediction: Prediction?
    let isExpanded: Bool
    let onExpandToggle: () -> Void
    let onPredictionClick: (String) -> Void
    let isMakingPrediction: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: onExpandToggle) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(category.name)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack {
                            Text("\(category.pointsValue) pts")
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(hex: "FFD700").opacity(0.15))
                                .cornerRadius(6)
                                .foregroundColor(Color(hex: "FFD700"))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(Color(hex: "FFD700").opacity(0.3), lineWidth: 1)
                                )
                            
                            if let prediction = userPrediction {
                                Text(prediction.isCorrect == true ? "✅ Correct" : "🗳️ Voted")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(prediction.isCorrect == true ? Colors.green : Color(hex: "E91E63"))
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.white.opacity(0.7))
                        .padding(8)
                        .background(Color.white.opacity(0.05))
                        .clipShape(Circle())
                }
                .padding()
                .background(isExpanded ? Color(hex: "2D2D3A").opacity(0.8) : Color.clear)
                .cornerRadius(12)
            }
            .buttonStyle(PlainButtonStyle())
            
            if isExpanded {
                VStack(spacing: 12) {
                    ForEach(nominations) { nomination in
                        NominationCardView(
                            nomination: nomination,
                            isSelected: userPrediction?.nominationId == nomination.id,
                            isWinner: nomination.isWinner,
                            onClick: {
                                onPredictionClick(nomination.id)
                            },
                            isMakingPrediction: isMakingPrediction
                        )
                    }
                }
                .padding(.top, 8)
                .padding(.horizontal, 8)
                
                Divider()
                    .background(Color.white.opacity(0.1))
                    .padding(.top, 16)
            } else {
                 Divider()
                    .background(Color.white.opacity(0.1))
            }
        }
    }
}

struct NominationCardView: View {
    let nomination: AwardNomination
    let isSelected: Bool
    let isWinner: Bool
    let onClick: () -> Void
    let isMakingPrediction: Bool
    
    var body: some View {
        Button(action: onClick) {
            HStack(alignment: .center, spacing: 16) {
                // 🖼️ Poster
                if let posterUrl = nomination.movieData?.posterUrl, let url = URL(string: posterUrl) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle().fill(Color(hex: "1E1E2C"))
                    }
                    .frame(width: 70, height: 105)
                    .cornerRadius(10)
                } else {
                    Rectangle()
                        .fill(Color(hex: "1E1E2C"))
                        .frame(width: 70, height: 105)
                        .cornerRadius(10)
                        .overlay(Image(systemName: "movie").foregroundColor(.white.opacity(0.1)))
                }
                
                // 📝 Info
                VStack(alignment: .leading, spacing: 8) {
                    Text(nomination.nomineeName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    if let movieTitle = nomination.movieData?.title {
                        Text(movieTitle)
                            .font(.system(size: 14))
                            .italic()
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(1)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.caption2)
                        Text("\(nomination.predictionCount) votes")
                            .font(.caption)
                    }
                    .foregroundColor(.gray)
                }
                
                Spacer()
                
                // 🏆 Icons
                VStack {
                    if isWinner {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: "FFD700"))
                        Text("WINNER")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color(hex: "FFD700"))
                    } else if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(Color(hex: "E91E63"))
                    } else {
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                            .frame(width: 24, height: 24)
                    }
                }
            }
            .padding(12)
            .background(
                Group {
                    if isWinner {
                        Color(hex: "2C2C1E").opacity(0.9)
                    } else if isSelected {
                        Color(hex: "2C1E26").opacity(0.9)
                    } else {
                        Color(hex: "252535").opacity(0.8)
                    }
                }
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isWinner ? Color(hex: "FFD700") : (isSelected ? Color(hex: "E91E63") : Color.white.opacity(0.1)),
                        lineWidth: isWinner || isSelected ? 2 : 1
                    )
            )
            .shadow(color: .black.opacity(0.2), radius: 4)
        }
        .disabled(isMakingPrediction)
        .buttonStyle(ScaleButtonStyle())
    }
}

// Helper struct for arbitrary corner rounding
struct CustomCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}



struct StatusBadge: View {
    let status: EventStatus
    
    var body: some View {
        Text(status.rawValue.capitalized)
            .font(.system(size: 12, weight: .bold))
            .tracking(1)
            .foregroundColor(statusColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(statusColor.opacity(0.2))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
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

// Basic Colors extension stub if not exists, though standard Colors struct likely exists.
// Using explicit Hex helps matching Android. assuming accessible extension.
// If Colors struct exists, use it?
struct Colors {
    static let green = Color(hex: "4CAF50")
    static let blue = Color(hex: "2196F3")
    // ...
}

