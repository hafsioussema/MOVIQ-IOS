import Foundation
import SwiftUI

class FollowedActorsManager {
    static let shared = FollowedActorsManager()
    private let userDefaults = UserDefaults.standard
    private let key = "followed_actors"
    private let lastSyncKey = "last_sync"
    private let baseURL = AppConfig.baseURL
    
    private init() {}
    
    /**
     * Save actor locally and sync with backend
     */
    func saveFollowedActor(_ actorDetails: ActorDetails) {
        var followedActors = getFollowedActors()
        if !followedActors.contains(where: { $0.id == actorDetails.id }) {
            followedActors.append(actorDetails)
            saveFollowedActors(followedActors)
            
            // Sync with backend in background
            Task {
                await syncActorToBackend(actorDetails)
            }
        }
    }
    
    /**
     * Remove actor locally and sync with backend
     */
    func removeFollowedActor(actorId: Int) {
        var followedActors = getFollowedActors()
        followedActors.removeAll { $0.id == actorId }
        saveFollowedActors(followedActors)
        
        // Sync with backend in background
        Task {
            await removeActorFromBackend(actorId: actorId)
        }
    }
    
    func isActorFollowed(actorId: Int) -> Bool {
        return getFollowedActors().contains { $0.id == actorId }
    }
    
    /**
     * Get followed actors from local storage
     */
    func getFollowedActors() -> [ActorDetails] {
        guard let data = userDefaults.data(forKey: key),
              let actors = try? JSONDecoder().decode([ActorDetails].self, from: data) else {
            return []
        }
        return actors
    }
    
    /**
     * Sync followed actors from backend (call on app start or when needed)
     * Uses server data as source of truth
     */
    func syncFromBackend() async -> [ActorDetails] {
        do {
            print("🔄 Syncing followed actors from backend...")
            let serverActors: [ActorDetails] = try await APIService.shared.makeRequest(
                endpoint: "/api/recommendations/followed-actors",
                method: "GET"
            )
            
            print("✅ Received \(serverActors.count) actors from backend")
            
            // Server is the source of truth - use ONLY server data
            // First, sync any local-only actors to server
            let localActors = getFollowedActors()
            print("💾 Local cache has \(localActors.count) actors")
            
            let serverActorIds = Set(serverActors.map { $0.id })
            let localOnlyActors = localActors.filter { !serverActorIds.contains($0.id) }
            
            if !localOnlyActors.isEmpty {
                print("📤 Syncing \(localOnlyActors.count) local-only actors to server...")
                for actor in localOnlyActors {
                    do {
                        await syncActorToBackend(actor)
                        print("✅ Synced actor \(actor.id) (\(actor.name)) to server")
                    } catch {
                        print("⚠️ Failed to sync actor \(actor.id) to server: \(error)")
                    }
                }
                // Re-fetch from server after syncing local actors
                let updatedServerActors: [ActorDetails] = try await APIService.shared.makeRequest(
                    endpoint: "/api/recommendations/followed-actors",
                    method: "GET"
                )
                print("✅ Re-fetched \(updatedServerActors.count) actors from server after sync")
                updatedServerActors.forEach { actor in
                    print("  ✨ Server actor: \(actor.name) (ID: \(actor.id))")
                }
                // Use updated server data as source of truth
                saveFollowedActors(updatedServerActors)
                userDefaults.set(Date().timeIntervalSince1970, forKey: lastSyncKey)
                print("✅ Sync completed successfully - using \(updatedServerActors.count) actors from server")
                return updatedServerActors
            }
            
            // Log final actors from server
            serverActors.forEach { actor in
                print("  ✨ Server actor (final): \(actor.name) (ID: \(actor.id))")
            }
            
            // Save server data to local cache (server is source of truth)
            saveFollowedActors(serverActors)
            
            // Update last sync time
            userDefaults.set(Date().timeIntervalSince1970, forKey: lastSyncKey)
            
            print("✅ Sync completed successfully - using \(serverActors.count) actors from server ONLY")
            // Return server data ONLY (server is source of truth)
            return serverActors
        } catch {
            print("❌ Error syncing from backend: \(error)")
            print("⚠️ Using local cache as fallback")
            // Return local actors if sync fails
            return getFollowedActors()
        }
    }
    
    /**
     * Sync local actors to backend (merge strategy)
     */
    func syncToBackend() async {
        do {
            let localActors = getFollowedActors()
            struct SyncRequest: Codable {
                let actors: [ActorDetails]
            }
            let syncRequest = SyncRequest(actors: localActors)
            let jsonData = try JSONEncoder().encode(syncRequest)
            
            let syncedActors: [ActorDetails] = try await APIService.shared.makeRequest(
                endpoint: "/api/recommendations/followed-actors/sync",
                method: "POST",
                body: jsonData
            )
            
            saveFollowedActors(syncedActors)
            userDefaults.set(Date().timeIntervalSince1970, forKey: lastSyncKey)
        } catch {
            print("❌ Error syncing to backend: \(error)")
        }
    }
    
    private func syncActorToBackend(_ actorDetails: ActorDetails) async {
        do {
            let jsonData = try JSONEncoder().encode(actorDetails)
            let _: ActorDetails = try await APIService.shared.makeRequest(
                endpoint: "/api/recommendations/followed-actors",
                method: "POST",
                body: jsonData
            )
        } catch {
            print("❌ Error syncing actor to backend: \(error)")
        }
    }
    
    private func removeActorFromBackend(actorId: Int) async {
        do {
            let _: [String: String] = try await APIService.shared.makeRequest(
                endpoint: "/api/recommendations/followed-actors/\(actorId)",
                method: "DELETE"
            )
        } catch {
            print("❌ Error removing actor from backend: \(error)")
        }
    }
    
    private func mergeActors(local: [ActorDetails], server: [ActorDetails]) -> [ActorDetails] {
        // Server is the source of truth - use server data primarily
        // Only add local actors that haven't been synced to server yet
        let serverActorIds = Set(server.map { $0.id })
        let localOnlyActors = local.filter { !serverActorIds.contains($0.id) }
        
        // Return server actors + local-only actors (which will be synced)
        return server + localOnlyActors
    }
    
    private func saveFollowedActors(_ actors: [ActorDetails]) {
        if let data = try? JSONEncoder().encode(actors) {
            userDefaults.set(data, forKey: key)
        }
    }
    
    func clearAllFollowedActors() {
        userDefaults.removeObject(forKey: key)
        userDefaults.removeObject(forKey: lastSyncKey)
    }
}

