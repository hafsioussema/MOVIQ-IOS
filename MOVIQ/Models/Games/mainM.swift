import SwiftUI

enum GameMode: String, CaseIterable, Identifiable {
    
    case emojiGuess
    case multiplayer
    case miniGames
    case visualQuiz
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .emojiGuess: return "Emoji Movie"
        case .multiplayer: return "Multiplayer"
        case .miniGames:   return "Mini Games"
        case .visualQuiz:  return "Visual Quiz"
        }
    }
    
    var subtitle: String {
        switch self {
        case .emojiGuess:
            return "Guess the movie from emojis."
        case .multiplayer:
            return "Défis et quiz contre d'autres joueurs."
        case .miniGames:
            return "Mini-jeux cinématographiques."
        case .visualQuiz:
            return "Devine le film grâce aux images."
        }
    }
    
    var icon: String {
        switch self {
        case .emojiGuess: return "face.smiling"
        case .multiplayer: return "person.3.fill"
        case .miniGames:   return "puzzlepiece.fill"
        case .visualQuiz:  return "clapperboard.fill"
        }
    }
}
