//
//  MultiplayerHomeView.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/19/25.
//

import SwiftUI

struct UnscrambleTitleGameView: View {
    var body: some View {
        Text("Unscramble Movie Title – coming soon")
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                AuroraBackground()
                    .ignoresSafeArea()
            )
    }
}
