import SwiftUI

struct EventDetailView: View {
    let eventId: String
    @StateObject private var viewModel = EventsViewModel()
    @State private var selectedCategoryId: String?
    @State private var showLeaderboard = false
    
    var body: some View {
        contentView
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showLeaderboard = true }) {
                        Image(systemName: "trophy.fill")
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
    }
    
    private var navigationTitle: String {
        viewModel.eventDetails?.event.name ?? "Details"
    }
    
    @ViewBuilder
    private var contentView: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if viewModel.isLoadingDetails {
                ProgressView()
            } else if let eventDetails = viewModel.eventDetails {
                eventContent(eventDetails: eventDetails)
            }
        }
    }
    
    @ViewBuilder
    private func eventContent(eventDetails: EventDetails) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                EventHeaderView(event: eventDetails.event)
                
                if let participation = viewModel.userParticipation {
                    UserStatsCard(participation: participation)
                }
                
                categoriesList(categories: eventDetails.categories)
            }
            .padding()
        }
    }
    
    @ViewBuilder
    private func categoriesList(categories: [CategoryWithNominations]) -> some View {
        ForEach(categories) { categoryWithNominations in
            categorySection(categoryWithNominations: categoryWithNominations)
        }
    }
    
    private func categorySection(categoryWithNominations: CategoryWithNominations) -> some View {
        CategorySectionView(
            category: categoryWithNominations.category,
            nominations: categoryWithNominations.nominations,
            userPrediction: userPrediction(for: categoryWithNominations.category.id),
            isExpanded: selectedCategoryId == categoryWithNominations.category.id,
            onExpandToggle: {
                toggleCategory(categoryId: categoryWithNominations.category.id)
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
        VStack(alignment: .leading, spacing: 16) {
            if let bannerUrl = event.bannerUrl, let url = URL(string: bannerUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(height: 200)
                .cornerRadius(16)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.name)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("\(event.type.rawValue) - \(event.edition)ème édition")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                if let status = event.status {
                    StatusBadge(status: status)
                }
            }
            
            Text(event.description)
                .font(.system(size: 16))
                .foregroundColor(.gray)
            
            if let history = event.history {
                Text(history)
                    .font(.system(size: 14))
                    .foregroundColor(.gray.opacity(0.8))
            }
            
            if let officialLink = event.officialLink, let url = URL(string: officialLink) {
                Link(destination: url) {
                    HStack {
                        Image(systemName: "link")
                        Text("Lien officiel")
                    }
                    .font(.system(size: 14))
                    .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
}

struct UserStatsCard: View {
    let participation: UserEventParticipation
    
    var body: some View {
        HStack(spacing: 0) {
            DetailStatItem(label: "Points", value: "\(participation.totalPoints)", icon: "star.fill")
            Divider()
            DetailStatItem(label: "Predictions", value: "\(participation.correctPredictions)/\(participation.totalPredictions)", icon: "checkmark.circle.fill")
            Divider()
            DetailStatItem(label: "Ranking", value: "#\(participation.rank)", icon: "trophy.fill")
        }
        .padding()
        .background(Color.blue.opacity(0.2))
        .cornerRadius(16)
    }
}

struct DetailStatItem: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.blue)
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.gray)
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
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onExpandToggle) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(category.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("\(category.pointsValue) points")
                            .font(.system(size: 14))
                            .foregroundColor(.blue)
                        
                        if let prediction = userPrediction {
                            Text("Your prediction: \(prediction.nomineeName ?? "")")
                                .font(.system(size: 12))
                                .foregroundColor(prediction.isCorrect == true ? .green : .gray)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.gray)
                }
                .padding()
            }
            
            if isExpanded {
                Divider()
                
                VStack(spacing: 8) {
                    ForEach(nominations) { nomination in
                        NominationCardView(
                            nomination: nomination,
                            isSelected: userPrediction?.nominationId == nomination.id,
                            isWinner: nomination.isWinner,
                            onClick: {
                                if !isMakingPrediction {
                                    onPredictionClick(nomination.id)
                                }
                            },
                            isMakingPrediction: isMakingPrediction
                        )
                    }
                }
                .padding()
            }
        }
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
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
            HStack(spacing: 12) {
                if let posterUrl = nomination.movieData?.posterUrl, let url = URL(string: posterUrl) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                    }
                    .frame(width: 50, height: 50)
                    .cornerRadius(8)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(nomination.nomineeName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    
                    if let movieTitle = nomination.movieData?.title {
                        Text(movieTitle)
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                HStack(spacing: 8) {
                    if isWinner {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.yellow)
                    }
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.blue)
                    }
                    Text("\(nomination.predictionCount)")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(
                Group {
                    if isWinner {
                        Color.yellow.opacity(0.2)
                    } else if isSelected {
                        Color.blue.opacity(0.2)
                    } else {
                        Color.gray.opacity(0.1)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isWinner ? Color.yellow : (isSelected ? Color.blue : Color.clear),
                        lineWidth: isWinner || isSelected ? 2 : 0
                    )
            )
            .cornerRadius(12)
        }
        .disabled(isMakingPrediction)
    }
}

struct StatusBadge: View {
    let status: EventStatus
    
    var body: some View {
        Text(status.rawValue.capitalized)
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(statusColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(statusColor.opacity(0.2))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(statusColor.opacity(0.5), lineWidth: 1)
            )
    }
    
    private var statusColor: Color {
        switch status {
        case .upcoming:
            return Color.green
        case .ongoing:
            return Color.blue
        case .finished:
            return Color.gray
        }
    }
}

