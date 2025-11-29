import SwiftUI
import Combine

class GamesViewModel: ObservableObject {
    
    // Published UI state
    @Published var selectedMode: GameMode? = nil
    @Published var showRanking: Bool = false
    
    // List of modes
    let modes: [GameMode] = GameMode.allCases
    
    // Handle card tap
    func select(mode: GameMode) {
        selectedMode = mode
    }
    
    // Handle ranking tap
    func openRanking() {
        showRanking = true
    }
}
