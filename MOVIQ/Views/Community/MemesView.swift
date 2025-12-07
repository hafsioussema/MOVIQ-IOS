import SwiftUI
import Photos

struct MemesView: View {
    @StateObject private var viewModel = MemeViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    @State private var showCreateSheet = false
    @State private var showContentPicker = false
    @State private var showTemplateSheet = false
    @State private var showMemeEditor = false
    @State private var selectedTemplateForEditor: MemeTemplate?
    @State private var createMode: String? = nil
    @State private var createdMemeId: String? // Track ID to prevent duplicate showing
    @State private var expandedMeme: Meme?
    @State private var searchQuery = ""

    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    
                    Spacer()
                    
                    Text("Memes")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Invisible spacer for balance
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                // Tabs
                HStack(spacing: 12) {
                    TabButton(title: "Community", isSelected: selectedTab == 0) { selectedTab = 0 }
                    TabButton(title: "My Memes", isSelected: selectedTab == 1) { selectedTab = 1 }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                // Content
                ZStack {
                    TabView(selection: $selectedTab) {
                        MemeGridView(
                            state: viewModel.communityState,
                            onLoadMore: { Task { await viewModel.loadCommunityMemes() } },
                            onRefresh: { Task { await viewModel.loadCommunityMemes(refresh: true) } },
                            onLike: viewModel.likeMeme,
                            onShare: viewModel.shareMeme,
                            onMemeClick: { expandedMeme = $0 }
                        )
                        .tag(0)
                        
                        MemeGridView(
                            state: viewModel.myMemesState,
                            onLoadMore: { Task { await viewModel.loadMyMemes() } },
                            onRefresh: { Task { await viewModel.loadMyMemes(refresh: true) } },
                            onLike: viewModel.likeMeme,
                            onShare: viewModel.shareMeme,
                            onMemeClick: { expandedMeme = $0 }
                        )
                        .tag(1)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .onChange(of: selectedTab) { _, newTab in
                        if newTab == 1 {
                            Task { await viewModel.loadMyMemes() }
                        }
                    }
                    
                    // FAB on BOTH tabs
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button(action: { showCreateSheet = true }) {
                                Image(systemName: "plus")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(20)
                                    .background(
                                        LinearGradient(
                                            colors: [Color(hex: "#8B5CF6"), Color(hex: "#EC4899")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .clipShape(Circle())
                                    .shadow(color: Color(hex: "#8B5CF6").opacity(0.5), radius: 16, y: 8)
                            }
                            .padding(24)
                        }
                    }
                }
            }
            
            // Loading overlay
            if case .loading = viewModel.generateState {
                Color.black.opacity(0.7).ignoresSafeArea()
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#8B5CF6")))
                        .scaleEffect(1.5)
                    Text("Creating your meme...")
                        .foregroundColor(.white)
                }
            }
        }
        .navigationBarHidden(true)
        .onChange(of: selectedTab) { _, newValue in
            if newValue == 1 {
                Task { await viewModel.loadMyMemes() }
            }
        }
        .sheet(isPresented: $showCreateSheet) {
            CreateMemeSheet(
                onAiGenerate: {
                    createMode = "ai"
                    showCreateSheet = false
                    showContentPicker = true
                },
                onManualCreate: {
                    // Skip content picker for manual mode - go directly to template
                    createMode = "manual"
                    showCreateSheet = false
                    showTemplateSheet = true
                }
            )
            .presentationDetents([.height(250)])
        }
        .sheet(isPresented: $showContentPicker) {
            ContentPickerSheet(
                searchQuery: $searchQuery,
                searchResults: viewModel.searchResults,
                isSearching: viewModel.isSearching,
                onSearch: { query in
                    Task { await viewModel.searchTmdbContent(query: query) }
                },
                onSelect: { content in
                    viewModel.selectContent(content)
                    showContentPicker = false
                    showTemplateSheet = true
                },
                onDismiss: {
                    showContentPicker = false
                    viewModel.clearSelectedContent()
                    searchQuery = ""
                }
            )
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showTemplateSheet) {
            TemplatePickerSheet(
                templates: viewModel.templates,
                onSelect: { template in
                    showTemplateSheet = false
                    if createMode == "ai" {
                        if let content = viewModel.selectedContent {
                            Task {
                                await viewModel.generateAiMeme(
                                    tmdbId: content.id,
                                    tmdbType: content.media_type,
                                    templateId: template.id,
                                    tone: "funny"
                                )
                                viewModel.clearSelectedContent()
                            }
                        }
                    } else {
                        // Manual mode - go directly to editor without content
                        selectedTemplateForEditor = template
                        showMemeEditor = true
                    }
                }
            )
            .presentationDetents([.large])
        }
        .onChange(of: viewModel.generateState) { _, newState in
            if case .success(let meme) = newState {
                // Ensure we don't process the same meme twice if state bounces
                guard meme._id != createdMemeId else { return }
                createdMemeId = meme._id

                // Prepend new meme to list
                viewModel.prependNewMeme(meme)
                
                // Only show fullscreen for AI created memes
                if createMode == "ai" {
                    expandedMeme = meme
                } else {
                    // For manual, just refresh the list
                    Task { await viewModel.loadMyMemes(refresh: true) }
                }
                
                viewModel.resetGenerateState()
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { expandedMeme != nil },
            set: { if !$0 { expandedMeme = nil } }
        )) {
            if let meme = expandedMeme {
                FullscreenMemeViewer(
                    meme: meme,
                    onDismiss: { expandedMeme = nil },
                    onLike: { viewModel.likeMeme(meme._id) },
                    onShare: { viewModel.shareMeme(meme._id) }
                )
            }
        }
        .fullScreenCover(isPresented: $showMemeEditor) {
            if let template = selectedTemplateForEditor {
                ManualMemeEditorView(
                    viewModel: viewModel,
                    template: template
                )
            }
        }
    }
}

