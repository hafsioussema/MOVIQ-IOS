//
//  MovieSwipeGameView.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/20/25.
//

import SwiftUI

struct MovieSwipeGameView: View {
    var body: some View {
        Text("Replay the Scene – coming soon")
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                AuroraBackground()
                    .ignoresSafeArea()
            )
    }
}
