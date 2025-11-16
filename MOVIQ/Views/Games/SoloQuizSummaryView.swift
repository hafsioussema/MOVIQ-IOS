import SwiftUI

struct SoloQuizSummaryView: View {

    @StateObject var vm: SoloQuizSummaryViewModel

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
        ZStack {
            
            // Background Gradient
            LinearGradient(
                colors: [Color.purple.opacity(0.95), Color.black.opacity(0.95)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 25) {

                Spacer()

                // Medal Image
                Image(vm.medalImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150)

                // Score Card
                VStack(spacing: 10) {
                    Text("Great Job!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("\(vm.score) pts")
                        .font(.system(size: 40, weight: .heavy))
                        .foregroundColor(.purple.opacity(0.9))
                }
                .padding()
                .background(Color.white.opacity(0.08))
                .cornerRadius(25)
                .padding(.horizontal)

                // Stats Row
                HStack(spacing: 25) {

                    // Correct Answers
                    VStack {
                        Text("Correct")
                            .foregroundColor(.white.opacity(0.7))
                            .font(.caption)

                        Text("\(vm.correct)/\(vm.total)")
                            .foregroundColor(.white)
                            .font(.headline)
                            .fontWeight(.bold)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.07))
                    .cornerRadius(20)

                    // Time
                    VStack {
                        Text("Time")
                            .foregroundColor(.white.opacity(0.7))
                            .font(.caption)

                        Text(vm.formattedTime)
                            .foregroundColor(.white)
                            .font(.headline)
                            .fontWeight(.bold)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.07))
                    .cornerRadius(20)
                }
                .padding(.horizontal)

                Spacer()

                // Retry Button
                Button(action: vm.onRetry) {
                    Text("Retry Quiz")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(25)
                }
                .padding(.horizontal, 30)

                // Go Back Button
                Button(action: vm.onGoBack) {
                    Text("Go Back")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.07))
                        .foregroundColor(.white)
                        .cornerRadius(25)
                }
                .padding(.horizontal, 30)

                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)   // ⬅ remove back arrow on this screen
    }
}

// MARK: - Preview
struct SoloQuizSummaryView_Previews: PreviewProvider {
    static var previews: some View {
        SoloQuizSummaryView(vm: .preview)
            .preferredColorScheme(.dark)
    }
}
