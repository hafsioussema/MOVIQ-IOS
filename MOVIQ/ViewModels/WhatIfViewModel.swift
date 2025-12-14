import Foundation
import AVFoundation
import Combine

enum WhatIfState: Equatable {
    case idle
    case loading
    case success(WhatIfResponse)
    case error(String)
    
    static func == (lhs: WhatIfState, rhs: WhatIfState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading):
            return true
        case (.success(let lhsResponse), .success(let rhsResponse)):
            return lhsResponse.id == rhsResponse.id
        case (.error(let lhsMessage), .error(let rhsMessage)):
            return lhsMessage == rhsMessage
        default:
            return false
        }
    }
}

enum AudioPlaybackState {
    case idle
    case playingNarration
    case playingPreview(String) // choiceId
}

enum WhatIfTab {
    case create
    case saved
}

@MainActor
class WhatIfViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var state: WhatIfState = .idle
    @Published var showName: String = ""
    @Published var whatIfPrompt: String = ""
    @Published var audioState: AudioPlaybackState = .idle
    @Published var storyHistory: [WhatIfResponse] = []
    @Published var stories: [SavedScenario] = []
    @Published var currentTab: WhatIfTab = .create
    
    // MARK: - Private Properties
    private let service = WhatIfService.shared
    private let synthesizer = AVSpeechSynthesizer()
    private var audioPlayer: AVPlayer?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Actions
    func generate() {
        guard !showName.isEmpty, whatIfPrompt.count >= 10 else {
            state = .error("Please enter both show name and your what-if question (min 10 chars)")
            return
        }
        
        Task {
            state = .loading
            stopAudio()
            
            do {
                let response = try await service.generate(showName: showName, whatIfPrompt: whatIfPrompt)
                storyHistory = [response]
                state = .success(response)
                // Auto-play narration
                playNarration(response: response)
            } catch {
                state = .error("Failed to generate scenario. Please try again.")
                print("❌ What-If generation error: \(error)")
            }
        }
    }
    
    func chooseOption(_ choice: WhatIfChoice) {
        guard case .success(let currentResponse) = state,
              let choiceId = choice.id else { return }
        
        Task {
            state = .loading
            stopAudio()
            
            do {
                let response = try await service.continueStory(
                    whatIfId: currentResponse.whatIfId,
                    chosenId: choiceId
                )
                storyHistory.append(response)
                state = .success(response)
                // Auto-play narration
                playNarration(response: response)
            } catch {
                state = .error("Failed to continue story. Please try again.")
                print("❌ What-If continuation error: \(error)")
            }
        }
    }
    
    func fetchStories() {
        Task {
            do {
                stories = try await service.fetchSavedStories()
            } catch {
                print("❌ Failed to fetch stories: \(error)")
            }
        }
    }
    
    func resumeStory(_ story: SavedScenario) {
        if let response = story.lastResponse {
            state = .success(response)
            storyHistory = [response]
        } else {
            // Fallback if lastResponse is missing - maybe fetch details or error
            // For now, let's treat it as error or just ignore
            print("⚠️ Story has no last response to resume from")
            // Optionally fetch full story details from a new endpoint `GET /whatif/:id` if we implemented it
        }
    }
    
    func playNarration(response: WhatIfResponse) {
        stopAudio()
        audioState = .playingNarration
        
        let url = response.audio.narration
        
        // Ensure we properly encode URL if needed
        guard let encodedUrlString = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let audioUrl = URL(string: encodedUrlString) else {
            // Fallback for invalid URL
            speak(text: response.scene) {
                self.audioState = .idle
            }
            return
        }
        
        if url.lowercased().hasSuffix(".mp3") {
            // Play using AVPlayer
            let playerItem = AVPlayerItem(url: audioUrl)
            audioPlayer = AVPlayer(playerItem: playerItem)
            
            // Observe completion
            NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: playerItem, queue: .main) { [weak self] _ in
                self?.audioState = .idle
                self?.audioPlayer = nil
            }
            
            audioPlayer?.play()
        } else {
            // Fallback to TTS text fetching logic
            Task {
                do {
                    // Try to fetch narration text from URL
                    let narrationText = try await service.fetchNarrationText(from: url)
                    speak(text: narrationText) {
                        self.audioState = .idle
                    }
                } catch {
                    // Fallback: speak the scene description
                    speak(text: response.scene) {
                        self.audioState = .idle
                    }
                }
            }
        }
    }
    
    func playChoicePreview(_ choice: WhatIfChoice) {
        guard let choiceId = choice.id,
              let previewLine = choice.previewLine else { return }
        
        stopAudio()
        audioState = .playingPreview(choiceId)
        
        speak(text: previewLine) {
            self.audioState = .idle
        }
    }
    
    func stopAudio() {
        synthesizer.stopSpeaking(at: .immediate)
        audioPlayer?.pause()
        audioPlayer = nil
        // Remove observers if possible, but weak self in closure handles nil self safely.
        // For distinct cleanup we'd need to keep token but one-off is okay for this scope.
        audioState = .idle
    }
    
    func reset() {
        stopAudio()
        state = .idle
        showName = ""
        whatIfPrompt = ""
        storyHistory = []
    }
    
    // MARK: - Private Methods
    private func speak(text: String, completion: @escaping () -> Void) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.48
        utterance.pitchMultiplier = 0.95
        
        // Use a delegate wrapper or dispatch after estimated time
        // For simplicity, we'll estimate completion
        let estimatedDuration = Double(text.count) / 15.0 // Approximate
        DispatchQueue.main.asyncAfter(deadline: .now() + estimatedDuration) {
            completion()
        }
        
        synthesizer.speak(utterance)
    }
}
