//
//  Untitled.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/14/25.
//

import Foundation

struct QuizQuestion: Identifiable, Equatable {
    let id = UUID()
    let question: String
    let answers: [String]
    let correctAnswer: String
}
