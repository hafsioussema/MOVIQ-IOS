import SwiftUI

struct SoloQuizSummaryView: View {

    @StateObject var vm: SoloQuizSummaryViewModel
    @State private var showReward = true

    // Convenience initializer so callers can create the summary by
    // supplying only the retry / go back closures without building a VM.
    init(onRetry: @escaping () -> Void, onGoBack: @escaping () -> Void) {
        let model = SoloQuizSummaryViewModel(
            score: 0,
            correct: 0,
            total: 0,
            difficulty: "easy",
            timeSpent: 0,
            onRetry: onRetry,
            onGoBack: onGoBack
        )
        _vm = StateObject(wrappedValue: model)
    }

    // Allows injecting a prepared ViewModel (used by previews/tests)
    init(vm: SoloQuizSummaryViewModel) {
        _vm = StateObject(wrappedValue: vm)
    }
    
    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let w = geo.size.width
            let isSmallScreen = h < 700
            
            ZStack {
                // Background (Keep Solo theme background)
                AuroraBackground()
                    .ignoresSafeArea()
                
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
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer().frame(height: h * 0.06)
                        
                        Text("Quiz Results")
                            .font(.system(size: isSmallScreen ? 26 : 32, weight: .heavy))
                            .foregroundColor(.white)
                        
                        Text(accuracyText)
                            .font(.system(size: isSmallScreen ? 15 : 17))
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.top, 4)
                        
                        Spacer().frame(height: h * 0.04)
                        
                        // Badge & Card Overlap
                        ZStack(alignment: .top) {
                            // Card
                            VStack(spacing: 8) {
                                Text("\(vm.score) Points") // "Point" in Visual? Using "Points" here seems safer/better but sticking to reference structure
                                    .font(.system(size: isSmallScreen ? 28 : 36, weight: .heavy))
                                    .foregroundColor(.white)
                                
                                Text("Correct: \(vm.correct) / \(vm.total)")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.system(size: isSmallScreen ? 14 : 16))
                                
                                if let res = vm.gamificationResult {
                                    Spacer().frame(height: 20)
                                    SimpleXpDisplay(xp: res.xpGained)
                                    Spacer().frame(height: 16)
                                    
                                    // Accuracy Bar
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.white.opacity(0.1))
                                            .frame(height: 6)
                                        
                                        Capsule().fill(
                                            LinearGradient(colors: [Color(red: 209/255, green: 120/255, blue: 255/255), Color(red: 139/255, green: 76/255, blue: 255/255)], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .frame(width: max(0, CGFloat(accuracyPercent) * min(w * 0.5, 200) / 100.0)) // accuracyPercent is 0-100 in Solo logic, Visual used 0-1 float 'accuracy'
                                    }
                                    .frame(width: min(w * 0.5, 200), height: 6)
                                }
                                
                                Spacer().frame(height: 16)
                            }
                            .padding(.top, isSmallScreen ? 60 : 80)
                            .padding(.bottom, isSmallScreen ? 32 : 44)
                            .padding(.horizontal, 24)
                            .background(
                                RoundedRectangle(cornerRadius: 24)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.22), Color.white.opacity(0.08), Color.white.opacity(0.04)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(LinearGradient(colors: [Color.white.opacity(0.4), Color.white.opacity(0.1)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2)
                            )
                            .padding(.top, isSmallScreen ? 40 : 50)
                            
                            // Badge Lottie
                            LottieView(filename: badgeFilename, loopMode: .playOnce)
                                .frame(width: min(w * 0.55, 220), height: min(w * 0.55, 220))
                                .offset(y: isSmallScreen ? -60 : -80)
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer().frame(height: h * 0.04)
                        
                        // Buttons
                        Button(action: vm.onRetry) {
                            Text("Play Again")
                                .font(.system(size: isSmallScreen ? 16 : 17, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: isSmallScreen ? 48 : 56)
                                .background(Color(red: 184/255, green: 107/255, blue: 255/255))
                                .cornerRadius(16)
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer().frame(height: 12)
                        
                        Button(action: vm.onGoBack) {
                            Text("Back to Menu")
                                .font(.system(size: isSmallScreen ? 15 : 16))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: isSmallScreen ? 48 : 56)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1.2)
                                )
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer().frame(height: h * 0.04)
                    }
                }
            }
            .overlay(
                 Group {
                     if let res = vm.gamificationResult, showReward {
                         GamificationRewardDialog(result: res) {
                             showReward = false
                         }
                     }
                 }
            )
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            vm.submitScore()
        }
    }
    
    // Normalized to 0.0-100.0 for logic reuse
    var accuracyPercent: Double {
        guard vm.total > 0 else { return 0 }
        return Double(vm.correct) / Double(vm.total) * 100.0
    }

    var accuracyText: String {
        return accuracyPercent >= 70 ? "🎬 Masterful performance!" : "🍿 Keep watching movies!"
    }
    
    var badgeFilename: String {
        if accuracyPercent >= 90 {
            return "gold_badge"
        } else if accuracyPercent >= 70 {
            return "silver_badge"
        } else {
            return "bronze_badge"
        }
    }
}

// MARK: - Preview
struct SoloQuizSummaryView_Previews: PreviewProvider {
    static var previews: some View {
        SoloQuizSummaryView(vm: .preview)
            .preferredColorScheme(.dark)
    }
}
