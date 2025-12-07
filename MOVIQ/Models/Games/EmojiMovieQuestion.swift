//
//  EmojiMovieQuestion.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/23/25.
//

import Foundation

struct EmojiMovieQuestion: Identifiable, Hashable {
    let id = UUID()
    let emojis: String
    let answer: String
}
