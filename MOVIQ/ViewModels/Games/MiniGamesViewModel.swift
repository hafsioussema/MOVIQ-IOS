//
//  MiniGamesViewModel.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/20/25.
//

import Foundation

final class MiniGamesViewModel: ObservableObject {
    
    @Published var selectedMiniGame: MiniGameType? = nil
    
    let miniGames: [MiniGame] = [
        MiniGame(type: .emojiGuess),
        MiniGame(type: .unscrambleTitle),
        MiniGame(type: .movieSwipe)
    ]
    
    func select(_ game: MiniGameType) {
        selectedMiniGame = game
    }
}
