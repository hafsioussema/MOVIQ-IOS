import SwiftUI

struct LocalMultiplayerSettingsView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    
    var onBack: () -> Void
    var onStartGame: () -> Void
    
    var body: some View {
        ZStack {
            // Background (Matches Android)
            LinearGradient(
                colors: [
                    Color(red: 0, green: 0, blue: 0),
                    Color(red: 0.14, green: 0, blue: 0.15),
                    Color(red: 0.23, green: 0, blue: 0.40)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 24, weight: .bold)) // Larger icon
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Game Settings")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Balance for centering
                    Image(systemName: "chevron.left")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                Spacer()
                
                // Animation (Matches Android: Gaming community)
                LottieView(filename: "Gaming community", loopMode: .playOnce)
                    .frame(width: 150, height: 150)
                
                Spacer()
                
                // Rounds Selection
                VStack(alignment: .center, spacing: 12) {
                    Text("Number of rounds")
                        .foregroundColor(.white.opacity(0.9))
                        .font(.system(size: 15, weight: .semibold))
                    
                    HStack(spacing: 12) {
                        ForEach(viewModel.roundsOptions, id: \.self) { r in
                            RoundChip(
                                value: r,
                                isSelected: viewModel.selectedRounds == r
                            ) {
                                viewModel.selectedRounds = r
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Difficulty Selection
                SwipeSelector(
                    title: "Difficulty",
                    options: viewModel.difficulties,
                    selectedOption: Binding(
                        get: { viewModel.selectedDifficulty },
                        set: { viewModel.selectedDifficulty = $0 }
                    )
                )
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Category Selection
                SwipeSelector(
                    title: "Category",
                    // NOTE: Ideally use nineGuessCategories if 9Guess is selected, keeping existing logic for now
                    options: viewModel.categories,
                    selectedOption: Binding(
                        get: { viewModel.selectedCategory },
                        set: { viewModel.selectedCategory = $0 }
                    )
                )
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Start Button
                Button(action: onStartGame) {
                    Text("Start Game")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16) // Taller button
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.72, green: 0.42, blue: 1.0)) // #B86BFF
                        )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
    }
}

// MARK: - RoundChip
private struct RoundChip: View {
    let value: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text("\(value)")
                .font(.system(size: 15, weight: isSelected ? .bold : .semibold))
                .frame(minWidth: 50, minHeight: 40)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            isSelected
                            ? Color(red: 0.72, green: 0.42, blue: 1.0).opacity(0.25) // Purple w/ alpha
                            : Color.white.opacity(0.08)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isSelected 
                            ? Color(red: 0.72, green: 0.42, blue: 1.0) 
                            : Color.white.opacity(0.3),
                            lineWidth: 1.5
                        )
                )
                .foregroundColor(isSelected ? .white : .white.opacity(0.8))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - SwipeSelector
private struct SwipeSelector: View {
    let title: String
    let options: [String]
    @Binding var selectedOption: String
    
    @State private var currentIndex: Int = 0
    @State private var slideOffset: CGFloat = 0
    @State private var arrowAlpha: Double = 0.4
    @State private var pulseTimer: Timer?
    
    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Text(title)
                .foregroundColor(.white.opacity(0.9))
                .font(.system(size: 18, weight: .semibold))
            
            Text("Swipe left or right")
                .foregroundColor(.white.opacity(0.5))
                .font(.system(size: 11))
            
            Spacer().frame(height: 10)
            
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.1))
                    .frame(height: 60) // Taller
                
                // Arrows
                HStack {
                    Text("◀")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(currentIndex > 0 ? arrowAlpha : 0.15))
                    
                    Spacer()
                    
                    Text("▶")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(currentIndex < options.count - 1 ? arrowAlpha : 0.15))
                }
                .padding(.horizontal, 25)
                
                // Selected option with slide animation
                Text(options[currentIndex])
                    .font(.system(size: 20, weight: .bold)) // Larger text
                    .foregroundColor(.white)
                    .offset(x: slideOffset)
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        slideOffset = value.translation.width / 4
                    }
                    .onEnded { value in
                        let threshold: CGFloat = 60
                        
                        if value.translation.width < -threshold {
                            // Swipe left - next option
                            if currentIndex < options.count - 1 {
                                withAnimation {
                                    currentIndex += 1
                                    selectedOption = options[currentIndex]
                                    slideOffset = 0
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
                                    slideOffset = 0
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
            // Initialize index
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
