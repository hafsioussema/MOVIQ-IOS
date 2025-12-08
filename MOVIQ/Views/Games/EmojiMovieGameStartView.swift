//
//  EmojiMovieGameStartView.swift
//  MOVIQ
//

import SwiftUI

struct EmojiMovieGameStartView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedRounds: Int? = nil
    @State private var selectedDifficulty: String = "Easy"
    @State private var selectedCategory: String = "All"
    @State private var navigateToGame = false
    
    private let roundsOptions = [5, 10, 15, 20]
    private let difficulties = ["Easy", "Medium", "Hard"]
    private let categories = ["All", "Action", "Comedy", "Animation", "Sci-Fi", "Horror"]
    
    @State private var currentAnimationIndex = 0
    private let lottieFiles = ["Fire", "Idea", "Money"]
    
    private let cycleTimer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()
    
    
    var body: some View {
        
        ZStack {
            
            // Background
            LinearGradient(
                colors: [
                    Color(red: 26/255, green: 0, blue: 40/255), // 0xFF1A0028
                    Color(red: 60/255, green: 0, blue: 97/255)  // 0xFF3C0061
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            
            VStack(spacing: 16) {
                
                // Back Button
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                
                
                // Title
                VStack(spacing: 4) {
                    Text("Emoji Movie Game")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Guess the movie using emojis")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.system(size: 14))
                }
                
                
                // Animation
                LottieView(filename: lottieFiles[currentAnimationIndex])
                    .id(lottieFiles[currentAnimationIndex])
                    .frame(width: 140, height: 140)
                    .onReceive(cycleTimer) { _ in
                        withAnimation {
                            currentAnimationIndex = (currentAnimationIndex + 1) % lottieFiles.count
                        }
                    }
                
                
                // Round Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Number of Rounds")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .semibold))
                    
                    HStack(spacing: 10) {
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
                
                
                // Difficulty Selection
                SwipeSelector(
                    title: "Difficulty",
                    options: difficulties,
                    selectedOption: $selectedDifficulty
                )
                .padding(.horizontal, 24)
                
                
                // Category Selection
                SwipeSelector(
                    title: "Category",
                    options: categories,
                    selectedOption: $selectedCategory
                )
                .padding(.horizontal, 24)
                
                
                Spacer()
                
                
                // Start Button
                Button(action: {
                    if selectedRounds != nil {
                        navigateToGame = true
                    }
                }) {
                    Text(selectedRounds == nil ? "Choose number of rounds" : "Start Game")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundColor(.white)
                }
                .background(
                    RoundedRectangle(cornerRadius: 16)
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
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(selectedRounds == nil ? 0.25 : 0), lineWidth: 1)
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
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
                                viewModel: EmojiMovieGameViewModel(
                                    totalRounds: selectedRounds!,
                                    difficulty: selectedDifficulty,
                                    category: selectedCategory
                                )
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
                .font(.system(size: 14, weight: .semibold))
                .frame(minWidth: 44, minHeight: 36)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            isSelected
                            ? Color.white.opacity(0.2)
                            : Color.white.opacity(0.05)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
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

// MARK: SwipeSelector
private struct SwipeSelector: View {
    let title: String
    let options: [String]
    @Binding var selectedOption: String
    
    @State private var currentIndex: Int = 0
    @State private var slideOffset: CGFloat = 0
    @State private var arrowAlpha: Double = 0.4
    @State private var pulseTimer: Timer?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .foregroundColor(.white)
                .font(.system(size: 14, weight: .semibold))
            
            Text("Swipe left or right")
                .foregroundColor(.white.opacity(0.55))
                .font(.system(size: 11))
            
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.12))
                    .frame(height: 50)
                
                // Arrows
                HStack {
                    Text("◀")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(currentIndex > 0 ? arrowAlpha : 0.15))
                    
                    Spacer()
                    
                    Text("▶")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(currentIndex < options.count - 1 ? arrowAlpha : 0.15))
                }
                .padding(.horizontal, 18)
                
                // Selected option with slide animation
                Text(options[currentIndex])
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .offset(x: slideOffset)
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        slideOffset = value.translation.width / 4
                    }
                    .onEnded { value in
                        let threshold: CGFloat = 75
                        
                        if value.translation.width < -threshold {
                            // Swipe left - next option
                            if currentIndex < options.count - 1 {
                                withAnimation {
                                    currentIndex += 1
                                    selectedOption = options[currentIndex]
                                }
                            } else {
                                // Bounce back
                                withAnimation(.spring(response: 0.3)) {
                                    slideOffset = -20
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    withAnimation {
                                        slideOffset = 0
                                    }
                                }
                            }
                        } else if value.translation.width > threshold {
                            // Swipe right - previous option
                            if currentIndex > 0 {
                                withAnimation {
                                    currentIndex -= 1
                                    selectedOption = options[currentIndex]
                                }
                            } else {
                                // Bounce back
                                withAnimation(.spring(response: 0.3)) {
                                    slideOffset = 20
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    withAnimation {
                                        slideOffset = 0
                                    }
                                }
                            }
                        } else {
                            // Reset if not enough swipe
                            withAnimation {
                                slideOffset = 0
                            }
                        }
                    }
            )
        }
        .onAppear {
            // Initialize index based on selected option
            if let index = options.firstIndex(of: selectedOption) {
                currentIndex = index
            }
            
            // Start arrow pulse animation
            pulseTimer = Timer.scheduledTimer(withTimeInterval: 0.9, repeats: true) { _ in
                withAnimation(.easeInOut(duration: 0.9)) {
                    arrowAlpha = arrowAlpha == 0.4 ? 1.0 : 0.4
                }
            }
        }
        .onDisappear {
            pulseTimer?.invalidate()
        }
        .onChange(of: selectedOption) { newValue in
            if let index = options.firstIndex(of: newValue) {
                currentIndex = index
            }
        }
    }
}
