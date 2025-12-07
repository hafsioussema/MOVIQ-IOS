import SwiftUI
import AVFoundation

struct WhatIfView: View {
    @StateObject private var viewModel = WhatIfViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Animated gradient background
            WhatIfAnimatedGradientBackground()
            
            VStack(spacing: 0) {
                // Navigation Bar
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    
                    Spacer()
                    
                    Text("What If?")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    if case .success = viewModel.state {
                        Button(action: { viewModel.reset() }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#A259FF"))
                                .padding(12)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    } else {
                        Color.clear.frame(width: 44, height: 44)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                // Tab Picker
                if viewModel.state == .idle {
                    Picker("Tab", selection: $viewModel.currentTab) {
                        Text("Create").tag(WhatIfTab.create)
                        Text("Saved").tag(WhatIfTab.saved)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 10)
                    .onChange(of: viewModel.currentTab) {
                        if viewModel.currentTab == .saved {
                            viewModel.fetchStories()
                        }
                    }
                }
                
                // Content
                switch viewModel.state {
                case .idle:
                    if viewModel.currentTab == .create {
                        InputView(viewModel: viewModel)
                    } else {
                        SavedStoriesView(viewModel: viewModel)
                    }
                case .loading:
                    WhatIfLoadingView()
                case .success(let response):
                    StoryView(viewModel: viewModel, response: response)
                case .error(let message):
                    WhatIfErrorView(message: message, viewModel: viewModel)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Saved Stories View
struct SavedStoriesView: View {
    @ObservedObject var viewModel: WhatIfViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if viewModel.stories.isEmpty {
                    VStack(spacing: 16) {
                        Spacer().frame(height: 50)
                        Image(systemName: "books.vertical")
                            .font(.system(size: 48))
                            .foregroundColor(.white.opacity(0.3))
                        Text("No saved stories yet")
                            .foregroundColor(.white.opacity(0.6))
                    }
                } else {
                    ForEach(viewModel.stories) { story in
                        Button(action: { viewModel.resumeStory(story) }) {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(story.showName)
                                        .font(.caption)
                                        .foregroundColor(Color(hex: "#A259FF"))
                                    Text(story.title)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text((story.isEnded ?? false) ? "Completed" : "In Progress")
                                        .font(.caption2)
                                        .foregroundColor(.white.opacity(0.5))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill((story.isEnded ?? false) ? Color.green.opacity(0.2) : Color.blue.opacity(0.2)))
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.3))
                            }
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: "#12121A")))
                        }
                    }
                }
            }
            .padding(20)
        }
        .onAppear { viewModel.fetchStories() }
    }
}

// MARK: - Animated Gradient Background
private struct WhatIfAnimatedGradientBackground: View {
    @State private var animateGradient = false
    
    var body: some View {
        LinearGradient(
            colors: [
                Color(hex: "#0A0A0F"),
                Color(hex: "#1A0A2E").opacity(animateGradient ? 0.8 : 0.5),
                Color(hex: "#0A0A0F")
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                animateGradient = true
            }
        }
    }
}

// MARK: - Input View
struct InputView: View {
    @ObservedObject var viewModel: WhatIfViewModel
    @FocusState private var focusedField: Field?
    
    enum Field {
        case showName, prompt
    }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Hero Section
                VStack(spacing: 16) {
                    Text("✨")
                        .font(.system(size: 48))
                    
                    Text("Explore Alternate Realities")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text("What if your favorite characters made different choices?")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 32)
                
