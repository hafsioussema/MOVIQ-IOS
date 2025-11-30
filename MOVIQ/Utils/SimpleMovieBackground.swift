//
//  SimpleMovieBackground.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  Version simplifiée avec placeholders pour debug
//

import SwiftUI

/// Version simplifiée du fond de films (pour debug)
struct SimpleMovieBackground: View {
    @State private var offset1: CGFloat = 0
    @State private var offset2: CGFloat = 0
    @State private var offset3: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Fond noir
            Color.black.ignoresSafeArea()
            
            // 3 colonnes de placeholders
            HStack(spacing: 12) {
                SimplePosterColumn(offset: offset1)
                SimplePosterColumn(offset: -offset2)
                SimplePosterColumn(offset: offset3)
            }
            .blur(radius: 6)
            .opacity(0.3)
            
            // Gradient MOVIQ
            LinearGradient(
                colors: [
                    Color.black.opacity(0.7),
                    Color.primaryPurple.opacity(0.3),
                    Color.black.opacity(0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) {
                offset1 = -800
            }
            withAnimation(.linear(duration: 25).repeatForever(autoreverses: false)) {
                offset2 = -800
            }
            withAnimation(.linear(duration: 35).repeatForever(autoreverses: false)) {
                offset3 = -800
            }
        }
    }
}

struct SimplePosterColumn: View {
    let offset: CGFloat
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<10) { index in
                SimplePoster(index: index)
            }
        }
        .offset(y: offset)
    }
}

struct SimplePoster: View {
    let index: Int
    
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(
                LinearGradient(
                    colors: posterColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 110, height: 165)
            .overlay(
                Image(systemName: posterIcon)
                    .font(.system(size: 35))
                    .foregroundColor(.white.opacity(0.6))
            )
            .shadow(color: .black.opacity(0.5), radius: 5)
    }
    
    private var posterColors: [Color] {
        let colorSets: [[Color]] = [
            [Color.primaryPurple.opacity(0.4), Color.blue.opacity(0.3)],
            [Color.blue.opacity(0.4), Color.cyan.opacity(0.3)],
            [Color.purple.opacity(0.4), Color.pink.opacity(0.3)],
            [Color.indigo.opacity(0.4), Color.purple.opacity(0.3)],
        ]
        return colorSets[index % colorSets.count]
    }
    
    private var posterIcon: String {
        let icons = ["film", "popcorn", "ticket", "star.fill", "play.circle", "movieclapper"]
        return icons[index % icons.count]
    }
}

#Preview {
    SimpleMovieBackground()
}
