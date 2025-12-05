import Foundation
import AVFoundation
import SwiftUI

class CineEarViewModel: NSObject, ObservableObject, AVAudioRecorderDelegate {
    @Published var isRecording = false
    @Published var isAnalyzing = false
    @Published var analysisResult: AudioAnalysisResult?
    @Published var errorMessage: String?
    @Published var audioPower: Float = 0.0
    
    private var audioRecorder: AVAudioRecorder?
    private var timer: Timer?
    
    override init() {
        super.init()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default)
            try session.setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
            errorMessage = "Microphone access failed"
        }
    }
    
    func startRecording() {
        let audioFilename = getDocumentsDirectory().appendingPathComponent("recording.m4a")
        
        let settings = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            
            isRecording = true
            errorMessage = nil
            analysisResult = nil
            
            // Start timer for audio visualization
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                self?.audioRecorder?.updateMeters()
                let power = self?.audioRecorder?.averagePower(forChannel: 0) ?? -160
                self?.audioPower = (power + 160) / 160 // Normalize to 0-1
            }
            
        } catch {
            print("Could not start recording: \(error)")
            errorMessage = "Could not start recording"
        }
    }
    
    func stopRecording() {
        audioRecorder?.stop()
        audioRecorder = nil
        isRecording = false
        timer?.invalidate()
        timer = nil
        audioPower = 0
        
        // Start analysis immediately after stopping
        analyzeRecording()
    }
    
    private func analyzeRecording() {
        let audioFilename = getDocumentsDirectory().appendingPathComponent("recording.m4a")
        
        isAnalyzing = true
        
        CineEarService.shared.analyzeAudio(audioUrl: audioFilename) { [weak self] result in
            DispatchQueue.main.async {
                self?.isAnalyzing = false
                
                switch result {
                case .success(let analysis):
                    self?.analysisResult = analysis
                case .failure(let error):
                    self?.errorMessage = "Analysis failed: \(error.localizedDescription)"
                }
            }
        }
    }
    
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            stopRecording()
            errorMessage = "Recording failed"
        }
    }
}
