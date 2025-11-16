


import SwiftUI


class GamesViewModel: ObservableObject {

    @Published var gameModes: [GameMode] = []
    @Published var selectedMode: GameMode? = nil  // For navigation

    init() {
        loadModes()
    }

    private func loadModes() {
        gameModes = [
            GameMode(title: "Solo",
                     subtitle: "Play alone and improve your skills.",
                     iconName: "person.fill"),

            GameMode(title: "Multiplayer",
                     subtitle: "Compete with friends online.",
                     iconName: "person.2.fill"),

            GameMode(title: "Mini Games",
                     subtitle: "Quick fun challenges.",
                     iconName: "gamecontroller.fill"),

            GameMode(title: "Ranking",
                     subtitle: "Track your ranking.",
                     iconName: "trophy.fill")
        ]
    }

    func selectMode(_ mode: GameMode) {
        selectedMode = mode   // Trigger navigation
        print("Selected:", mode.title)
    }
}
