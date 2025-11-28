import Foundation
import SwiftUI

class FollowedActorsManager {
    static let shared = FollowedActorsManager()
    private let userDefaults = UserDefaults.standard
    private let key = "followed_actors"
    
    private init() {}
    
    func saveFollowedActor(_ actorDetails: ActorDetails) {
        var followedActors = getFollowedActors()
        if !followedActors.contains(where: { $0.id == actorDetails.id }) {
            followedActors.append(actorDetails)
            saveFollowedActors(followedActors)
        }
    }
    
    func removeFollowedActor(actorId: Int) {
        var followedActors = getFollowedActors()
        followedActors.removeAll { $0.id == actorId }
        saveFollowedActors(followedActors)
    }
    
    func isActorFollowed(actorId: Int) -> Bool {
        return getFollowedActors().contains { $0.id == actorId }
    }
    
    func getFollowedActors() -> [ActorDetails] {
        guard let data = userDefaults.data(forKey: key),
              let actors = try? JSONDecoder().decode([ActorDetails].self, from: data) else {
            return []
        }
        return actors
    }
    
    private func saveFollowedActors(_ actors: [ActorDetails]) {
        if let data = try? JSONEncoder().encode(actors) {
            userDefaults.set(data, forKey: key)
        }
    }
    
    func clearAllFollowedActors() {
        userDefaults.removeObject(forKey: key)
    }
}

