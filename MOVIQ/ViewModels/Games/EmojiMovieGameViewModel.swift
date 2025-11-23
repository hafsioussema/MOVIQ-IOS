//
//  EmojiMovieGameViewModel.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/22/25.
//

import Foundation
import SwiftUI

final class EmojiMovieGameViewModel: ObservableObject {
    @Published var currentRound: Int = 1
    @Published var score: Int = 0
    
    let totalRounds: Int
    
    init(totalRounds: Int) {
        self.totalRounds = totalRounds
    }
}
