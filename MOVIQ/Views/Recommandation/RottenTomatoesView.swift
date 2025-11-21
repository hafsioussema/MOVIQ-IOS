import SwiftUI

struct RottenTomatoesView: View {
    let rottenTomatoesData: RottenTomatoesData
    @State private var selectedReviewIndex: Int? = nil
    @State private var showAllReviews = false
    
    var isCriticsConsensusFresh: Bool {
        rottenTomatoesData.rottenTomatoesScore >= 60
    }
    
    var isAudienceFresh: Bool {
        rottenTomatoesData.audienceScore >= 60
    }
    
    var displayedReviews: [RottenTomatoesReview] {
        showAllReviews ? rottenTomatoesData.reviews : Array(rottenTomatoesData.reviews.prefix(3))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // ===== PREMIUM HEADER WITH LOGO =====
            HStack(spacing: 12) {
                // Rotten Tomatoes Logo Placeholder
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color(red: 0.95, green: 0.14, blue: 0.11), Color(red: 0.80, green: 0.10, blue: 0.08)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    VStack(spacing: 2) {
                        Text("RT")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Text("CRITIC")
                            .font(.system(size: 6, weight: .bold))
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                .frame(width: 40, height: 40)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rotten Tomatoes")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Text("Movie Critics & Audience Scores")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                Spacer()
            }
            .padding(16)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.12, green: 0.12, blue: 0.12), Color(red: 0.08, green: 0.08, blue: 0.08)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            
            // ===== SCORE SECTION =====
            VStack(spacing: 16) {
                // Score Cards
                HStack(spacing: 12) {
                    // Critics Tomatometer
                    ScoreCard(
                        score: rottenTomatoesData.rottenTomatoesScore,
                        label: "Critics",
                        subtitle: "Tomatometer",
                        isFresh: isCriticsConsensusFresh,
                        emoji: "🍅"
                    )
                    
                    // Audience Score
                    ScoreCard(
                        score: rottenTomatoesData.audienceScore,
                        label: "Audience",
                        subtitle: "Popcornmeter",
                        isFresh: isAudienceFresh,
                        emoji: "🍿"
                    )
                    
                    Spacer()
                }
                
                // Consensus Box
                if let consensus = rottenTomatoesData.consensus, !consensus.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Text("CRITICS CONSENSUS")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white.opacity(0.6))
                                .tracking(0.5)
                            Spacer()
                        }
                        
