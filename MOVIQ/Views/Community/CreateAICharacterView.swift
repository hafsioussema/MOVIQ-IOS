import SwiftUI

struct CreateAICharacterView: View {
    @StateObject private var viewModel = AICharacterCreateViewModel()
    @State private var navigateToChat = false
    @State private var createdCharacterId: String?
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                Text("Create AI Character")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Choose a movie or series and name your AI character.")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                
                movieSearchSection
                characterNameField
                
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                }
                
                Spacer()
                
                Button {
                    Task {
                        do {
                            let character = try await viewModel.createCharacter()
                            createdCharacterId = character.id
                            navigateToChat = true
                        } catch {
                            // errorMessage already set in viewModel
                        }
                    }
                } label: {
                    HStack {
                        if viewModel.isCreating {
                            ProgressView()
                                .tint(.white)
                        }
                        Text("Create & Start Chatting")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#8B5CF6"), Color(hex: "#6D28D9")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .foregroundColor(.white)
                }
                .disabled(!viewModel.canCreate)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
            
            NavigationLink(
                "",
                destination: destinationChatView,
                isActive: $navigateToChat
            )
            .hidden()
        }
        .navigationTitle("Create AI Character")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var destinationChatView: some View {
        Group {
            if let id = createdCharacterId {
                AICharacterChatView(characterId: id)
            } else {
                EmptyView()
            }
        }
    }
    
    private var movieSearchSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Source movie or series")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 0) {
                TextField("Search TMDb...", text: $viewModel.movieSearchQuery)
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(10)
                    .onChange(of: viewModel.movieSearchQuery) { newValue in
                        viewModel.onMovieSearchQueryChange(newValue)
                    }
                
                if viewModel.showMovieDropdown && !viewModel.movieSearchResults.isEmpty {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(viewModel.movieSearchResults, id: \.id) { movie in
                                Button {
                                    viewModel.selectMovie(movie)
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(movie.title)
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(.white)
                                            if let date = movie.releaseDate {
                                                Text(String(date.prefix(4)))
                                                    .font(.system(size: 12))
                                                    .foregroundColor(.white.opacity(0.7))
                                            }
                                        }
                                        Spacer()
                                    }
                                    .padding(8)
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 200)
                }
            }
            
            if let movie = viewModel.selectedMovie {
                Text("Selected: \(movie.title)")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
    
    private var characterNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Character name")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            TextField("e.g. Sherlock Holmes", text: $viewModel.characterName)
                .foregroundColor(.white)
                .padding(10)
                .background(Color.white.opacity(0.08))
                .cornerRadius(10)
        }
    }
}
