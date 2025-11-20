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
            
            // Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    headerSection
                    analysisTypeSelector
                    imageSection
                    analysisResults
                    infoSection
                    errorSection
                    validationModal
                }
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.primaryPurple.opacity(0.15))
                        .frame(width: 56, height: 56)

                    Image(systemName: "sparkles")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primaryPurple, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Image Analysis")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .white.opacity(0.9)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)

                    Text("Detect actors and movies")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primaryPurple.opacity(0.9))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 28)
        .padding(.bottom, 18)
    }

    // MARK: - Selector
    private var analysisTypeSelector: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.primaryPurple, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Text("Analysis Type")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.9)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            .padding(.horizontal, 20)

            HStack(spacing: 12) {
                ForEach(viewModel.analysisTypes, id: \.self) { type in
                    Button(action: {
                        viewModel.setAnalysisType(type)
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: type == "actor" ? "person.crop.circle.fill" : "film.fill")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(type.capitalized)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .padding(.horizontal, 16)
                        .background(
                            Group {
                                if viewModel.analysisType == type {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color.primaryPurple.opacity(0.3),
                                                    Color.purple.opacity(0.2)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(
                                                    LinearGradient(
                                                        colors: [
                                                            Color.primaryPurple.opacity(0.6),
                                                            Color.purple.opacity(0.4)
                                                        ],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    ),
                                                    lineWidth: 2
                                                )
                                        )
                                } else {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(.ultraThinMaterial.opacity(0.4))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                        )
                                }
                            }
                        )
                        .transition(.scale.combined(with: .opacity))
                    }
                    .scaleEffect(viewModel.analysisType == type ? 1.05 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.analysisType)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }

    // MARK: - Image Section
    private var imageSection: some View {
        VStack(spacing: 16) {
            if let image = viewModel.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: 240)
                    .clipped()
                    .cornerRadius(20)
            } else {
                emptyImageState
            }

            imagePickerButton

            if viewModel.selectedImage != nil {
                analyzeButton
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(14)
        .padding()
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
            HStack {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                    Text("Analyzing...")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Text("Analyze Image")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.primaryPurple.opacity(0.8),
                            Color.purple.opacity(0.6)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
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
                .shadow(color: Color.primaryPurple.opacity(0.5), radius: 12, x: 0, y: 6)
        )
        .disabled(viewModel.isLoading || viewModel.selectedImage == nil)
        .opacity(viewModel.isLoading || viewModel.selectedImage == nil ? 0.6 : 1.0)
        .padding(.horizontal)
        .scaleEffect(viewModel.isLoading ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.isLoading)
    }

    // MARK: - Results
    private var analysisResults: some View {
        Group {
            if viewModel.confidence > 0 {
                VStack(alignment: .leading, spacing: 16) {
                    confidenceSection
                    detectedItemsSection
                    suggestedMoviesSection
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(14)
                .padding()
            }
        }
    }

    private var confidenceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                Text("Analysis Results")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.white)
            }

            HStack {
                Text("Confidence")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))

                Spacer()

                Text(String(format: "%.0f%%", viewModel.confidence * 100))
                    .font(.system(size: 24, weight: .black))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.primaryPurple, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
        }
    }

    private var detectedItemsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                Text("Detected Items")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.white)
            }

            // Mise en valeur des éléments détectés - c'est l'élément le plus important
            ForEach(viewModel.detectedItems, id: \.self) { item in
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(item)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .white.opacity(0.95)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .lineLimit(2)
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.25),
                                    Color.white.opacity(0.18)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            Color.white.opacity(0.5),
                                            Color.white.opacity(0.3)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.5
                                )
                        )
                )
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            }

            // Validation button
            if (viewModel.analysisType == "actor" || viewModel.analysisType == "movie") &&
                !viewModel.detectedItems.isEmpty &&
                viewModel.confidence > 0.6 {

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
                    .frame(height: 52)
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
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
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
                            .shadow(color: Color(red: 0.06, green: 0.84, blue: 0.52).opacity(0.5), radius: 12, x: 0, y: 6)
                    )
                }
                .padding(.top, 12)
                .transition(.scale.combined(with: .opacity))
            }
        }
    }

    private var suggestedMoviesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "film.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                Text("Suggested Movies")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.white)
                
                if !viewModel.suggestedMovies.isEmpty {
                    Text("• \(viewModel.suggestedMovies.count)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primaryPurple, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.1))
                        )
                }
            }

            if viewModel.isLoadingMovies {
                loadingMoviesAnimation
            } else if viewModel.suggestedMovies.isEmpty {
                emptyMoviesState
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.suggestedMovies, id: \.id) { movie in
                            NavigationLink(destination: MovieDetailView(movie: movie)) {
                                VisionMovieCard(movie: movie)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
        }
    }

    private var loadingMoviesAnimation: some View {
        LoadingMoviesView()
    }

    private var emptyMoviesState: some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                Image(systemName: "film.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white.opacity(0.6))
                Text("No movies found")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
            }
            Spacer()
        }
        .frame(height: 60)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
        )
    }

    // MARK: - Info Messages
    private var infoSection: some View {
        Group {
            if let info = viewModel.infoMessage {
                HStack(spacing: 12) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primaryPurple, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text(info)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.primaryPurple.opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.primaryPurple.opacity(0.3), lineWidth: 1.5)
                        )
                )
                .padding(.horizontal, 20)
            }
        }
    }
    
    // MARK: - Error
    private var errorSection: some View {
        Group {
            if let error = viewModel.errorMessage {
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.orange, .yellow],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text(error)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.orange.opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.orange.opacity(0.3), lineWidth: 1.5)
                        )
                )
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - Validation Modal
    private var validationModal: some View {
        Group {
            if viewModel.showValidationPrompt {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 52, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.primaryPurple, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("Validate Detection")
                            .font(.system(size: 22, weight: .black))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.95)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        
                        if let actorName = viewModel.detectedActorName {
                            VStack(spacing: 8) {
                                Text("Is this detection correct?")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white.opacity(0.7))
                                    .multilineTextAlignment(.center)
                                
                                Text(actorName)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.primaryPurple, .purple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .multilineTextAlignment(.center)
                            }
                        }
                        
                        HStack(spacing: 14) {
                            Button(action: {
                                viewModel.showValidationPrompt = false
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 18, weight: .bold))
                                    Text("Cancel")
                                        .font(.system(size: 15, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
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
                                .frame(height: 52)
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
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                                        )
                                        .shadow(color: Color(red: 0.06, green: 0.84, blue: 0.52).opacity(0.5), radius: 8, x: 0, y: 4)
                                )
                            }
                        }
                    }
                    .padding(28)
                    .background(.ultraThinMaterial)
                    .cornerRadius(24)
                    .padding()
                }
            }
        }
    }
}

// MARK: - Loading Movies View Component
struct LoadingMoviesView: View {
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "film.fill")
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primaryPurple, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .animation(
                    Animation.linear(duration: 2.0)
                        .repeatForever(autoreverses: false),
                    value: isAnimating
                )
            
            HStack(spacing: 8) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.primaryPurple)
                        .frame(width: 10, height: 10)
                        .scaleEffect(isAnimating ? 1.2 : 0.8)
                        .opacity(isAnimating ? 1.0 : 0.5)
                        .animation(
                            Animation.easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(Double(index) * 0.2),
                            value: isAnimating
                        )
                }
            }
            
            Text("Loading movies...")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .frame(height: 80)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
        .onAppear {
            isAnimating = true
        }
    }
}

#Preview {
    VisionView()
}