                        Text(cleanConsensusText(consensus))
                            .font(.system(size: 14, weight: .regular, design: .default))
                            .foregroundColor(.white)
                            .lineLimit(4)
                            .tracking(0.3)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.05))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                    )
                }
            }
            .padding(16)
            .background(Color(red: 0.15, green: 0.15, blue: 0.15))
            
            // ===== REVIEWS SECTION =====
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("TOP REVIEWS")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white.opacity(0.6))
                            .tracking(0.5)
                        HStack(spacing: 4) {
                            Text("\(rottenTomatoesData.reviews.count)")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                            Text("Critics Reviewed")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    Spacer()
                }
                
                // Reviews List
                if !rottenTomatoesData.reviews.isEmpty {
                    VStack(spacing: 10) {
                        ForEach(Array(displayedReviews.enumerated()), id: \.offset) { index, review in
                            ReviewCardPremium(
                                review: review,
                                isExpanded: selectedReviewIndex == index
                            )
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    selectedReviewIndex = selectedReviewIndex == index ? nil : index
                                }
                            }
                        }
                    }
                    
                    // Show More Button
                    if rottenTomatoesData.reviews.count > 3 && !showAllReviews {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showAllReviews = true
                            }
                        }) {
                            HStack {
                                Spacer()
                                Text("Voir tous les avis (\(rottenTomatoesData.reviews.count))")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(red: 0.95, green: 0.14, blue: 0.11))
                                Spacer()
                            }
                            .padding(12)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(8)
                        }
                    }
                    
                    if showAllReviews && rottenTomatoesData.reviews.count > 3 {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showAllReviews = false
                                selectedReviewIndex = nil
                            }
                        }) {
                            HStack {
                                Spacer()
                                Text("Masquer les avis")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.6))
                                Spacer()
                            }
                            .padding(12)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(8)
                        }
                    }
                } else {
                    HStack {
                        Image(systemName: "exclamationmark.circle")
                            .foregroundColor(.white.opacity(0.5))
                        Text("Aucune critique disponible")
                            .foregroundColor(.white.opacity(0.6))
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.02))
                    .cornerRadius(8)
                }
            }
            .padding(16)
            .background(Color(red: 0.10, green: 0.10, blue: 0.10))
            
            // ===== CTA BUTTON =====
            if let url = URL(string: rottenTomatoesData.url) {
                Link(destination: url) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.right.circle.fill")
                            .font(.system(size: 18))
                        Text("Voir sur Rotten Tomatoes")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color(red: 0.95, green: 0.14, blue: 0.11), Color(red: 0.75, green: 0.10, blue: 0.08)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(10)
                }
                .padding(16)
                .background(Color(red: 0.08, green: 0.08, blue: 0.08))
            }
        }
        .background(Color.black)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
    
    private func cleanConsensusText(_ text: String) -> String {
        return text
            .replacingOccurrences(of: "Critics Consensus\n", with: "")
            .replacingOccurrences(of: "Read Critics Reviews", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Score Card Component
struct ScoreCard: View {
    let score: Int
    let label: String
    let subtitle: String
    let isFresh: Bool
    let emoji: String
    
    var scoreColor: Color {
        if score >= 75 {
            return Color(red: 1.0, green: 0.3, blue: 0.0) // Orange-red (Fresh)
        } else if score >= 60 {
            return Color(red: 0.95, green: 0.5, blue: 0.0) // Orange
        } else {
            return Color(red: 0.3, green: 0.3, blue: 0.3) // Gray (Rotten)
        }
    }
    
    var statusEmoji: String {
        if score >= 60 {
            return "🍅" // Fresh tomato
        } else {
            return "🍎" // Rotten (using different emoji for contrast)
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // Score Circle with Progress Ring
            ZStack {
                // Background circle
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 80, height: 80)
                
                // Progress ring
                Circle()
                    .trim(from: 0, to: CGFloat(score) / 100.0)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [scoreColor, scoreColor.opacity(0.6)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(-90))
                
                // Emoji + Score
                VStack(spacing: 2) {
                    Text(statusEmoji)
                        .font(.system(size: 24))
                    Text("\(score)%")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
            VStack(spacing: 2) {
                Text(label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.03))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(scoreColor.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Premium Review Card
struct ReviewCardPremium: View {
    let review: RottenTomatoesReview
    let isExpanded: Bool
    
    var isFresh: Bool {
        review.isFresh ?? true
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header with Fresh/Rotten Badge
            HStack(spacing: 10) {
                // Fresh/Rotten Badge
                HStack(spacing: 6) {
                    Text(isFresh ? "🍅" : "🍎")
                        .font(.system(size: 14))
                    Text(isFresh ? "Fresh" : "Rotten")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(isFresh ? Color(red: 1.0, green: 0.3, blue: 0.0) : Color(red: 0.6, green: 0.6, blue: 0.6))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.08))
                .cornerRadius(6)
                
                Spacer()
                
                // Rating Stars
                if !review.rating.isEmpty {
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { index in
                            Text(review.rating.contains("★") ? "★" : (index < 4 ? "★" : "☆"))
                                .font(.system(size: 12))
                                .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.0))
                        }
                    }
                }
            }
            
            // Critic Name and Source
            VStack(alignment: .leading, spacing: 4) {
                Text(review.criticName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    Image(systemName: "newspaper")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white.opacity(0.5))
                    Text(review.criticSource)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.6))
                }
                .lineLimit(1)
            }
            
            // Review Text
            Text(review.reviewText)
                .font(.system(size: 13, weight: .regular, design: .default))
                .foregroundColor(.white.opacity(0.85))
                .lineLimit(isExpanded ? nil : 3)
                .truncationMode(.tail)
            
            // Expand indicator
            if !isExpanded && !review.reviewText.isEmpty {
                HStack {
                    Text("Appuyez pour voir plus")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(isExpanded ? 0.08 : 0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white.opacity(isExpanded ? 0.12 : 0.06), lineWidth: 1)
                )
        )
        .animation(.easeInOut(duration: 0.25), value: isExpanded)
    }
}

#Preview {
    let sampleReviews = [
        RottenTomatoesReview(
            criticName: "Roger Ebert",
            criticSource: "Chicago Sun-Times",
            rating: "★★★★",
            reviewText: "An absolutely stunning masterpiece of cinema that will leave audiences breathless.",
            url: "https://example.com",
            date: "2024-01-15",
            isFresh: true
        ),
        RottenTomatoesReview(
            criticName: "Peter Travers",
            criticSource: "Rolling Stone",
            rating: "★★★½",
            reviewText: "A solid film with great performances and beautiful cinematography.",
            url: "https://example.com",
            date: "2024-01-14",
            isFresh: true
        )
    ]
    
    let sampleData = RottenTomatoesData(
        rottenTomatoesScore: 85,
        audienceScore: 78,
        reviews: sampleReviews,
        url: "https://www.rottentomatoes.com",
        consensus: "A brilliant exploration of human nature with outstanding performances.",
        totalReviewsCount: 250
    )
    
    return RottenTomatoesView(rottenTomatoesData: sampleData)
}

