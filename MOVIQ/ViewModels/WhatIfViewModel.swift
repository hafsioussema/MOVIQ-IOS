import Foundation
import AVFoundation
import Combine

enum WhatIfState {
    case idle
    case loading
    case success(WhatIfResponse)
    case error(String)
}

enum AudioPlaybackState {
    case idle
    case playingNarration
    case playingPreview(String) // choiceId
}

@MainActor
class WhatIfViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var state: WhatIfState = .idle
    @Published var showName: String = ""
    @Published var whatIfPrompt: String = ""
    @Published var audioState: AudioPlaybackState = .idle
    @Published var storyHistory: [WhatIfResponse] = []
    
    // MARK: - Private Properties
    private let service = WhatIfService.shared
    private let synthesizer = AVSpeechSynthesizer()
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
        guard case .success(let currentResponse) = state else { return }
        
        Task {
            state = .loading
            stopAudio()
            
            do {
                let response = try await service.continueStory(
                    whatIfId: currentResponse.whatIfId,
                    chosenId: choice.id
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
    
    func playNarration(response: WhatIfResponse) {
        stopAudio()
        audioState = .playingNarration
        
        Task {
            do {
                // Try to fetch narration text from URL
                let narrationText = try await service.fetchNarrationText(from: response.audio.narration)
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
    
    func playChoicePreview(_ choice: WhatIfChoice) {
        stopAudio()
        audioState = .playingPreview(choice.id)
        
        speak(text: choice.previewLine) {
            self.audioState = .idle
        }
    }
    
    func stopAudio() {
        synthesizer.stopSpeaking(at: .immediate)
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
