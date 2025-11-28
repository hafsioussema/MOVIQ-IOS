import SwiftUI

struct CineEarView: View {
    @StateObject private var viewModel = CineEarViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Background
            Color(hex: "#1A1A2E").ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                            .font(.system(size: 20, weight: .bold))
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    Spacer()
                    Text("CineEar")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    // Invisible spacer for balance
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .bold))
                        .padding()
                        .opacity(0)
                }
                .padding(.horizontal)
                
                Spacer()
                
                if let result = viewModel.analysisResult {
                    // Result View
                    ScrollView {
                        VStack(spacing: 20) {
                            // Main Result Card
                            VStack(spacing: 15) {
                                Text(result.type == "unknown" ? "Mystère..." : (result.title ?? "Inconnu"))
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                
                                if let year = result.year {
                                    Text(String(year))
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                
                                HStack {
                                    TagView(text: result.sceneType, color: .purple)
                                    TagView(text: result.audioSignature.dominantEmotion, color: .orange)
                                }
                            }
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.05)))
                            
                            // Psycho-Narrative
                            Text(result.psychologicalImpact)
                                .font(.body)
                                .italic()
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding()
                            
                            // Recommendations
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Recommandations")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                ForEach(result.recommendations.similar, id: \.self) { movie in
                                    HStack {
                                        Image(systemName: "film")
                                            .foregroundColor(.purple)
                                        Text(movie)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.gray)
                                    }
                                    .padding()
                                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.05)))
                                }
                            }
                            .padding()
                        }
                    }
                    
                    Button(action: {
                        viewModel.analysisResult = nil
                    }) {
                        Text("Nouvelle Écoute")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.purple)
                            .cornerRadius(15)
                    }
                    .padding()
                    
                } else {
                    // Listening State
                    VStack(spacing: 40) {
                        Text(viewModel.isAnalyzing ? "Analyse en cours..." : (viewModel.isRecording ? "Écoute..." : "Touchez pour écouter"))
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        
                        // Visualizer / Button
                        ZStack {
                            // Pulse Effect
                            if viewModel.isRecording {
                                Circle()
                                    .stroke(Color.purple.opacity(0.5), lineWidth: 2)
                                    .frame(width: 200, height: 200)
                                    .scaleEffect(CGFloat(1 + viewModel.audioPower * 0.5))
                                    .animation(.easeInOut(duration: 0.1), value: viewModel.audioPower)
                            }
                            
                            Button(action: {
                                if viewModel.isRecording {
                                    viewModel.stopRecording()
                                } else {
                                    viewModel.startRecording()
                                }
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 120, height: 120)
                                        .shadow(color: .purple.opacity(0.5), radius: 20, x: 0, y: 0)
                                    
                                    Image(systemName: viewModel.isRecording ? "stop.fill" : "mic.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.white)
                                }
                            }
                            .disabled(viewModel.isAnalyzing)
                        }
                        
                        if viewModel.isAnalyzing {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(1.5)
                        }
                    }
                    Spacer()
                }
            }
        }
    }
}

struct TagView: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.bold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .cornerRadius(20)
    }
}