// MARK: - Fullscreen Meme Viewer
private struct FullscreenMemeViewer: View {
    let meme: Meme
    let onDismiss: () -> Void
    let onLike: () -> Void
    let onShare: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()
            
            VStack {
                // Close button
                HStack {
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Circle().fill(Color.white.opacity(0.2)))
                    }
                    .padding()
                }
                
                Spacer()
                
                // Meme Image
                AsyncImage(url: URL(string: meme.fullMemeUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding(16)
                } placeholder: {
                    ProgressView()
                }
                
                Spacer()
                
                // Actions
                HStack(spacing: 60) {
                    // Share Image
                    VStack(spacing: 8) {
                        ShareLink(item: URL(string: meme.fullMemeUrl)!) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 28))
                                .foregroundColor(.white)
                        }
                        .simultaneousGesture(TapGesture().onEnded { _ in onShare() })
                        Text("Share")
                            .foregroundColor(.white)
                            .font(.system(size: 12))
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
}



// MARK: - Meme Grid View
private struct MemeGridView: View {
    let state: MemeListState
    let onLoadMore: () -> Void
    let onRefresh: () -> Void
    let onLike: (String) -> Void
    let onShare: (String) -> Void
    let onMemeClick: (Meme) -> Void
    
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        switch state {
        case .loading:
            VStack {
                Spacer()
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#8B5CF6")))
                Spacer()
            }
            
        case .error(let message):
            VStack(spacing: 16) {
                Text("😔").font(.system(size: 48))
                Text(message).foregroundColor(.gray)
                Button("Retry") { onRefresh() }
                    .foregroundColor(Color(hex: "#8B5CF6"))
            }
            
        case .success(let memes, _):
            if memes.isEmpty {
                VStack(spacing: 16) {
                    Text("😂").font(.system(size: 64))
                    Text("No memes yet")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                    Text("Be the first to create one!")
                        .foregroundColor(.gray)
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(memes) { meme in
                            MemeCardView(
                                meme: meme,
                                onLike: onLike,
                                onShare: onShare,
                                onClick: { onMemeClick(meme) }
                            )
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 80) // Space for FAB
                }
                .refreshable { onRefresh() }
            }
        }
    }
}

// MARK: - Tab Button
private struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .bold : .regular))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "#8B5CF6"), Color(hex: "#EC4899")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(isSelected ? 1 : 0)
                )
        )
    }
}

// MARK: - Meme Card View
private struct MemeCardView: View {
    let meme: Meme
    let onLike: (String) -> Void
    let onShare: (String) -> Void
    let onClick: () -> Void
    
    var body: some View {
        Button(action: onClick) {
            VStack(alignment: .leading, spacing: 0) {
                AsyncImage(url: URL(string: meme.fullMemeUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(1, contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color(hex: "#12121A"))
                        .aspectRatio(1, contentMode: .fill)
                        .overlay(ProgressView())
                }
                .clipped()
                .clipShape(RoundedCorner(radius: 16, corners: [.topLeft, .topRight]))
                
                VStack(alignment: .leading, spacing: 10) {
                    Text(meme.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    HStack {
                        Spacer()
                        
                        ShareLink(item: URL(string: meme.fullMemeUrl)!) {
                            HStack(spacing: 6) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 12))
                                Text("Share")
                                    .font(.system(size: 12, weight: .medium))
                            }
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Capsule())
                        }
                        .simultaneousGesture(TapGesture().onEnded { onShare(meme._id) })
                    }
                }
                .padding(12)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
             RoundedRectangle(cornerRadius: 16)
                 .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.2), radius: 8, y: 4)
    }
}

// MARK: - Create Meme Sheet
private struct CreateMemeSheet: View {
    let onAiGenerate: () -> Void
    let onManualCreate: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Create Meme")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 24)
            
            Button(action: onAiGenerate) {
                HStack {
                    Image(systemName: "sparkles")
                    VStack(alignment: .leading) {
                        Text("Generate with AI")
                            .font(.system(size: 16, weight: .semibold))
                        Text("AI creates funny captions")
                            .font(.system(size: 12))
                            .opacity(0.8)
                    }
                    Spacer()
                }
                .foregroundColor(.white)
                .padding(16)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#8B5CF6"), Color(hex: "#EC4899")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
            }
            .padding(.horizontal, 20)
            
            Button(action: onManualCreate) {
                HStack {
                    Image(systemName: "pencil")
                    VStack(alignment: .leading) {
                        Text("Create Manually")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Write your own captions")
                            .font(.system(size: 12))
                            .opacity(0.6)
                    }
                    Spacer()
                }
                .foregroundColor(.white)
                .padding(16)
                .background(Color(hex: "#12121A"))
                .cornerRadius(16)
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
        .background(Color(hex: "#0A0A0F").ignoresSafeArea())
    }
}

// MARK: - Template Picker Sheet
private struct TemplatePickerSheet: View {
    let templates: [MemeTemplate]
    let onSelect: (MemeTemplate) -> Void
    
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Pick a Template")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.top, 24)
            
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(templates) { template in
                        Button(action: { onSelect(template) }) {
                            VStack(spacing: 4) {
                                AsyncImage(url: URL(string: template.url)) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(1, contentMode: .fill)
                                } placeholder: {
                                    Rectangle().fill(Color(hex: "#12121A"))
                                }
                                .aspectRatio(1, contentMode: .fit)
                                .cornerRadius(12)
                                
                                Text(template.name)
                                    .font(.system(size: 10))
                                    .foregroundColor(.gray)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .background(Color(hex: "#0A0A0F").ignoresSafeArea())
    }
}


#Preview {
    MemesView()
}
