import SwiftUI

struct LocalMultiplayerPlayersView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    @State private var nameInput: String = ""
    
    var onBack: () -> Void
    var onNext: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.23, green: 0.0, blue: 0.27),
                    Color(red: 0.29, green: 0.0, blue: 0.51)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 16) {
                // Header
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Local Multiplayer")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Balance for centering
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                Text("Add players (minimum 2). No duplicate names.")
                    .foregroundColor(.white.opacity(0.7))
                    .font(.system(size: 14))
                    .padding(.horizontal, 20)
                
                // Animation
                LottieView(filename: "Gaming community", loopMode: .playOnce)
                    .frame(height: 160)
                    .padding(.bottom, 10)
                
                // Input Row
                HStack(spacing: 10) {
                    TextField("Player name", text: $nameInput)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.1))
                        )
                        .foregroundColor(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.4), lineWidth: 1)
                        )
                        .onSubmit {
                            addPlayer()
                        }
                    
                    Button(action: addPlayer) {
                        Text("Add")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(red: 0.72, green: 0.42, blue: 1.0))
                            )
                    }
                }
                .padding(.horizontal, 20)
                
                if let error = viewModel.playerError {
                    Text(error)
                        .foregroundColor(Color(red: 1.0, green: 0.71, blue: 0.67))
                        .font(.system(size: 13))
                        .padding(.horizontal, 20)
                }
                
                // Players List
                ScrollView {
                    if viewModel.players.isEmpty {
                        Text("No players yet. Add at least 2.")
                            .foregroundColor(.white.opacity(0.6))
                            .font(.system(size: 14))
                            .padding(.top, 40)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(Array(viewModel.players.enumerated()), id: \.element) { index, player in
                                PlayerRow(
                                    index: index,
                                    name: player,
                                    onRemove: {
                                        viewModel.removePlayer(name: player)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                
                // Continue Button
                Button(action: onNext) {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    viewModel.players.count >= 2
                                    ? Color(red: 0.72, green: 0.42, blue: 1.0)
                                    : Color.white.opacity(0.2)
                                )
                        )
                }
                .disabled(viewModel.players.count < 2)
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
    }
    
    private func addPlayer() {
        viewModel.addPlayer(name: nameInput)
        if viewModel.playerError == nil {
            nameInput = ""
        }
    }
}

// MARK: - Player Row
private struct PlayerRow: View {
    let index: Int
    let name: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Number Badge
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 28, height: 28)
                
                Text("\(index + 1)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Player Name
            Text(name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
            // Remove Button
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(width: 20, height: 20)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.06))
        )
    }
}

