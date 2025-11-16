import SwiftUI
import AVKit

struct SoloDifficultyView: View {
    
    @StateObject private var viewModel = SoloDifficultyViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                // Background
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()
                
                LinearGradient(
                    colors: [
                        Color("GradientTop").opacity(0.8),
                        Color("GradientBottom").opacity(0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                LiquidGlass()
                    .ignoresSafeArea()
                    .blendMode(.screen)
                    .opacity(0.55)
                    .scaleEffect(1.2)
                    .offset(y: -60)
                
                // MAIN CONTENT
                VStack(alignment: .leading, spacing: 30) {
                    
                    // Top Bar
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.white)
                                .font(.system(size: 22, weight: .bold))
                        }
                        
                        Spacer()
                        
                        Text("Select Difficulty")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // Difficulty cards
                    ForEach(viewModel.difficulties) { difficulty in
                        DifficultyCard(
                            title: difficulty.title,
                            description: difficulty.description,
                            onTap: {
                                viewModel.onDifficultySelected(difficulty)
                            }
                        )
                    }
                    
                    Spacer()
                }
            }
            
            // 🚀 NEW — Correct navigation
            .navigationDestination(isPresented: $viewModel.navigateToQuiz) {
                SoloQuizView(
                    vm: SoloQuizViewModel(
                        difficulty: viewModel.selectedDifficulty?.title.lowercased() ?? "easy"
                    )
                )
                .navigationBarBackButtonHidden(true)
            }

            // Listen for retry -> start requests coming from the quiz summary
            .onReceive(NotificationCenter.default.publisher(for: Notification.Name("com.moviq.retryStartQuiz"))) { notification in
                if let userInfo = notification.userInfo, let difficultyStr = userInfo["difficulty"] as? String {
                    // Match the difficulty by title (case-insensitive)
                    if let matching = viewModel.difficulties.first(where: { $0.title.lowercased() == difficultyStr.lowercased() }) {
                        // Trigger the same flow as tapping the difficulty card
                        viewModel.onDifficultySelected(matching)
                    } else {
                        // Fallback: pick first difficulty
                        if let first = viewModel.difficulties.first {
                            viewModel.onDifficultySelected(first)
                        }
                    }
                }
            }
            
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - Difficulty Card
struct DifficultyCard: View {
    let title: String
    let description: String
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.06))
            .cornerRadius(22)
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }
}


// MARK: - Previews

struct SoloDifficultyView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Preview in portrait (default)
            SoloDifficultyViewPreviewWrapper()
                .previewDisplayName("Solo Difficulty — Light Preview")
                .preferredColorScheme(.dark) // your mockup is dark
            
            // A wider preview to test spacing (iPad / landscape)
            SoloDifficultyViewPreviewWrapper()
                .previewLayout(.fixed(width: 896, height: 414))
                .previewDisplayName("Landscape Preview")
                .preferredColorScheme(.dark)
        }
    }
    
    // A small preview wrapper that injects sample data into the ViewModel
    struct SoloDifficultyViewPreviewWrapper: View {
        @StateObject private var vm = SoloDifficultyViewModel.sample
        
        var body: some View {
            SoloDifficultyView()
                .environmentObject(vm) // if you later switch to environmentObject
        }
    }
}

struct DifficultyCard_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            DifficultyCard(
                title: "Easy",
                description: "Casual questions, no time pressure.",
                onTap: {}
            )
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color.black)

            DifficultyCard(
                title: "Hard",
                description: "Test your limits with tough questions.",
                onTap: {}
            )
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color.black)
        }
        .preferredColorScheme(.dark)
    }
}
