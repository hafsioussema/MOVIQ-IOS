import SwiftUI

struct FollowedActorsView: View {
    @State private var followedActors: [ActorDetails] = []
    @State private var selectedActor: CastMember?
    @State private var showActorDetail = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if followedActors.isEmpty {
                    // Empty State
                    VStack(spacing: 16) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 64))
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("No Followed Actors")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("Start following actors to see them here")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                } else {
                    // Rumors Button - Navigate to unified view with rumors tab
                    NavigationLink(destination: FollowedActorsAndRumorsView(initialTab: .rumors)) {
                        HStack {
                            Image(systemName: "newspaper.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color(hex: "4DABF7"))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Actor Rumors & News")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Latest updates from your followed actors")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "4DABF7"))
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    Color(hex: "4DABF7").opacity(0.2)
                                )
                        )
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Actors List
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(followedActors) { actor in
                                FollowedActorCard(
                                    actor: actor,
                                    onActorClick: {
                                        // Convert ActorDetails to CastMember for navigation
                                        selectedActor = CastMember(
                                            id: actor.id,
                                            name: actor.name,
                                            character: "",
                                            profilePath: actor.profilePath
                                        )
                                        showActorDetail = true
                                    },
                                    onUnfollow: {
                                        FollowedActorsManager.shared.removeFollowedActor(actorId: actor.id)
                                        loadFollowedActors()
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Followed Actors")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: FollowedActorsAndRumorsView(initialTab: .rumors)) {
                        Image(systemName: "newspaper.fill")
                            .foregroundColor(Color(hex: "4DABF7"))
                    }
                }
            }
            .onAppear {
                loadFollowedActors()
            }
            .navigationDestination(isPresented: $showActorDetail) {
                if let actor = selectedActor {
                    ActorDetailView(actor: actor)
                }
            }
        }
    }
    
    private func loadFollowedActors() {
        followedActors = FollowedActorsManager.shared.getFollowedActors()
    }
}

struct FollowedActorCard: View {
    let actor: ActorDetails
    let onActorClick: () -> Void
    let onUnfollow: () -> Void
    
    var body: some View {
        Button(action: onActorClick) {
            HStack(spacing: 16) {
                // Profile Image
                if let profileUrl = actor.profileUrl, let url = URL(string: profileUrl) {
                    AsyncImage(url: url) { phase in
                        if case .success(let image) = phase {
                            image
                                .resizable()
                                .scaledToFill()
                        } else {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .overlay(
                                    Text(actor.name.prefix(2).uppercased())
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                )
                        }
                    }
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Text(actor.name.prefix(2).uppercased())
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        )
                }
                
                // Actor Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(actor.name)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    if let department = actor.knownForDepartment, !department.isEmpty {
                        Text(department)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    HStack(spacing: 12) {
                        // Movies count
                        HStack(spacing: 4) {
                            Image(systemName: "film")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.7))
                            Text("\(actor.totalMovies) movies")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        // Rating
                        if actor.averageRating != "0.0" {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.yellow)
                                Text(actor.averageRating)
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Unfollow Button
                Button(action: onUnfollow) {
                    Image(systemName: "person.badge.minus")
                        .font(.system(size: 20))
                        .foregroundColor(.red)
                        .frame(width: 40, height: 40)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    FollowedActorsView()
}

