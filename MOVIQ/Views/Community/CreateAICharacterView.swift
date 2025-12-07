import SwiftUI

struct CreateAICharacterView: View {
    @StateObject private var viewModel = AICharacterCreateViewModel()
    @State private var navigateToChat = false
    @State private var createdCharacterId: String?
    @Environment(\.presentationMode) var presentationMode
    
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
                
                if let urlString = viewModel.heroImageUrl, let url = URL(string: urlString) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ZStack {
                            Color.white.opacity(0.08)
                            ProgressView()
                                .tint(.white)
                        }
                    }
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    ZStack {
                        Color.white.opacity(0.08)
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.3))
                    }
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                
                movieSearchSection
                characterSelectionSection
                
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
                            // Dismiss the create view after a short delay to allow navigation
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                presentationMode.wrappedValue.dismiss()
                            }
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
            
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            
            // Selected Movie Card
            if let movie = viewModel.selectedMovie {
                HStack(spacing: 12) {
                    if let poster = movie.poster, let url = URL(string: poster) {
                        AsyncImage(url: url) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Color.gray
                        }
                        .frame(width: 60, height: 85)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    } else {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 60, height: 85)
                            .overlay(Text("🎬").font(.system(size: 24)))
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(movie.name)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(2)
                        
                        Text((movie.type ?? "").capitalized)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                    
                    Button(action: { viewModel.clearMovieSelection() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                .padding(14)
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            }
            
            // Search Bar (Only show if no movie selected)
            if viewModel.selectedMovie == nil {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.5))
                    
                    TextField("", text: Binding(
                        get: { viewModel.movieSearchQuery },
                        set: { viewModel.onMovieSearchQueryChange($0) }
                    ), prompt: Text("Search movies or series...").foregroundColor(.white.opacity(0.7)))
                    .foregroundColor(.white)
                    .font(.system(size: 15))
                    
                    if !viewModel.movieSearchQuery.isEmpty {
                        Button(action: { viewModel.clearMovieSelection() }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                    
                    if viewModel.isSearchingMovies {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.8)
                    }
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            }
            
            // Search Results Dropdown
            if viewModel.showMovieDropdown && !viewModel.movieSearchResults.isEmpty {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(viewModel.movieSearchResults, id: \.id) { movie in
                            Button {
                                viewModel.selectMovie(movie)
                            } label: {
                                HStack(spacing: 12) {
                                    if let poster = movie.poster, let url = URL(string: poster) {
                                        AsyncImage(url: url) { image in
                                            image.resizable().aspectRatio(contentMode: .fill)
                                        } placeholder: {
                                            Color.gray
                                        }
                                        .frame(width: 40, height: 60)
                                        .clipShape(RoundedRectangle(cornerRadius: 6))
                                    } else {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.gray.opacity(0.3))
                                            .frame(width: 40, height: 60)
                                            .overlay(Text("🎬").font(.system(size: 20)))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(movie.name)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(.white)
                                        Text((movie.type ?? "").capitalized)
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    Spacer()
                                }
                                .padding(12)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            if movie.id != viewModel.movieSearchResults.last?.id {
                                Divider().background(Color.white.opacity(0.1))
                            }
                        }
                    }
                }
                .frame(maxHeight: 250)
                .background(Color(hex: "#2A2A2A"))
                .cornerRadius(12)
            }
        }
    }
    
    private var characterSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Select character")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            
            if viewModel.isLoadingCharacters {
                HStack {
                    ProgressView()
                        .tint(.white)
                    Text("Loading characters...")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            } else if !viewModel.characters.isEmpty {
                ZStack(alignment: .bottom) {
                    // Dropdown list (appears above)
                    if viewModel.showCharacterDropdown {
                        VStack(spacing: 0) {
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 0) {
                                    ForEach(viewModel.characters, id: \.id) { character in
                                        Button {
                                            viewModel.selectCharacter(character)
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                                viewModel.showCharacterDropdown = false
                                            }
                                        } label: {
                                            HStack(spacing: 12) {
                                                if let imageUrl = character.image, let url = URL(string: imageUrl) {
                                                    AsyncImage(url: url) { image in
                                                        image.resizable().aspectRatio(contentMode: .fill)
                                                    } placeholder: {
                                                        Color.gray.opacity(0.3)
                                                    }
                                                    .frame(width: 40, height: 40)
                                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                                } else {
                                                    ZStack {
                                                        Color.white.opacity(0.08)
                                                        Image(systemName: "person")
                                                            .foregroundColor(.white.opacity(0.7))
                                                    }
                                                    .frame(width: 40, height: 40)
                                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                                }
                                                
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(character.name ?? "Unknown")
                                                        .font(.system(size: 14, weight: .medium))
                                                        .foregroundColor(.white)
                                                    if let role = character.role, !role.isEmpty {
                                                        Text(role)
                                                            .font(.system(size: 12))
                                                            .foregroundColor(.white.opacity(0.7))
                                                    }
                                                }
                                                
                                                Spacer()
                                                
                                                if viewModel.selectedCharacter?.id == character.id {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .foregroundColor(Color(hex: "#8B5CF6"))
                                                        .font(.system(size: 18))
                                                }
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 10)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                        
                                        if character.id != viewModel.characters.last?.id {
                                            Divider()
                                                .background(Color.white.opacity(0.1))
                                                .padding(.horizontal, 12)
                                        }
                                    }
                                }
                                .padding(.vertical, 8)
                            }
                            .frame(maxHeight: 280)
                        }
                        .background(Color(hex: "#2A2A2A"))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: -5)
                        .offset(y: -60)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                    
                    // Selected character display or placeholder (always visible)
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.showCharacterDropdown.toggle()
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if let selected = viewModel.selectedCharacter {
                                // Show selected character
                                if let imageUrl = selected.image, let url = URL(string: imageUrl) {
                                    AsyncImage(url: url) { image in
                                        image.resizable().aspectRatio(contentMode: .fill)
                                    } placeholder: {
                                        Color.gray.opacity(0.3)
                                    }
                                    .frame(width: 40, height: 40)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                } else {
                                    ZStack {
                                        Color.white.opacity(0.08)
                                        Image(systemName: "person")
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    .frame(width: 40, height: 40)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(selected.name ?? "Unknown")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white)
                                    if let role = selected.role, !role.isEmpty {
                                        Text(role)
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                }
                            } else {
                                // Placeholder
                                Image(systemName: "person.circle")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white.opacity(0.5))
                                
                                Text("Choose a character...")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                            
                            Spacer()
                            
                            Image(systemName: viewModel.showCharacterDropdown ? "chevron.up" : "chevron.down")
                                .foregroundColor(.white.opacity(0.5))
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            } else if viewModel.selectedMovie != nil {
                Text("No characters found for this title.")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}
