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
    @Published var selectedDifficulty: String? = nil
    @Published var selectedCategory: String? = nil
    @Published var selectedRounds: Int? = nil
    @Published var navigateToQuiz: Bool = false
    
    // Default initializer
    init(difficulties: [Difficulty] = [
        Difficulty(title: "Easy", description: "Casual questions, no time pressure."),
        Difficulty(title: "Medium", description: "A balanced challenge for most players."),
        Difficulty(title: "Hard", description: "Test your limits with tough questions.")
    ]) {
        self.difficulties = difficulties
    }
    
    // Trigger navigation here (new signature matching Android)
    func onDifficultySelected(difficulty: String, category: String, rounds: Int) {
        selectedDifficulty = difficulty
        selectedCategory = category
        selectedRounds = rounds
        print("[SoloDifficultyViewModel] onDifficultySelected: difficulty=\(difficulty), category=\(category), rounds=\(rounds)")
        navigateToQuiz = true     // <- this activates NavigationLink in the view
    }
    
    // Legacy method for compatibility
    func onDifficultySelected(_ difficulty: Difficulty) {
        onDifficultySelected(difficulty: difficulty.title.lowercased(), category: "All Genres", rounds: 10)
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
