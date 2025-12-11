import Foundation
import SwiftUI

@MainActor
class EventsViewModel: ObservableObject {
    // MARK: - Events State
    @Published var events: [Event] = []
    @Published var upcomingEvents: [Event] = []
    @Published var ongoingEvents: [Event] = []
    @Published var finishedEvents: [Event] = []
    
    // MARK: - Selected Event State
    @Published var selectedEvent: Event?
    @Published var eventDetails: EventDetails?
    
    // MARK: - Categories and Nominations
    @Published var categories: [AwardCategory] = []
    @Published var nominations: [AwardNomination] = []
    
    // MARK: - User Predictions
    @Published var userPredictions: UserPredictions?
    @Published var userParticipation: UserEventParticipation?
    
    // MARK: - Leaderboard
    @Published var leaderboard: [LeaderboardEntry] = []
    
    // MARK: - Loading States
    @Published var isLoading = false
    @Published var isLoadingDetails = false
    @Published var isLoadingPredictions = false
    @Published var isLoadingLeaderboard = false
    @Published var isMakingPrediction = false
    
    // MARK: - Error State
    @Published var errorMessage: String?
    
    // MARK: - Filter State
    @Published var selectedEventType: EventType?
    
    private let eventsService = EventsService.shared
    
    // MARK: - Load All Events
    func loadAllEvents(type: EventType? = nil) {
        Task {
            isLoading = true
            errorMessage = nil
            selectedEventType = type
            
            do {
                let eventsList = try await eventsService.getAllEvents(status: nil, type: type)
                events = eventsList
                
                // Filtrer par statut calculé basé sur les dates
                // Au lieu de se fier uniquement au statut de l'API, on vérifie les dates
                upcomingEvents = eventsList.filter { $0.calculatedStatus == .upcoming }
                ongoingEvents = eventsList.filter { $0.calculatedStatus == .ongoing }
                finishedEvents = eventsList.filter { $0.calculatedStatus == .finished }
                
                print("📊 Loaded \(eventsList.count) events")
                print("📊 Upcoming: \(upcomingEvents.count), Ongoing: \(ongoingEvents.count), Finished: \(finishedEvents.count)")
            } catch {
                errorMessage = "Error loading events: \(error.localizedDescription)"
                print("❌ Error loading events: \(error.localizedDescription)")
            }
            
            isLoading = false
        }
    }
    
    // MARK: - Refresh Events (Scraping)
    func refreshEvents() {
        Task {
            isLoading = true
            errorMessage = nil
            
            do {
                _ = try await eventsService.refreshEvents()
                // After refreshing from source, reload the list
                loadAllEvents(type: selectedEventType)
            } catch {
                errorMessage = "Failed to refresh events: \(error.localizedDescription)"
                print("❌ Error refreshing events: \(error.localizedDescription)")
                isLoading = false
            }
        }
    }
    
    // MARK: - Load Events by Status
    func loadEventsByStatus(_ status: EventStatus, type: EventType? = nil) {
        Task {
            isLoading = true
            errorMessage = nil
            
            do {
                // If type filter is active, use getAllEvents with both filters
                let eventsList: [Event]
                if let type = type {
                    eventsList = try await eventsService.getAllEvents(status: status, type: type)
                } else {
                    eventsList = try await eventsService.getEventsByStatus(status)
                }
                
                // Filtrer côté client par statut calculé basé sur les dates
                // pour s'assurer que les dates correspondent au statut demandé
                let filteredEvents = eventsList.filter { $0.calculatedStatus == status }
                
                switch status {
                case .upcoming:
                    upcomingEvents = filteredEvents
                case .ongoing:
                    ongoingEvents = filteredEvents
                case .finished:
                    finishedEvents = filteredEvents
                }
            } catch {
                errorMessage = "Erreur lors du chargement: \(error.localizedDescription)"
            }
            
            isLoading = false
        }
    }
    
    // MARK: - Load Event Details
    func loadEventDetails(eventId: String) {
        Task {
            isLoadingDetails = true
            errorMessage = nil
            
            do {
                let event = try await eventsService.getEventById(eventId)
                selectedEvent = event
                
                let details = try await eventsService.getEventDetails(eventId)
                eventDetails = details
                
                categories = details.categories.map { $0.category }
                nominations = details.categories.flatMap { $0.nominations }
            } catch {
                errorMessage = "Erreur lors du chargement des détails: \(error.localizedDescription)"
            }
            
            isLoadingDetails = false
        }
    }
    
    // MARK: - Load Categories
    func loadCategories(eventId: String) {
        Task {
            do {
                let categoriesList = try await eventsService.getCategoriesByEvent(eventId)
                categories = categoriesList
            } catch {
                errorMessage = "Erreur lors du chargement des catégories: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - Load Nominations
    func loadNominations(categoryId: String) {
        Task {
            do {
                let nominationsList = try await eventsService.getNominationsByCategory(categoryId)
                nominations = nominationsList
            } catch {
                errorMessage = "Erreur lors du chargement des nominations: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - Make Prediction
    func makePrediction(eventId: String, categoryId: String, nominationId: String) {
        Task {
            isMakingPrediction = true
            errorMessage = nil
            
            do {
                let request = MakePredictionRequest(
                    eventId: eventId,
                    categoryId: categoryId,
                    nominationId: nominationId
                )
                
                let participation = try await eventsService.makePrediction(request)
                userParticipation = participation
                
                // Reload predictions
                await loadUserPredictions(eventId: eventId)
            } catch {
                errorMessage = error.localizedDescription
                print("❌ Prediction Error: \(error)")
            }
            
            isMakingPrediction = false
        }
    }
    
    // MARK: - Load User Predictions
    func loadUserPredictions(eventId: String) async {
        isLoadingPredictions = true
        errorMessage = nil
        
        do {
            let predictions = try await eventsService.getMyPredictions(eventId: eventId)
            userPredictions = predictions
        } catch {
            errorMessage = "Erreur lors du chargement des prédictions: \(error.localizedDescription)"
        }
        
        isLoadingPredictions = false
    }
    
    // MARK: - Load Leaderboard
    func loadLeaderboard(eventId: String, limit: Int = 50) {
        Task {
            isLoadingLeaderboard = true
            errorMessage = nil
            
            do {
                let leaderboardList = try await eventsService.getEventLeaderboard(eventId: eventId, limit: limit)
                leaderboard = leaderboardList
            } catch {
                errorMessage = "Erreur lors du chargement du classement: \(error.localizedDescription)"
            }
            
            isLoadingLeaderboard = false
        }
    }
    
    // MARK: - Load User Participation
    func loadUserParticipation(eventId: String) {
        Task {
            do {
                let participation = try await eventsService.getMyParticipation(eventId: eventId)
                userParticipation = participation
            } catch {
                errorMessage = "Erreur lors du chargement de la participation: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - Select Event
    func selectEvent(_ event: Event) {
        selectedEvent = event
        loadEventDetails(eventId: event.id)
    }
    
    // MARK: - Clear Selection
    func clearSelection() {
        selectedEvent = nil
        eventDetails = nil
        categories = []
        nominations = []
    }
    
    // MARK: - Clear Error
    func clearError() {
        errorMessage = nil
    }
}

