//
//  MiniGameModel.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/20/25.
//

import Foundation

enum MiniGameType: String, CaseIterable, Identifiable {
    case emojiGuess
    case unscrambleTitle
    case movieSwipe   // "Replay the Scene"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .emojiGuess: return "Emoji Movie"
        case .unscrambleTitle: return "Unscramble"
        case .movieSwipe: return "Replay the Scene"
        }
    }
    
    var subtitle: String {
        switch self {
        case .emojiGuess:
            return "Devine le film à partir des emojis"
        case .unscrambleTitle:
            return "Remets le titre de film dans l’ordre"
        case .movieSwipe:
            return "Refais la séquence de la scène"
        }
    }
    
    var icon: String {
        switch self {
        case .emojiGuess: return "face.smiling"
        case .unscrambleTitle: return "textformat.abc"
        case .movieSwipe: return "arrow.triangle.2.circlepath"
        }
    }
}

struct MiniGame: Identifiable {
    let id = UUID()
    let type: MiniGameType
}
