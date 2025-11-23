import SwiftUI
import PhotosUI

struct VisionView: View {
    @StateObject private var viewModel = VisionViewModel()
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        ZStack {
            // 🎥 Background video (same as Home)
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            // Overlay gradient for cinema effect
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.02, green: 0.01, blue: 0.09).opacity(0.8),
                    Color(red: 0.02, green: 0.01, blue: 0.09).opacity(0.65),
                    Color.black.opacity(0.5)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Vision Background Aura
            VisionBackgroundAura()
                .padding(.top, 80)
                .allowsHitTesting(false)
            
            // Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    headerSection
                    analysisTypeSelector
                    imageSection
                    
                    // Analysis results
                    if viewModel.confidence > 0 {
                        analysisResults
                    }
                    
                    // Info and error messages
                    infoSection
                    errorSection
                    
                    // Suggested movies or loading state
                    if viewModel.isLoadingMovies {
                        loadingMoviesSection
                    } else if !viewModel.suggestedMovies.isEmpty {
                        suggestedMoviesSection
                    } else if !viewModel.isLoadingMovies && viewModel.confidence > 0 && viewModel.analysisType == "actor" {
                        EmptyActorStateView()
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 80)
            }
            
            // Validation modal overlay
            if viewModel.showValidationPrompt {
                validationModal
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 14) {
                // Animated pulsing icon (like Android)
                AnimatedVisionIcon()
                
                Spacer().frame(width: 4)

                VStack(alignment: .leading, spacing: 4) {
                    Text("MOVIQ Vision")
                        .font(.system(size: 28, weight: .black))
                        .foregroundColor(.white)

                    Text("AI-powered image understanding")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            Spacer().frame(height: 8)
            
            Text("Drop an image, let MOVIQ guess the mood, actors & movies and craft the perfect recommendations.")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
                .padding(.leading, 20)
                .padding(.trailing, 20)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 18)
    }

    // MARK: - Animated Vision Icon Helper
    // Note: AnimatedVisionIcon is defined outside as a separate struct below
}

// MARK: - AnimatedVisionIcon
struct AnimatedVisionIcon: View {
    @State private var pulse: CGFloat = 0.9
    
    var body: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.cyan.opacity(0.45),
                            Color.clear
                        ]),
                        center: .center,
                        startRadius: 10,
                        endRadius: 30
                    )
                )
                .frame(width: 60, height: 60)
            
            // Inner circle
            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 46, height: 46)
            
            // Icon
            Image(systemName: "sparkles")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(Color.cyan)
        }
        .scaleEffect(pulse)
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 1.8)
                    .repeatForever(autoreverses: true)
            ) {
                pulse = 1.1
            }
        }
    }
}