                // Show Name Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Show or Movie Name")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    
                    HStack {
                        Image(systemName: "tv")
                            .foregroundColor(Color(hex: "#A259FF"))
                        TextField("", text: $viewModel.showName, prompt: Text("e.g., Breaking Bad...").foregroundColor(.white.opacity(0.3)))
                            .foregroundColor(.white)
                            .focused($focusedField, equals: .showName)
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: "#12121A")))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(focusedField == .showName ? Color(hex: "#A259FF") : Color.clear, lineWidth: 2)
                    )
                }
                
                // What If Prompt Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your What-If Question")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    
                    HStack(alignment: .top) {
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(Color(hex: "#A259FF"))
                            .padding(.top, 4)
                        
                        TextEditor(text: $viewModel.whatIfPrompt)
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 80)
                            .focused($focusedField, equals: .prompt)
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: "#12121A")))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(focusedField == .prompt ? Color(hex: "#A259FF") : Color.clear, lineWidth: 2)
                    )
                    .overlay(alignment: .topLeading) {
                        if viewModel.whatIfPrompt.isEmpty {
                            Text("What if Walter White never cooked meth?")
                                .foregroundColor(.white.opacity(0.3))
                                .padding(.leading, 44)
                                .padding(.top, 20)
                                .allowsHitTesting(false)
                        }
                    }
                }
                
                // Generate Button
                Button(action: {
                    focusedField = nil
                    viewModel.generate()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                        Text("Generate What-If Scenario")
                            .fontWeight(.bold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#A259FF"), Color(hex: "#FF006E")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .opacity(viewModel.showName.isEmpty || viewModel.whatIfPrompt.count < 10 ? 0.5 : 1)
                    )
                    .cornerRadius(28)
                    .shadow(color: Color(hex: "#A259FF").opacity(0.4), radius: 16, y: 8)
                }
                .disabled(viewModel.showName.isEmpty || viewModel.whatIfPrompt.count < 10)
                
                // Example Prompts
                ExamplePromptsView(viewModel: viewModel)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }
}

// MARK: - Example Prompts
struct ExamplePromptsView: View {
    @ObservedObject var viewModel: WhatIfViewModel
    
    let examples: [(String, String)] = [
        ("Breaking Bad", "What if Walter White accepted Gretchen and Elliott's money?"),
        ("Game of Thrones", "What if Ned Stark never went to King's Landing?"),
        ("Stranger Things", "What if Eleven stayed in the Upside Down?"),
        ("The Office", "What if Michael Scott never left Dunder Mifflin?")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Try an example:")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.6))
            
            ForEach(examples, id: \.0) { show, prompt in
                Button(action: {
                    viewModel.showName = show
                    viewModel.whatIfPrompt = prompt
                }) {
                    HStack {
                        Text("💡")
                        VStack(alignment: .leading, spacing: 4) {
                            Text(show)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: "#A259FF"))
                            Text(prompt)
                                .font(.system(size: 13))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "#12121A").opacity(0.6)))
                }
            }
        }
    }
}

// MARK: - Loading View
private struct WhatIfLoadingView: View {
    @State private var rotation: Double = 0
    @State private var textIndex = 0
    
    let texts = [
        "Rewriting history...",
        "Exploring possibilities...",
        "Crafting your story...",
        "Building parallel worlds..."
    ]
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#A259FF"), Color(hex: "#FF006E"), Color(hex: "#3B82F6")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .blur(radius: 20)
                
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#A259FF")))
                    .scaleEffect(1.5)
            }
            
            Text("Creating your alternate reality...")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.7))
            
            Text(texts[textIndex])
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#A259FF"))
                .animation(.easeInOut, value: textIndex)
            
            Spacer()
        }
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in
                textIndex = (textIndex + 1) % texts.count
            }
        }
    }
}

// MARK: - Story View
struct StoryView: View {
    @ObservedObject var viewModel: WhatIfViewModel
    let response: WhatIfResponse
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                // Title
                Text(response.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 16)
                
                // Scene Card with Audio Controls
                SceneCard(viewModel: viewModel, response: response)
                
                // Choices or The End
                if let isEnded = response.isEnded, isEnded {
                    VStack(spacing: 20) {
                        Text("THE END")
                            .font(.system(size: 32, weight: .black))
                            .foregroundColor(.white)
                            .padding(.top, 20)
                            
                        Button(action: { viewModel.reset() }) {
                            Text("Start New Story")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color(hex: "#A259FF"))
                                .cornerRadius(16)
                        }
                    }
                } else {
                    Text("Choose your path:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    if let choices = response.choices, !choices.isEmpty {
                        ForEach(Array(choices.enumerated()), id: \.element.id) { index, choice in
                            ChoiceCard(viewModel: viewModel, choice: choice, index: index)
                        }
                    }
                }
                
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Scene Card
struct SceneCard: View {
    @ObservedObject var viewModel: WhatIfViewModel
    let response: WhatIfResponse
    
