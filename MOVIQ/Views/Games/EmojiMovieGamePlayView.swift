//
//  EmojiMovieGamePlayView.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/22/25.
//

import SwiftUI

struct EmojiMovieGamePlayView: View {
    @StateObject var viewModel: EmojiMovieGameViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Emoji Movie Game")
                .font(.title2.bold())
            
            Text("Manche \(viewModel.currentRound) / \(viewModel.totalRounds)")
            
            Text("Score : \(viewModel.score)")
            
            Spacer()
        }
        .padding()
    }
}

struct EmojiMovieGamePlayView_Previews: PreviewProvider {
    static var previews: some View {
        EmojiMovieGamePlayView(
            viewModel: EmojiMovieGameViewModel(totalRounds: 10)
        )
    }
}

