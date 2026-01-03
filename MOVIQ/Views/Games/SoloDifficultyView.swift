import SwiftUI

struct SoloDifficultyView: View {
    
    @StateObject private var viewModel = SoloDifficultyViewModel()
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedDifficulty: String = "Easy"
    @State private var selectedCategory: String = "All Genres"
    @State private var selectedRounds: String = "10"
    
    let difficulties = ["Easy", "Medium", "Hard"]
    let categories = ["All Genres", "Action", "Comedy", "Drama", "Sci-Fi", "Horror", "Romance", "Anime"]
    let roundsOptions = ["5", "10", "15", "20"]
    
    var body: some View {
        GeometryReader { geometry in
            NavigationStack {
                ZStack {
                    // 1. Animated Background
                    AuroraBackground()
                        .ignoresSafeArea()
                    
                    // 2. Dark Overlay
                    LinearGradient(
                        colors: [
                            Color(red: 0, green: 0, blue: 0),
                            Color(red: 30/255, green: 0, blue: 61/255),
                            Color(red: 53/255, green: 0, blue: 102/255)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                    
                    VStack(spacing: 0) {
                        // HEADER
                        HStack {
                            Button(action: { dismiss() }) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 32, height: 32)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, max(geometry.safeAreaInsets.top, 16))
                        .frame(height: 60)
                        
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 0) {
                                Spacer().frame(height: geometry.size.height * 0.02)
                                
                                // TITLE & ANIMATION
                                VStack(spacing: 4) {
                                    Text("Solo Quiz Setup")
                                        .font(.system(size: min(28, geometry.size.width * 0.07), weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    Text("Configure your challenge")
                                        .font(.system(size: min(16, geometry.size.width * 0.04)))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                
                                Spacer().frame(height: geometry.size.height * 0.025)
                                
                                // Animation (Brain/Quiz Theme)
                                LottieView(filename: "purple_questions", loopMode: .playOnce)
                                    .frame(
                                        width: min(140, geometry.size.width * 0.35),
                                        height: min(140, geometry.size.width * 0.35)
                                    )
                                
                                Spacer().frame(height: geometry.size.height * 0.04)
                                
                                // ROUNDS SELECTOR
                                VStack(spacing: 10) {
                                    Text("Number of Rounds")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white.opacity(0.9))
                                    
                                    HStack(spacing: min(14, geometry.size.width * 0.035)) {
                                        ForEach(roundsOptions, id: \.self) { roundStr in
                                            SoloRoundChip(
                                                value: roundStr,
                                                isSelected: selectedRounds == roundStr,
                                                onClick: { selectedRounds = roundStr }
                                            )
                                        }
                                    }
                                }
                                .padding(.horizontal, 24)
                                
                                Spacer().frame(height: geometry.size.height * 0.04)
                                
                                // DIFFICULTY SELECTOR
                                VStack(spacing: 8) {
                                    SoloSwipeSelector(
                                        title: "Difficulty Level",
                                        options: difficulties,
                                        selectedOption: $selectedDifficulty,
                                        onOptionChange: { selectedDifficulty = $0 }
                                    )
                                    
                                    Text("← Swipe left or right →")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                .padding(.horizontal, 24)
                                
                                Spacer().frame(height: geometry.size.height * 0.04)
                                
                                // CATEGORY SELECTOR
                                VStack(spacing: 8) {
                                    SoloSwipeSelector(
                                        title: "Movie Genre",
                                        options: categories,
                                        selectedOption: $selectedCategory,
                                        onOptionChange: { selectedCategory = $0 }
                                    )
                                    
                                    Text("← Swipe left or right →")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                .padding(.horizontal, 24)
                                
                                Spacer().frame(height: geometry.size.height * 0.15)
                            }
                        }
                    }
                    
                    // START BUTTON (Floating at bottom)
                    VStack(spacing: 0) {
                        Spacer()
                        
                        VStack(spacing: 0) {
                            Button(action: {
                                viewModel.onDifficultySelected(
                                    difficulty: selectedDifficulty.lowercased(),
                                    category: selectedCategory,
                                    rounds: Int(selectedRounds) ?? 10
                                )
                            }) {
                                Text("Start Quiz")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color(red: 184/255, green: 107/255, blue: 255/255))
                                    .cornerRadius(18)
                                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .padding(.horizontal, 24)
                            .padding(.bottom, max(geometry.safeAreaInsets.bottom + 16, 32))
                        }
                        .background(
                            LinearGradient(
                                colors: [
                                    Color.black.opacity(0),
                                    Color.black.opacity(0.8)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                    .ignoresSafeArea(.keyboard)
                }
                .navigationBarBackButtonHidden(true)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(isPresented: $viewModel.navigateToQuiz) {
                    SoloQuizView(
                        vm: SoloQuizViewModel(
                            difficulty: viewModel.selectedDifficulty?.lowercased() ?? "easy",
                            rounds: viewModel.selectedRounds ?? 10
                        )
                    )
                    .navigationBarBackButtonHidden(true)
                }
                .onReceive(NotificationCenter.default.publisher(for: Notification.Name("com.moviq.retryStartQuiz"))) { notification in
                    if let userInfo = notification.userInfo, let difficultyStr = userInfo["difficulty"] as? String {
                        selectedDifficulty = difficultyStr.capitalized
                        viewModel.onDifficultySelected(
                            difficulty: difficultyStr,
                            category: selectedCategory,
                            rounds: Int(selectedRounds) ?? 10
                        )
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
    
    
    // MARK: - Round Chip Component
    struct SoloRoundChip: View {
        let value: String
        let isSelected: Bool
        let onClick: () -> Void
        
        var body: some View {
            Button(action: onClick) {
                Text(value)
                    .font(.system(size: 15, weight: isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.8))
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
                    .background(
                        isSelected ?
                        Color(red: 184/255, green: 107/255, blue: 255/255).opacity(0.25) :
                            Color.white.opacity(0.08)
                    )
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isSelected ?
                                Color(red: 184/255, green: 107/255, blue: 255/255) :
                                    Color.white.opacity(0.3),
                                lineWidth: 1.5
                            )
                    )
            }
        }
    }
    
    // MARK: - Swipe Selector Component
    struct SoloSwipeSelector: View {
        let title: String
        let options: [String]
        @Binding var selectedOption: String
        let onOptionChange: (String) -> Void
        
        @State private var currentIndex: Int = 0
        @State private var dragOffset: CGFloat = 0
        @State private var arrowAlpha: Double = 0.4
        
        var body: some View {
            VStack(spacing: 10) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                
                ZStack {
                    // Background
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 60)
                    
                    // Arrows
                    HStack {
                        Text("◀")
                            .font(.system(size: 18))
                            .foregroundColor(.white.opacity(canSwipeLeft ? arrowAlpha : 0.1))
                        Spacer()
                        Text("▶")
                            .font(.system(size: 18))
                            .foregroundColor(.white.opacity(canSwipeRight ? arrowAlpha : 0.1))
                    }
                    .padding(.horizontal, 16)
                    
                    // Selected Text
                    Text(options[currentIndex])
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .offset(x: dragOffset)
                }
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            let resistance: CGFloat = 0.7
                            if (currentIndex == 0 && value.translation.width > 0) ||
                                (currentIndex == options.count - 1 && value.translation.width < 0) {
                                dragOffset = value.translation.width * resistance
                            } else {
                                dragOffset = value.translation.width
                            }
                        }
                        .onEnded { value in
                            if value.translation.width > 60 && currentIndex > 0 {
                                // Swipe right (previous)
                                withAnimation(.easeOut(duration: 0.3)) {
                                    currentIndex -= 1
                                    selectedOption = options[currentIndex]
                                    onOptionChange(selectedOption)
                                }
                            } else if value.translation.width < -60 && currentIndex < options.count - 1 {
                                // Swipe left (next)
                                withAnimation(.easeOut(duration: 0.3)) {
                                    currentIndex += 1
                                    selectedOption = options[currentIndex]
                                    onOptionChange(selectedOption)
                                }
                            }
                            
                            withAnimation(.easeOut(duration: 0.3)) {
                                dragOffset = 0
                            }
                        }
                )
            }
            .onAppear {
                // Initialize index based on selected option
                if let index = options.firstIndex(of: selectedOption) {
                    currentIndex = index
                }
                
                // Arrow pulse animation
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    arrowAlpha = 1.0
                }
            }
            .onChange(of: selectedOption) { newValue in
                if let index = options.firstIndex(of: newValue) {
                    currentIndex = index
                }
            }
        }
        
        private var canSwipeLeft: Bool {
            currentIndex > 0
        }
        
        private var canSwipeRight: Bool {
            currentIndex < options.count - 1
        }
    }
    
    struct SoloDifficultyView_Previews: PreviewProvider {
        static var previews: some View {
            SoloDifficultyView()
                .preferredColorScheme(.dark)
        }
    }
}