// MARK: - VisionView Extension for UI Components
extension VisionView {
    // MARK: - Selector
    private var analysisTypeSelector: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.purple.opacity(0.2))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 0.70, green: 0.62, blue: 1.0))
                }

                Text("Analysis Type")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)

            HStack(spacing: 12) {
                // Actor type
                analysisTypeChip(
                    icon: "👤",
                    label: "Actor",
                    isSelected: viewModel.analysisType == "actor",
                    action: { viewModel.setAnalysisType("actor") }
                )
                
                // Movie type
                analysisTypeChip(
                    icon: "🎬",
                    label: "Movie",
                    isSelected: viewModel.analysisType == "movie",
                    action: { viewModel.setAnalysisType("movie") }
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Analysis Type Chip
    private func analysisTypeChip(icon: String, label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(icon)
                    .font(.system(size: 20))
                
                Text(label)
                    .font(.system(size: 15, weight: isSelected ? .bold : .semibold))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.8))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(
                        isSelected ?
                        LinearGradient(
                            colors: [
                                Color(red: 0.42, green: 0.30, blue: 0.90).opacity(0.9),
                                Color.cyan.opacity(0.9)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.06),
                                Color.white.opacity(0.03)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(
                                isSelected ?
                                Color.white.opacity(0.5) :
                                Color.white.opacity(0.16),
                                lineWidth: isSelected ? 1.4 : 1.0
                            )
                    )
            )
        }
    }

    // MARK: - Image Section
    private var imageSection: some View {
        VStack(spacing: 16) {
            // Image container with scanner overlay
            GeometryReader { geometry in
                ZStack {
                    if let image = viewModel.selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width, height: 260)
                            .clipped()
                            .cornerRadius(22)
                        
                        // Vision Scanner Overlay with face detection
                        VisionScannerOverlay(
                            isActive: viewModel.isLoading,
                            detectedSubjects: viewModel.detectedSubjects,
                            faceBounds: viewModel.faceBounds,
                            analysisType: viewModel.analysisType,
                            containerSize: CGSize(width: geometry.size.width, height: 260)
                        )
                        .frame(width: geometry.size.width, height: 260)
                        .cornerRadius(22)
                    } else {
                        emptyImageState
                            .frame(width: geometry.size.width, height: 260)
                    }
                }
            }
            .frame(height: 260)

            imagePickerButton

            if viewModel.selectedImage != nil {
                analyzeButton
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.cyan.opacity(0.2),
                                    Color.purple.opacity(0.2)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
        )
        .cornerRadius(22)
        .padding(.horizontal, 20)
    }

    private var emptyImageState: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.fill")
                .font(.system(size: 56, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primaryPurple, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("Tap to select")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.95)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text("an image to analyze")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.primaryPurple.opacity(0.9))
        }
        .frame(height: 240)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
    }

    private var imagePickerButton: some View {
        PhotosPicker(selection: $selectedItem, matching: .images) {
            HStack(spacing: 12) {
                Image(systemName: viewModel.selectedImage != nil ? "pencil.tip.crop.circle.fill" : "photo.on.rectangle.angled")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text(viewModel.selectedImage != nil ? "Change Image" : "Select Image")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.9)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.4),
                                        Color.white.opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
            )
        }
        .onChange(of: selectedItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    await MainActor.run {
                        viewModel.analyzeImage(uiImage, analysisType: viewModel.analysisType)
                    }
                }
            }
        }
    }

    private var analyzeButton: some View {
        Button(action: {
            if let image = viewModel.selectedImage {
                viewModel.analyzeImage(image, analysisType: viewModel.analysisType)
            }
        }) {
            HStack(spacing: 10) {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.9)
                    
                    Text("Analyzing...")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "sparkles.rectangle.stack")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Analyze Image with MOVIQ AI")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(red: 0.42, green: 0.30, blue: 0.90))
                .shadow(color: Color(red: 0.42, green: 0.30, blue: 0.90).opacity(0.5), radius: 18, x: 0, y: 8)
        )
        .disabled(viewModel.isLoading || viewModel.selectedImage == nil)
        .opacity(viewModel.isLoading || viewModel.selectedImage == nil ? 0.6 : 1.0)
        .scaleEffect(viewModel.isLoading ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.isLoading)
    }

    // MARK: - Results
    private var analysisResults: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Header
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.cyan.opacity(0.2))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.cyan)
                }
                
                VStack(alignment: .leading, spacing: 0) {
                    Text("Vision AI Analysis")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    if !viewModel.mood.isEmpty {
                        Text("Mood: \(viewModel.mood)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.75))
                    }
                }
            }
            
            // Confidence bar
            if viewModel.confidence > 0 {
                VStack(spacing: 8) {
                    HStack {
                        Text("Confidence")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white.opacity(0.8))
                        
                        Spacer()
                        
                        Text(String(format: "%.0f%%", viewModel.confidence * 100))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.cyan)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color.white.opacity(0.08))
                                .frame(height: 10)
                            
                            RoundedRectangle(cornerRadius: 5)
                                .fill(confidenceColor(for: viewModel.confidence))
                                .frame(width: geometry.size.width * CGFloat(viewModel.confidence), height: 10)
                        }
                    }
                    .frame(height: 10)
                }
            }
            
            // Detected items
            detectedItemsSection
            
            // Analysis text if available
            if !viewModel.analysisText.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Analysis")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(viewModel.analysisText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(4)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.04))
                        )
                }
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.11, green: 0.02, blue: 0.13).opacity(0.2),
                    Color(red: 0.11, green: 0.02, blue: 0.13).opacity(0.4)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .cornerRadius(22)
        .padding(.horizontal, 20)
    }
    
    private func confidenceColor(for confidence: Double) -> Color {
        switch confidence {
        case 0.8...1.0:
            return Color(red: 0.06, green: 0.84, blue: 0.52)
        case 0.5..<0.8:
            return Color(red: 1.0, green: 0.84, blue: 0.0)
        default:
            return Color(red: 1.0, green: 0.09, blue: 0.27)
        }
    }

    private var detectedItemsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !viewModel.detectedItems.isEmpty {
                Text("Detected Items")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
                
                // Display detected items as chips
                FlowLayout(spacing: 10) {
                    ForEach(viewModel.detectedItems, id: \.self) { item in
                        Text(item)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(red: 0.70, green: 0.62, blue: 1.0))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(red: 0.42, green: 0.30, blue: 0.90).opacity(0.2))
                            )
                    }
                }
                
                // Validation button
                if viewModel.analysisType == "actor" && !viewModel.detectedItems.isEmpty {
                    Button(action: {
                        viewModel.showValidationPrompt = true
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20, weight: .bold))
                            
                            Text("Validate and Save")
                                .font(.system(size: 15, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.06, green: 0.84, blue: 0.52),
                                            Color(red: 0.1, green: 0.75, blue: 0.45)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                    }
                    .padding(.top, 8)
                }
            }
        }
    }

    // MARK: - Loading Movies Section
    private var loadingMoviesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.2))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "film.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 1.0, green: 0.32, blue: 0.32))
                }
                
                Text("Suggested Movies")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(0..<3, id: \.self) { _ in
                        EnhancedMovieCardPlaceholder()
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    // MARK: - Suggested Movies Section
    private var suggestedMoviesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.2))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "film.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 1.0, green: 0.32, blue: 0.32))
                }
                
                Text("Suggested Movies")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                if !viewModel.suggestedMovies.isEmpty {
                    Text("• \(viewModel.suggestedMovies.count)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.08))
                        )
                }
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.suggestedMovies, id: \.id) { movie in
                        NavigationLink(destination: MovieDetailView(movie: movie)) {
                            VisionMovieCard(movie: movie)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - Info Messages
    private var infoSection: some View {
        Group {
            if let info = viewModel.infoMessage {
                InfoBanner(
                    icon: "info.circle.fill",
                    iconTint: Color.cyan,
                    backgroundColor: Color.cyan.opacity(0.12),
                    text: info
                )
            }
        }
    }
    
    // MARK: - Error
    private var errorSection: some View {
        Group {
            if let error = viewModel.errorMessage {
                InfoBanner(
                    icon: "exclamationmark.triangle.fill",
                    iconTint: Color(red: 1.0, green: 0.09, blue: 0.27),
                    backgroundColor: Color(red: 1.0, green: 0.09, blue: 0.27).opacity(0.12),
                    text: error
                )
            }
        }
    }

    // MARK: - Validation Modal
    private var validationModal: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.showValidationPrompt = false
                }
            
            VStack(spacing: 20) {
                // Image container with fixed height
                ZStack {
                    Circle()
                        .fill(Color.cyan.opacity(0.16))
                        .frame(width: 64, height: 64)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.cyan)
                }
                
                // Title
                Text("Validate Detection")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                // Content
                if let actorName = viewModel.detectedActorName {
                    VStack(spacing: 8) {
                        Text("Is this detection correct?")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                        
                        Text(actorName)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .padding(.top, 4)
                    }
                }
                
                // Buttons
                HStack(spacing: 12) {
                    Button(action: {
                        viewModel.showValidationPrompt = false
                    }) {
                        Text("Cancel")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.15))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                                    )
                            )
                    }
                    
                    Button(action: {
                        if let actorName = viewModel.detectedActorName {
                            viewModel.validateFilmDetection(actorName: actorName)
                        }
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18, weight: .bold))
                            
                            Text("Validate")
                                .font(.system(size: 15, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.06, green: 0.84, blue: 0.52),
                                            Color(red: 0.1, green: 0.75, blue: 0.45)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: Color(red: 0.06, green: 0.84, blue: 0.52).opacity(0.5), radius: 8, x: 0, y: 4)
                        )
                    }
                }
                .padding(.top, 8)
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(red: 0.10, green: 0.10, blue: 0.18).opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .padding(.horizontal, 40)
            .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        }
    }
}

#Preview {
    VisionView()
}
