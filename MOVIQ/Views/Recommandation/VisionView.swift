import SwiftUI
import PhotosUI

struct VisionView: View {
    @StateObject private var viewModel = VisionViewModel()
    @State private var selectedItem: PhotosPickerItem?
    @State private var showingImagePicker = false
    @State private var selectedAnalysisType: String = "ambiance"
    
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
    
    private var backgroundGradient: some View {
        AnimatedBackground()
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color.white.opacity(0.15), Color.white.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 32, height: 32)
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(LinearGradient(colors: [.white, .white.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
                Text("Vision & Analyse")
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }
            Text("Reconnais des films et des ambiances")
                .font(.caption)
                .foregroundColor(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }
    
    private var analysisTypeSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Type d'analyse")
                .font(.subheadline)
                .fontWeight(.semibold)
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
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
            .onChange(of: viewModel.analysisType) { newType in
                print("📱 iOS: Analysis type changed to: \(newType)")
            }
        }
        .padding()
    }
    
    private var imageSection: some View {
        VStack(spacing: 16) {
            if let image = viewModel.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 300)
                    .cornerRadius(12)
                    .clipped()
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
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
        .padding()
    }
    
    private var emptyImageState: some View {
        VStack(spacing: 12) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 48))
                .foregroundColor(.cyan.opacity(0.5))
            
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
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
        .padding()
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
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(colors: [Color.blue.opacity(0.96), Color.cyan.opacity(0.95)], startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .foregroundColor(.white)
            .shadow(color: Color.blue.opacity(0.18), radius: 10, x: 0, y: 6)
            .cornerRadius(12)
        }
        .onChange(of: selectedItem) { newItem in
            Task {
                if let newItem = newItem, let data = try? await newItem.loadTransferable(type: Data.self) {
                    if let uiImage = UIImage(data: data) {
                        await MainActor.run {
                            viewModel.analyzeImage(uiImage, analysisType: viewModel.analysisType)
                        }
                    }
                }
            }
        }
    }
    
    private var analyzeButton: some View {
        Button(action: {
            if let image = viewModel.selectedImage {
                print("📱 iOS: Analyze button clicked - Type: \(viewModel.analysisType)")
                viewModel.analyzeImage(image, analysisType: viewModel.analysisType)
            }
        }) {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                } else {
                    Image(systemName: "wand.and.stars")
                    Text("Analyser l'image")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(colors: [Color.orange.opacity(0.98), Color.red.opacity(0.95)], startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .foregroundColor(.white)
            .shadow(color: Color.orange.opacity(0.2), radius: 10, x: 0, y: 6)
            .cornerRadius(12)
        }
        .disabled(viewModel.isLoading)
    }
    
    private var analysisResults: some View {
        Group {
            if viewModel.confidence > 0 {
                VStack(alignment: .leading, spacing: 16) {
                    confidenceSection
                    ambianceChips
                    detectedItemsSection
                    suggestedMoviesSection
                    compareButton
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(14)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
                .padding()
            }
        }
    }
    
    private var confidenceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Confidence Score")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                    Text(String(format: "%.0f%%", viewModel.confidence * 100))
                        .font(.headline)
                        .foregroundColor(.cyan)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geometry.size.width * viewModel.confidence)
                }
            }
            .frame(height: 8)
            
            Text(viewModel.confidence > 0.8 ? "High confidence match" : viewModel.confidence > 0.5 ? "Good match" : "Low confidence")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
    }
    
    private var ambianceChips: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Mood & Ambiance")
                .font(.subheadline.bold())
                .foregroundColor(.white)
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mood")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    Text(viewModel.mood.capitalized)
                        .font(.headline)
                        .foregroundColor(.cyan)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Genres")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(viewModel.analysisResult?.genres.prefix(3) ?? [], id: \.self) { genre in
                                Text(genre)
                                    .font(.caption2)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.cyan.opacity(0.2))
                                    .foregroundColor(.cyan)
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(10)
        }
    }
    
    private var detectedItemsSection: some View {
        Group {
            if !viewModel.detectedItems.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.detectedItems.count == 1 ? "Acteur détecté" : "Éléments détectés")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    // Display actor name prominently if only one actor
                    if viewModel.detectedItems.count == 1 {
                        HStack {
                            Image(systemName: "person.fill")
                                .foregroundColor(.cyan)
                            Text(viewModel.detectedItems[0])
                                .font(.headline)
                                .foregroundColor(.cyan)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.cyan.opacity(0.15))
                        .cornerRadius(10)
                    } else {
                        Wrap(spacing: 8, items: viewModel.detectedItems) { item in
                            Text(item)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.cyan.opacity(0.2))
                                .foregroundColor(.cyan)
                                .cornerRadius(6)
                        }
                    }
                }
            } else {
                // Show message when no actor detected
                VStack(alignment: .leading, spacing: 8) {
                    Text("Acteur détecté")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    HStack {
                        Image(systemName: "person.slash.fill")
                            .foregroundColor(.orange)
                        Text("Aucun acteur spécifique détecté")
                            .font(.subheadline)
                            .foregroundColor(.orange.opacity(0.9))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.15))
                    .cornerRadius(10)
                }
            }
        }
    }
    
    private var suggestedMoviesSection: some View {
        Group {
            if !viewModel.suggestedMovies.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Films suggérés")
                        .font(.subheadline)
                        .fontWeight(.semibold)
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
        }
    }
    
    
    private var compareButton: some View {
        Button(action: {
            // Compare action
        }) {
            HStack(spacing: 6) {
                Image(systemName: "arrow.left.and.right")
                Text("Compare...")
            }
            .font(.subheadline)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.cyan.opacity(0.2))
            .cornerRadius(10)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.cyan.opacity(0.3), lineWidth: 0.5))
        }
    }
    
    private var errorSection: some View {
        Group {
            if let error = viewModel.errorMessage {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.yellow)
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.yellow)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(8)
                .padding()
            }
            
            if viewModel.selectedImage != nil {
                Button(action: { viewModel.reset() }) {
                    Text("Réinitialiser")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .padding()
    }
}

// MARK: - Vision Movie Card
struct VisionMovieCard: View {
    let movie: Movie
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 90, height: 130)
                            .cornerRadius(8)
                            .clipped()
                    case .empty:
                        ProgressView()
                            .frame(width: 90, height: 130)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                    @unknown default:
                        Image(systemName: "film")
                            .frame(width: 90, height: 130)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(movie.title)
                    .font(.caption2)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .frame(width: 90)
                
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(.yellow)
                    
                    Text(String(format: "%.1f", movie.rating))
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
    }
}

// MARK: - Wrap Component (for flex layout)
struct Wrap<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let spacing: CGFloat
    let items: Data
    let content: (Data.Element) -> Content
    
    var body: some View {
        var width: CGFloat = .zero
        var height: CGFloat = .zero
        
        return ZStack(alignment: .topLeading) {
            ForEach(Array(items.enumerated()), id: \.element) { index, item in
                content(item)
                    .alignmentGuide(.leading) { d in
                        if abs(width - d.width) > UIScreen.main.bounds.width - 30 {
                            width = 0
                            height -= d.height + spacing
                        }
                        let result = width
                        width -= d.width + spacing
                        return result
                    }
                    .alignmentGuide(.top) { _ in
                        let result = height
                        return result
                    }
            }
        }
    }
}

#Preview {
    NavigationStack {
        VisionView()
    }
}
