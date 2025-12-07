import SwiftUI

struct OnlineMultiplayerMatchmakingView: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentAnimationIndex = 0
    private let lottieFiles = ["Fire", "Idea", "Money"]
    private let cycleTimer = Timer.publish(every: 1.6, on: .main, in: .common).autoconnect()
    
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
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    Button(action: {
                        viewModel.cancelMatch()
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Online Multiplayer")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Balance for centering
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                Spacer()
                
                // Animation
                LottieView(filename: lottieFiles[currentAnimationIndex])
                    .id(lottieFiles[currentAnimationIndex])
                    .frame(width: 160, height: 160)
                    .onReceive(cycleTimer) { _ in
                        withAnimation {
                            currentAnimationIndex = (currentAnimationIndex + 1) % lottieFiles.count
                        }
                    }
                
                Spacer()
                
                // Settings
                VStack(spacing: 16) {
                    // Rounds Selection
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Number of rounds")
                            .foregroundColor(.white)
                            .font(.system(size: 14, weight: .semibold))
                        
                        HStack(spacing: 10) {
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
                    
                    // Difficulty Selection
                    SwipeSelector(
                        title: "Difficulty",
                        options: viewModel.difficulties,
                        selectedOption: Binding(
                            get: { viewModel.selectedDifficulty },
                            set: { viewModel.selectedDifficulty = $0 }
                        )
                    )
                    
                    // Category Selection
                    SwipeSelector(
                        title: "Category",
                        options: viewModel.categories,
                        selectedOption: Binding(
                            get: { viewModel.selectedCategory },
                            set: { viewModel.selectedCategory = $0 }
                        )
                    )
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Find Match Button
                Button(action: {
                    viewModel.findMatch()
                }) {
                    HStack {
                        if viewModel.isLoading {
                            LottieView(filename: "The panda eats popcorn")
                                .frame(width: 40, height: 40)
                        } else {
                            Text("Find Match")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(
                                viewModel.isLoading
                                ? Color.white.opacity(0.2)
                                : Color(red: 0.25, green: 0.72, blue: 1.0)
                            )
                    )
                }
                .disabled(viewModel.isLoading)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 1.0, green: 0.71, blue: 0.67))
                        .padding(.horizontal, 24)
                        .padding(.bottom, 8)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - RoundChip (reuse from LocalMultiplayerSettingsView)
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

// MARK: - SwipeSelector (reuse from LocalMultiplayerSettingsView)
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

