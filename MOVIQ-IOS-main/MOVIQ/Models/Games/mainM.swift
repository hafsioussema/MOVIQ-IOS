import SwiftUI

enum GameMode: String, CaseIterable, Identifiable {
    case solo
    case multiplayer
    case miniGames
    case visualQuiz
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .solo:        return "Solo"
        case .multiplayer: return "Multiplayer"
        case .miniGames:   return "Mini Games"
        case .visualQuiz:  return "Visual Quiz"
        }
    }
    
    var subtitle: String {
        switch self {
        case .solo:
            return "Play alone and improve your skills."
        case .multiplayer:
            return "Compete with friends online."
        case .miniGames:
            return "Quick fun challenges."
        case .visualQuiz:
            return "Guess from images."
        }
    }
    
    var icon: String {
        switch self {
        case .solo:        return "person.fill"
        case .multiplayer: return "person.3.fill"
        case .miniGames:   return "puzzlepiece.fill"
        case .visualQuiz:  return "clapperboard.fill"
        }
    }
}
