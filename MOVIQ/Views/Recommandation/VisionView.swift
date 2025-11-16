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
                    errorSection
                }
                .padding(.bottom, 110)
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

                Text("Vision & Analyse")
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }

            Text("Reconnais des films, acteurs et ambiances")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    // MARK: - Selector
    private var analysisTypeSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Type d'analyse")
                .font(.subheadline.bold())
                .foregroundColor(.white)
                .padding(.horizontal)

            Picker("Type", selection: $viewModel.analysisType) {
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

            Text("Sélectionne une image")
                .font(.headline)
                .foregroundColor(.white)

            Text("Appuie pour choisir une photo")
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
                Text(viewModel.selectedImage != nil ? "Changer l'image" : "Choisir une image")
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
                    Text("Analyser l'image")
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
            Text("Éléments détectés")
                .font(.subheadline.bold())
                .foregroundColor(.white)

            ForEach(viewModel.detectedItems, id: \.self) { item in
                Text("• \(item)")
                    .foregroundColor(.cyan)
            }
        }
    }

    private var suggestedMoviesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Films suggérés")
                .font(.subheadline.bold())
                .foregroundColor(.white)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.suggestedMovies.prefix(4), id: \.id) { movie in
                        VisionMovieCard(movie: movie)
                    }
                }
            }
        }
    }

    // MARK: - Error
    private var errorSection: some View {
        Group {
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.yellow)
                    .padding()
            }
        }
    }
}

#Preview {
    VisionView()
}