    var isPlaying: Bool {
        if case .playingNarration = viewModel.audioState { return true }
        return false
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                if isPlaying {
                    AudioWaveform()
                    Text("Playing narration...")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#A259FF"))
                } else {
                    Image(systemName: "speaker.wave.2")
                        .foregroundColor(.white.opacity(0.6))
                    Text("Narration")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                Button(action: {
                    if isPlaying {
                        viewModel.stopAudio()
                    } else {
                        viewModel.playNarration(response: response)
                    }
                }) {
                    Image(systemName: isPlaying ? "stop.fill" : "play.fill")
                        .foregroundColor(Color(hex: "#A259FF"))
                        .padding(8)
                        .background(Circle().fill(Color(hex: "#A259FF").opacity(0.2)))
                }
            }
            
            Divider().background(Color.white.opacity(0.2))
            
            Text(response.scene)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .lineSpacing(8)
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(hex: "#12121A")))
        .shadow(color: Color.black.opacity(0.3), radius: 16, y: 8)
    }
}

// MARK: - Audio Waveform
struct AudioWaveform: View {
    @State private var heights: [CGFloat] = [8, 12, 16, 12, 8]
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { index in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color(hex: "#A259FF"))
                    .frame(width: 3, height: heights[index])
            }
        }
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { _ in
                withAnimation(.easeInOut(duration: 0.15)) {
                    heights = (0..<5).map { _ in CGFloat.random(in: 8...20) }
                }
            }
        }
    }
}

// MARK: - Choice Card
struct ChoiceCard: View {
    @ObservedObject var viewModel: WhatIfViewModel
    let choice: WhatIfChoice
    let index: Int
    
    let gradients: [[Color]] = [
        [Color(hex: "#667EEA"), Color(hex: "#764BA2")],
        [Color(hex: "#F093FB"), Color(hex: "#F5576C")],
        [Color(hex: "#4FACFE"), Color(hex: "#00F2FE")]
    ]
    
    let labels = ["A", "B", "C"]
    
    var isPreviewPlaying: Bool {
        if case .playingPreview(let id) = viewModel.audioState {
            return id == choice.id
        }
        return false
    }
    
    var body: some View {
        Button(action: { viewModel.chooseOption(choice) }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    // Choice Label
                    Text(labels[index])
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle().fill(
                                LinearGradient(colors: gradients[index], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                        )
                    
                    Text(choice.text ?? "Unknown Choice")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                    
                }
                
                if let preview = choice.previewLine, !preview.isEmpty {
                    Text("\"\(preview)\"")
                        .font(.system(size: 13, weight: .regular))
                        .italic()
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 4)
                }
                
                if let consequence = choice.consequence, !consequence.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12))
                        Text(consequence)
                            .font(.system(size: 12))
                    }
                    .foregroundColor(gradients[index][0])
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(colors: gradients[index].map { $0.opacity(0.15) }, startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(colors: gradients[index], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: isPreviewPlaying ? 2 : 1
                    )
            )
            .shadow(color: gradients[index][0].opacity(0.3), radius: isPreviewPlaying ? 16 : 8, y: 4)
        }
        .buttonStyle(WhatIfScaleButtonStyle())
    }
}

// MARK: - Scale Button Style
private struct WhatIfScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Error View
private struct WhatIfErrorView: View {
    let message: String
    @ObservedObject var viewModel: WhatIfViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Text("😔")
                .font(.system(size: 48))
            
            Text("Something went wrong")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
            
            HStack(spacing: 12) {
                Button(action: { viewModel.reset() }) {
                    Text("Start Over")
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.3)))
                }
                
                Button(action: { viewModel.generate() }) {
                    Text("Try Again")
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 20).fill(Color(hex: "#A259FF")))
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}

#Preview {
    WhatIfView()
}
