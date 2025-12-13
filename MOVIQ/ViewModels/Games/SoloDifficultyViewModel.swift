//
//  SoloDifficultyViewModel.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/14/25.
//

import Foundation
import Combine

final class SoloDifficultyViewModel: ObservableObject {
    
    @Published var difficulties: [Difficulty]
    
    // NEW — for navigation
    @Published var selectedDifficulty: Difficulty? = nil
    @Published var navigateToQuiz: Bool = false
    
    // Default initializer
    init(difficulties: [Difficulty] = [
        Difficulty(title: "Easy", description: "Casual questions, no time pressure."),
        Difficulty(title: "Medium", description: "A balanced challenge for most players."),
        Difficulty(title: "Hard", description: "Test your limits with tough questions.")
    ]) {
        self.difficulties = difficulties
    }
    
    // Trigger navigation here
    func onDifficultySelected(_ difficulty: Difficulty) {
        selectedDifficulty = difficulty
        print("[SoloDifficultyViewModel] onDifficultySelected: \(difficulty.title)")
        navigateToQuiz = true     // <- this activates NavigationLink in the view
    }
}

// MARK: - Preview / Sample Data
extension SoloDifficultyViewModel {
    static var sample: SoloDifficultyViewModel {
        SoloDifficultyViewModel(difficulties: [
            Difficulty(title: "Easy", description: "Casual questions, no time pressure."),
            Difficulty(title: "Medium", description: "A balanced challenge for most players."),
            Difficulty(title: "Hard", description: "Test your limits with tough questions.")
        ])
    }
}
