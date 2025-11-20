import SwiftUI
import PhotosUI

struct VisionView: View {
    @StateObject private var viewModel = VisionViewModel()
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        ZStack {
            AnimatedBackground()
                .ignoresSafeArea()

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
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 32, height: 32)

                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }

                Text("Vision & Analysis")
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }

            Text("Recognize movies, actors, and moods")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    // MARK: - Selector
    private var analysisTypeSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Analysis Type")
                .font(.subheadline.bold())
                .foregroundColor(.white)
                .padding(.horizontal)

            Picker("Type", selection: Binding(
                get: { viewModel.analysisType },
                set: { newValue in
                    viewModel.setAnalysisType(newValue)
                }
            )) {
                ForEach(viewModel.analysisTypes, id: \.self) { type in
                    Text(type.capitalized).tag(type)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }

    // MARK: - Image Section
    private var imageSection: some View {
        VStack(spacing: 16) {
            if let image = viewModel.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 300)
                    .cornerRadius(12)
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
        VStack(spacing: 12) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 48))
                .foregroundColor(.cyan.opacity(0.6))

            Text("Select an image")
                .font(.headline)
                .foregroundColor(.white)

            Text("Tap to choose a photo")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .cornerRadius(14)
    }

    private var imagePickerButton: some View {
        PhotosPicker(selection: $selectedItem, matching: .images) {
            HStack {
                Image(systemName: "photo.badge.plus")
                Text(viewModel.selectedImage != nil ? "Change image" : "Choose an image")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .foregroundColor(.white)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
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
                } else {
                    Image(systemName: "wand.and.stars")
                    Text("Analyze image")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .foregroundColor(.white)
        .disabled(viewModel.isLoading)
        .padding(.horizontal)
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
        VStack(alignment: .leading) {
            Text("Confidence")
                .font(.subheadline.bold())
                .foregroundColor(.white)

            Text(String(format: "%.0f%%", viewModel.confidence * 100))
                .font(.title2.bold())
                .foregroundColor(.cyan)
        }
    }

    private var detectedItemsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Detected elements")
                .font(.subheadline.bold())
                .foregroundColor(.white)

            ForEach(viewModel.detectedItems, id: \.self) { item in
                Text("• \(item)")
                    .foregroundColor(.cyan)
            }

            // Validation button
            if (viewModel.analysisType == "actor" || viewModel.analysisType == "movie") &&
                !viewModel.detectedItems.isEmpty &&
                viewModel.confidence > 0.6 {

                Button(action: {
                    viewModel.showValidationPrompt = true
                }) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Confirm Detection")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(LinearGradient(colors: [.green, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                    )
                    .foregroundColor(.white)
                }
                .padding(.top, 8)
            }
        }
    }

    private var suggestedMoviesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Suggested movies")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                
                if !viewModel.suggestedMovies.isEmpty {
                    Text("(\(viewModel.suggestedMovies.count))")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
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
                Image(systemName: "film")
                    .font(.system(size: 24))
                    .foregroundColor(.white.opacity(0.5))
                Text("Aucun film trouvé")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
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
                        .font(.system(size: 18))
                        .foregroundColor(.cyan)
                    
                    Text(info)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.leading)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.cyan.opacity(0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                        )
                )
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - Error
    private var errorSection: some View {
        Group {
            if let error = viewModel.errorMessage {
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.yellow)
                    
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.leading)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.yellow.opacity(0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                        )
                )
                .padding(.horizontal)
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
                        Text("Confirm Detection")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        
                        if let actorName = viewModel.detectedActorName {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Detected:")
                                    .font(.caption.bold())
                                    .foregroundColor(.white.opacity(0.7))
                                
                                Text(actorName)
                                    .font(.headline)
                                    .foregroundColor(.cyan)
                                
                                Text("Confidence: \(viewModel.getConfidencePercentage())")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(12)
                        }
                        
                        Text("Is this correct?")
                            .foregroundColor(.white.opacity(0.7))
                        
                        HStack(spacing: 12) {
                            Button(action: {
                                viewModel.showValidationPrompt = false
                            }) {
                                Text("Cancel")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.gray.opacity(0.3))
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                            
                            Button(action: {
                                if let actorName = viewModel.detectedActorName {
                                    viewModel.validateFilmDetection(actorName: actorName)
                                }
                            }) {
                                Text("Confirm")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        LinearGradient(colors: [.green, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    )
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)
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
                .font(.system(size: 32))
                .foregroundColor(.cyan)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .animation(
                    Animation.linear(duration: 2.0)
                        .repeatForever(autoreverses: false),
                    value: isAnimating
                )
            
            HStack(spacing: 8) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.cyan)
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
            
            Text("Chargement des films...")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
            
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
