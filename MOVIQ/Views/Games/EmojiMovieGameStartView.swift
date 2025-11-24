//
//  EmojiMovieGameStartView.swift
//  MOVIQ
//

import SwiftUI

struct EmojiMovieGameStartView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedRounds: Int? = nil
    @State private var navigateToGame = false
    
    private let roundsOptions = [5, 10, 15, 20]
    
    @State private var currentAnimationIndex = 0
    private let lottieFiles = ["Fire", "Idea", "Money"]
    
    private let cycleTimer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()
    
    
    var body: some View {
        
        ZStack {
            
            // Background
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.23, green: 0.0, blue: 0.27),
                    Color(red: 0.29, green: 0.0, blue: 0.51)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            
            VStack(spacing: 28) {
                
                // Back Button
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                
                
                // Title
                VStack(spacing: 6) {
                    Text("Emoji Movie Game")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Guess the movie using emojis")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.system(size: 16))
                }
                
                
                // Animation
                LottieView(filename: lottieFiles[currentAnimationIndex])
                    .id(lottieFiles[currentAnimationIndex])
                    .frame(width: 220, height: 220)
                    .onReceive(cycleTimer) { _ in
                        withAnimation {
                            currentAnimationIndex = (currentAnimationIndex + 1) % lottieFiles.count
                        }
                    }
                
                
                // Round Selection
                VStack(alignment: .leading, spacing: 14) {
                    Text("Number of Rounds")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                    
                    HStack(spacing: 12) {
                        ForEach(roundsOptions, id: \.self) { r in
                            RoundChip(
                                value: r,
                                isSelected: selectedRounds == r
                            ) {
                                selectedRounds = r
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                
                Spacer()
                
                
                // Start Button
                Button(action: {
                    if selectedRounds != nil {
                        navigateToGame = true
                    }
                }) {
                    Text(selectedRounds == nil ? "Choose number of rounds" : "Start Game")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .foregroundColor(.white)
                }
                .background(
                    RoundedRectangle(cornerRadius: 19)
                        .fill(
                            selectedRounds == nil
                            ? AnyShapeStyle(Color.white.opacity(0.15))
                            : AnyShapeStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.85, green: 0.40, blue: 0.98),
                                        Color(red: 0.60, green: 0.25, blue: 1.00)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 19)
                        .stroke(Color.white.opacity(selectedRounds == nil ? 0.25 : 0), lineWidth: 1)
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
                .opacity(selectedRounds == nil ? 0.7 : 1)
                .disabled(selectedRounds == nil)
                
                
                // ----------------------------------------------------------- //
                //   Hidden NavigationLink — The Correct Version
                // ----------------------------------------------------------- //
                
                NavigationLink(
                    destination:
                        selectedRounds != nil ?
                        AnyView(
                            EmojiMovieGamePlayView(
                                viewModel: EmojiMovieGameViewModel(totalRounds: selectedRounds!)
                            )
                        )
                        :
                        AnyView(EmptyView()),
                    isActive: $navigateToGame
                ) {
                    EmptyView()
                }
                .hidden()
                
                // ----------------------------------------------------------- //
                
            } // VStack
            
        } // ZStack
        
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden)
    }
}



// MARK: RoundChip
private struct RoundChip: View {
    let value: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text("\(value)")
                .font(.system(size: 16, weight: .semibold))
                .frame(minWidth: 52, minHeight: 40)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(
                            isSelected
                            ? Color.white.opacity(0.2)
                            : Color.white.opacity(0.05)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            isSelected ? Color.white : Color.white.opacity(0.3),
                            lineWidth: 1
                        )
                )
                .foregroundColor(.white)
        }
        .buttonStyle(.plain)
    }
}
