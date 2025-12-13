import Foundation
import Combine

enum MemeListState {
    case loading
    case success([Meme], hasMore: Bool)
    case error(String)
}

enum MemeGenerateState: Equatable {
    case idle
    case loading
    case success(Meme)
    case error(String)
    
    static func == (lhs: MemeGenerateState, rhs: MemeGenerateState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading):
            return true
        case (.success(let lhsMeme), .success(let rhsMeme)):
            return lhsMeme.id == rhsMeme.id
        case (.error(let lhsMsg), .error(let rhsMsg)):
            return lhsMsg == rhsMsg
        default:
            return false
        }
    }
}

@MainActor
class MemeViewModel: ObservableObject {
    @Published var communityState: MemeListState = .loading
    @Published var myMemesState: MemeListState = .loading
    @Published var generateState: MemeGenerateState = .idle
    @Published var templates: [MemeTemplate] = []
    @Published var selectedTemplate: MemeTemplate?
    @Published var searchResults: [TmdbContent] = []
    @Published var isSearching = false
    @Published var selectedContent: TmdbContent?
    
    private var communityMemes: [Meme] = []
    private var myMemes: [Meme] = []
    private var communityPage = 1
    private var myMemesPage = 1
    
    private let service = MemeService.shared
    
    init() {
        Task {
            await loadCommunityMemes()
            await loadTemplates()
        }
    }
    
    func loadCommunityMemes(refresh: Bool = false) async {
        if refresh {
            communityPage = 1
            communityMemes = []
        }
        
        if communityMemes.isEmpty {
            communityState = .loading
        }
        
        do {
            let result = try await service.getCommunityMemes(page: communityPage)
            communityMemes.append(contentsOf: result.memes)
            communityState = .success(communityMemes, hasMore: result.hasMore)
            if result.hasMore { communityPage += 1 }
        } catch {
            communityState = .error("Failed to load memes")
        }
    }
    
    func loadMyMemes(refresh: Bool = false) async {
        if refresh {
            myMemesPage = 1
            myMemes = []
        }
        
        if myMemes.isEmpty {
            myMemesState = .loading
        }
        
        do {
            let result = try await service.getMyMemes(page: myMemesPage)
            myMemes.append(contentsOf: result.memes)
            myMemesState = .success(myMemes, hasMore: result.hasMore)
            if result.hasMore { myMemesPage += 1 }
        } catch {
            myMemesState = .error("Failed to load memes")
        }
    }
    
    func loadTemplates() async {
        do {
            templates = try await service.getTemplates()
        } catch {
            print("Failed to load templates: \(error)")
        }
    }
    
    func selectTemplate(_ template: MemeTemplate) {
        selectedTemplate = template
    }
    
    func clearSelectedTemplate() {
        selectedTemplate = nil
    }
    
    func searchTmdbContent(query: String) async {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        
        isSearching = true
        do {
            let result = try await service.searchTmdbContent(query: query)
            searchResults = result.results
        } catch {
            print("Search failed: \(error)")
            searchResults = []
        }
        isSearching = false
    }
    
    func selectContent(_ content: TmdbContent) {
        selectedContent = content
    }
    
    func clearSelectedContent() {
        selectedContent = nil
        searchResults = []
    }
    
    func generateAiMeme(tmdbId: Int, tmdbType: String, templateId: String, tone: String? = nil) async {
        if generateState == .loading { return }
        generateState = .loading
        
        do {
            let meme = try await service.generateAiMeme(
                tmdbId: tmdbId,
                tmdbType: tmdbType,
                templateId: templateId,
                tone: tone
            )
            generateState = .success(meme)
            // Meme will be prepended by onChange handler in UI
        } catch {
            generateState = .error("Failed to generate meme")
        }
    }
    
    func uploadManualMeme(image: Data, templateId: String, templateName: String, captions: [String: String]) async {
        if generateState == .loading { return }
        generateState = .loading
        
        do {
            // 1. Upload Image
            let filename = "manual_meme_\(Int(Date().timeIntervalSince1970)).png"
            let response = try await APIService.shared.uploadImage(endpoint: "/memes/create-manual-offline", data: image, filename: filename)
            
            guard let memeUrl = response["memeUrl"] else {
                generateState = .error("Failed to get meme URL from upload")
                return
            }
            
            // 2. Create Meme Record
            let request = CreateManualMemeRequest(
                tmdbId: selectedContent?.id ?? 0,
                tmdbType: selectedContent?.media_type ?? "movie",
                title: selectedContent?.displayTitle ?? "Manual Meme",
                posterPath: selectedContent?.poster_path, // Could be null
                templateId: templateId,
                templateName: templateName,
                captions: captions,
                memeUrl: memeUrl,
                isPublic: true
            )
            
            let meme = try await service.createManualMeme(request: request)
            generateState = .success(meme)
            // Meme will be prepended by onChange handler in UI
            
        } catch {
            print("Error creating manual meme: \(error)")
            generateState = .error("Failed to create meme: \(error.localizedDescription)")
        }
    }
    
    // Kept for backward compatibility if needed, but primarily used internally now via upload flow
    func createManualMeme(request: CreateManualMemeRequest) async {
        if generateState == .loading { return }
        generateState = .loading
        
        do {
            let meme = try await service.createManualMeme(request: request)
            generateState = .success(meme)
            // Meme will be prepended by onChange handler in UI
        } catch {
            generateState = .error("Failed to create meme")
        }
    }
    
    func likeMeme(_ memeId: String) {
        Task {
            _ = try? await service.likeMeme(memeId: memeId)
        }
    }
    
    func shareMeme(_ memeId: String) {
        Task {
            _ = try? await service.shareMeme(memeId: memeId)
        }
    }
    
    func prependNewMeme(_ meme: Meme) {
        // 1. Add to My Memes
        if !myMemes.contains(where: { $0._id == meme._id }) {
            myMemes.insert(meme, at: 0)
            if case .success(_, let hasMore) = myMemesState {
                myMemesState = .success(myMemes, hasMore: hasMore)
            } else {
                myMemesState = .success(myMemes, hasMore: true)
            }
        }
        
        // 2. Add to Community Memes (if public)
        if meme.isPublic && !communityMemes.contains(where: { $0._id == meme._id }) {
            communityMemes.insert(meme, at: 0)
            if case .success(_, let hasMore) = communityState {
                communityState = .success(communityMemes, hasMore: hasMore)
            } else {
                communityState = .success(communityMemes, hasMore: true)
            }
        }
    }
    
    func resetGenerateState() {
        generateState = .idle
    }
}
