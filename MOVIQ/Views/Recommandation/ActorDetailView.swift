import SwiftUI

struct ActorDetailView: View {
    let actor: CastMember
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = false
    @State private var actorDetails: ActorDetails?
    @State private var errorMessage: String?
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Background
            Color.black
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header with profile image
                    headerSection
                    
                    // Content
                    VStack(alignment: .leading, spacing: 20) {
                        // Name and character
                        nameSection
                        
                        // Biography/Description
                        if let biography = actorDetails?.biography, !biography.isEmpty {
                            biographySection(biography)
                        } else {
                            descriptionSection
                        }
                        
                        // Additional Info
                        if let details = actorDetails {
                            additionalInfoSection(details)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
            .ignoresSafeArea(.all, edges: .top)
            
            // Back button - positioned at top
            VStack {
                backButton
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            loadActorDetails()
        }
    }
    
    // MARK: - UI Components
    
    private var backButton: some View {
        Button(action: { dismiss() }) {
            Image(systemName: "chevron.left")
                .font(.title2)
                .foregroundColor(.white)
                .padding(10)
                .background(Circle().fill(Color.black.opacity(0.6)))
        }
        .padding(.leading, 20)
        .padding(.top, 50)
    }
    
    private var headerSection: some View {
        VStack(spacing: 20) {
            // Profile Image
            if let profileUrl = actor.profileUrl, let url = URL(string: profileUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 200, height: 200)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 3)
                            )
                            .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)
                    case .empty:
                        Circle()
                            .fill(Color(hex: actor.backgroundColor))
                            .frame(width: 200, height: 200)
                            .overlay(
                                Text(actor.initials)
                                    .font(.system(size: 60, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 3)
                            )
                            .overlay(
                                ProgressView()
                                    .tint(.white)
                            )
                    default:
                        Circle()
                            .fill(Color(hex: actor.backgroundColor))
                            .frame(width: 200, height: 200)
                            .overlay(
                                Text(actor.initials)
                                    .font(.system(size: 60, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 3)
                            )
                    }
                }
            } else {
                Circle()
                    .fill(Color(hex: actor.backgroundColor))
                    .frame(width: 200, height: 200)
                    .overlay(
                        Text(actor.initials)
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(.white)
                    )
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 3)
                    )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 100)
        .padding(.bottom, 30)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: actor.backgroundColor).opacity(0.3),
                    .black
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(actor.name)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Text("as \(actor.character)")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
        }
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("\(actor.name) plays the role of \(actor.character) in this movie. More information about this actor will be available soon.")
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(6)
        }
        .padding(.top, 10)
    }
    
    private func biographySection(_ biography: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Biography")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text(biography)
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(6)
        }
        .padding(.top, 10)
    }
    
    private func additionalInfoSection(_ details: ActorDetails) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Additional Information")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            if let birthday = details.birthday {
                InfoRow(icon: "calendar", title: "Birthday", value: formatDate(birthday))
            }
            
            if let placeOfBirth = details.placeOfBirth, !placeOfBirth.isEmpty {
                InfoRow(icon: "mappin.circle", title: "Place of Birth", value: placeOfBirth)
            }
            
            if let knownForDepartment = details.knownForDepartment, !knownForDepartment.isEmpty {
                InfoRow(icon: "film", title: "Known For", value: knownForDepartment)
            }
        }
        .padding(.top, 10)
    }
    
    // MARK: - Helper Methods
    
    private func loadActorDetails() {
        isLoading = true
        errorMessage = nil
        
        // For now, we'll use a placeholder. In the future, you can add an API call
        // to fetch full actor details from TMDB or your backend
        Task {
            // Simulate loading
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            // You can add an API call here to fetch actor details
            // For example: actorDetails = try await recommendationService.getActorDetails(actorId: actor.id)
            
            isLoading = false
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        if let date = formatter.date(from: dateString) {
            formatter.dateFormat = "MMMM d, yyyy"
            return formatter.string(from: date)
        }
        
        return dateString
    }
}

// MARK: - Supporting Views

struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(.white.opacity(0.7))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Actor Details Model

struct ActorDetails: Codable {
    let id: Int
    let name: String
    let biography: String?
    let birthday: String?
    let placeOfBirth: String?
    let knownForDepartment: String?
    let profilePath: String?
    
    enum CodingKeys: String, CodingKey {
        case id, name, biography, birthday
        case placeOfBirth = "place_of_birth"
        case knownForDepartment = "known_for_department"
        case profilePath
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

