import Foundation
import Speech
import AVFoundation

class VoiceManager: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var isPlaying = false
    @Published var recognizedText = ""
    @Published var errorMessage: String?
    
    private var audioEngine = AVAudioEngine()
    private var speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "fr-FR"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let speechSynthesizer = AVSpeechSynthesizer()
    
    override init() {
        super.init()
        speechSynthesizer.delegate = self
        requestPermissions()
    }
    
    // MARK: - Permissions
    func requestPermissions() {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    print("Speech recognition authorized")
                case .denied:
                    self?.errorMessage = "Speech recognition access denied"
                case .restricted:
                    self?.errorMessage = "Speech recognition restricted"
                case .notDetermined:
                    self?.errorMessage = "Speech recognition not determined"
                @unknown default:
                    break
                }
            }
        }
        
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            if !granted {
                DispatchQueue.main.async {
                    self.errorMessage = "Microphone access denied"
                }
            }
        }
    }
    
    // MARK: - Speech Recognition (Speech-to-Text)
    func startRecording(completion: @escaping (String) -> Void) {
        print("🎙️ START RECORDING called")
        
        // Cancel any ongoing tasks
        if recognitionTask != nil {
            print("⚠️ Cancelling existing recognition task")
            recognitionTask?.cancel()
            recognitionTask = nil
        }
        
        // Configure audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            print("🔧 Configuring audio session...")
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            print("✅ Audio session configured successfully")
        } catch {
            print("❌ Audio session error: \(error.localizedDescription)")
            errorMessage = "Failed to setup audio session: \(error.localizedDescription)"
            return
        }
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let recognitionRequest = recognitionRequest else {
            print("❌ Failed to create recognition request")
            errorMessage = "Unable to create recognition request"
            return
        }
        
        print("✅ Recognition request created")
        recognitionRequest.shouldReportPartialResults = true
        
        // Get input node
        let inputNode = audioEngine.inputNode
        print("🎤 Input node retrieved: \(inputNode)")
        
        // Start recognition task
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            var isFinal = false
            
            if let result = result {
                let text = result.bestTranscription.formattedString
                print("📝 Recognized text: \(text)")
                self?.recognizedText = text
                isFinal = result.isFinal
            }
            
            if let error = error {
                print("❌ Recognition error: \(error.localizedDescription)")
            }
            
            if error != nil || isFinal {
                print("🛑 Stopping recognition (error: \(error != nil), final: \(isFinal))")
                self?.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                
                self?.recognitionRequest = nil
                self?.recognitionTask = nil
                
                DispatchQueue.main.async {
                    self?.isRecording = false
                    if let text = self?.recognizedText, !text.isEmpty {
                        print("✅ Calling completion with: \(text)")
                        completion(text)
                    } else {
                        print("⚠️ No text recognized")
                    }
                }
            }
        }
        
        // Configure microphone input
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        print("🎚️ Recording format: \(recordingFormat)")
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        // Start audio engine
        audioEngine.prepare()
        do {
            print("🚀 Starting audio engine...")
            try audioEngine.start()
            print("✅ Audio engine started")
            DispatchQueue.main.async {
                print("✅ Setting isRecording = true")
                self.isRecording = true
                self.recognizedText = ""
            }
        } catch {
            print("❌ Failed to start audio engine: \(error.localizedDescription)")
            errorMessage = "Failed to start audio engine: \(error.localizedDescription)"
        }
    }
    
    func stopRecording() {
        audioEngine.stop()
        recognitionRequest?.endAudio()
        isRecording = false
    }
    
    // MARK: - Speech Synthesis (Text-to-Speech)
    func speak(_ text: String, voice: AVSpeechSynthesisVoice? = nil, gender: Int? = nil) {
        print("🎤 speak() called with gender: \(gender?.description ?? "nil")")
        
        // Stop any ongoing speech
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.5 // Normal speed
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        // Use specified voice, or select based on gender, or default to English
        if let voice = voice {
            utterance.voice = voice
            print("🔊 Using specified voice: \(voice.name)")
        } else if let gender = gender, gender != 0 {
            // Only use gender if it's not 0 (0 = not specified in TMDB)
            print("🔍 Gender provided: \(gender) (1=female, 2=male)")
            // Select English voice based on gender (1 = female, 2 = male)
            if let selectedVoice = getEnglishVoiceForGender(gender: gender) {
                utterance.voice = selectedVoice
                print("✅ Using gender-based voice (\(gender == 1 ? "female" : "male")): \(selectedVoice.name) (\(selectedVoice.language))")
            } else {
                // If no voice found for gender, use default but log warning
                print("❌ ERROR: No voice found for gender \(gender)! This should not happen.")
                // For female, we MUST find a female voice - don't use default male
                if gender == 1 {
                    // Try one more time with all available voices
                    let allVoices = AVSpeechSynthesisVoice.speechVoices()
                    if let femaleVoice = allVoices.first(where: { $0.gender == .female && $0.language.hasPrefix("en") }) {
                        utterance.voice = femaleVoice
                        print("✅ Found female voice in all voices: \(femaleVoice.name)")
                    } else {
                        print("❌ CRITICAL: No female voice available on device!")
                        // Last resort: try to find by name only
                        let femaleNames = ["samantha", "karen", "susan", "victoria", "kate"]
                        for name in femaleNames {
                            if let voice = allVoices.first(where: { 
                                $0.name.lowercased().contains(name.lowercased()) && $0.language.hasPrefix("en")
                            }) {
                                utterance.voice = voice
                                print("✅ Found female voice by name (last resort): \(voice.name)")
                                break
                            }
                        }
                        
                        if utterance.voice == nil {
                            utterance.voice = AVSpeechSynthesisVoice(language: "en-GB") ?? 
                                             AVSpeechSynthesisVoice(language: "en-US") ??
                                             AVSpeechSynthesisVoice(language: "en")
                        }
                    }
                } else {
                    utterance.voice = AVSpeechSynthesisVoice(language: "en-GB") ?? 
                                     AVSpeechSynthesisVoice(language: "en-US") ??
                                     AVSpeechSynthesisVoice(language: "en")
                }
            }
        } else {
            // Default to English British voice (gender is nil or 0)
            print("⚠️ No gender provided (nil or 0), using default voice")
            utterance.voice = AVSpeechSynthesisVoice(language: "en-GB") ?? 
                             AVSpeechSynthesisVoice(language: "en-US") ??
                             AVSpeechSynthesisVoice(language: "en")
            print("🔊 Using default voice: \(utterance.voice?.name ?? "unknown")")
        }
        
        print("🎙️ Final voice selected: \(utterance.voice?.name ?? "unknown") (\(utterance.voice?.language ?? "unknown")) - gender: \(utterance.voice?.gender.rawValue ?? -1)")
        speechSynthesizer.speak(utterance)
    }
    
    // Get English voice based on gender (1 = female, 2 = male)
    private func getEnglishVoiceForGender(gender: Int) -> AVSpeechSynthesisVoice? {
        let availableVoices = AVSpeechSynthesisVoice.speechVoices().filter { voice in
            voice.language.hasPrefix("en")
        }
        
        print("🎤 Looking for voice for gender: \(gender) (1=female, 2=male)")
        print("📋 Available English voices count: \(availableVoices.count)")
        for voice in availableVoices.prefix(10) {
            print("   - \(voice.name) (\(voice.language)) - gender: \(voice.gender.rawValue)")
        }
        
        if gender == 1 {
            // Female voice - STRICT: must be female, never return male
            print("🔍 Searching for FEMALE voice...")
            
            // Try by gender property first (most reliable)
            if let voice = availableVoices.first(where: { 
                $0.language == "en-GB" && $0.gender == .female 
            }) {
                print("✅ Found en-GB female voice by gender: \(voice.name)")
                return voice
            }
            if let voice = availableVoices.first(where: { 
                $0.language == "en-US" && $0.gender == .female 
            }) {
                print("✅ Found en-US female voice by gender: \(voice.name)")
                return voice
            }
            if let voice = availableVoices.first(where: { 
                $0.gender == .female 
            }) {
                print("✅ Found any female voice by gender: \(voice.name)")
                return voice
            }
            
            // Fallback: try to find by name (common female voice names - expanded list)
            let femaleVoiceNames = [
                "samantha", "karen", "susan", "victoria", "kate", "zira", "hazel",
                "sarah", "emily", "linda", "lisa", "amy", "anna", "helen", "fiona",
                "moira", "tessa", "veena", "sangeeta", "sin-ji", "yuna", "yuri"
            ]
            
            // Try GB first
            for name in femaleVoiceNames {
                if let voice = availableVoices.first(where: { 
                    $0.language == "en-GB" && $0.name.lowercased().contains(name.lowercased())
                }) {
                    print("✅ Found en-GB female voice by name: \(voice.name)")
                    return voice
                }
            }
            
            // Then US
            for name in femaleVoiceNames {
                if let voice = availableVoices.first(where: { 
                    $0.language == "en-US" && $0.name.lowercased().contains(name.lowercased())
                }) {
                    print("✅ Found en-US female voice by name: \(voice.name)")
                    return voice
                }
            }
            
            // Then any English
            for name in femaleVoiceNames {
                if let voice = availableVoices.first(where: { 
                    $0.name.lowercased().contains(name.lowercased())
                }) {
                    print("✅ Found female voice by name: \(voice.name)")
                    return voice
                }
            }
            
            // Last resort: exclude all known male voices and return first remaining
            let maleVoiceNames = ["daniel", "alex", "tom", "lee", "oliver", "richard", "mark", "david", "james", "john", "paul", "nick"]
            if let voice = availableVoices.first(where: { voice in
                !maleVoiceNames.contains(where: { maleName in
                    voice.name.lowercased().contains(maleName.lowercased())
                })
            }) {
                print("⚠️ Found voice by exclusion (not male): \(voice.name)")
                return voice
            }
            
            print("❌ ERROR: No female voice found! This should not happen.")
            // Return nil to force error rather than using wrong voice
            return nil
        } else if gender == 2 {
            // Male voice
            print("🔍 Searching for MALE voice...")
            
            // Try by gender property first
            if let voice = availableVoices.first(where: { 
                $0.language == "en-GB" && $0.gender == .male 
            }) {
                print("✅ Found en-GB male voice by gender: \(voice.name)")
                return voice
            }
            if let voice = availableVoices.first(where: { 
                $0.language == "en-US" && $0.gender == .male 
            }) {
                print("✅ Found en-US male voice by gender: \(voice.name)")
                return voice
            }
            if let voice = availableVoices.first(where: { 
                $0.gender == .male 
            }) {
                print("✅ Found any male voice by gender: \(voice.name)")
                return voice
            }
            
            // Fallback: try to find by name (common male voice names)
            let maleVoiceNames = ["daniel", "alex", "tom", "lee", "oliver", "richard", "mark", "david", "james", "john", "paul", "nick"]
            for name in maleVoiceNames {
                if let voice = availableVoices.first(where: { 
                    $0.name.lowercased().contains(name.lowercased()) 
                }) {
                    print("✅ Found male voice by name: \(voice.name)")
                    return voice
                }
            }
            
            // Exclude known female voices
            let femaleVoiceNames = ["samantha", "karen", "susan", "victoria", "kate", "zira", "hazel", "sarah", "emily", "linda", "lisa", "amy", "anna"]
            if let voice = availableVoices.first(where: { voice in
                !femaleVoiceNames.contains(where: { femaleName in
                    voice.name.lowercased().contains(femaleName.lowercased())
                })
            }) {
                print("✅ Found voice (excluding female): \(voice.name)")
                return voice
            }
            
            print("⚠️ No male voice found, using default")
        }
        
        // Fallback to any English voice (only if gender is not specified or is 0)
        let fallback = availableVoices.first ?? AVSpeechSynthesisVoice(language: "en-GB") ?? 
               AVSpeechSynthesisVoice(language: "en-US") ??
               AVSpeechSynthesisVoice(language: "en")
        print("📢 Using fallback voice: \(fallback?.name ?? "unknown")")
        return fallback
    }
    
    func stopSpeaking() {
        speechSynthesizer.stopSpeaking(at: .immediate)
        isPlaying = false
    }
    
    // Get available voices for character customization
    static func getAvailableVoices() -> [AVSpeechSynthesisVoice] {
        return AVSpeechSynthesisVoice.speechVoices().filter { voice in
            voice.language.hasPrefix("fr") || voice.language.hasPrefix("en")
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension VoiceManager: AVSpeechSynthesizerDelegate {
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isPlaying = true
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isPlaying = false
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isPlaying = false
        }
    }
}
