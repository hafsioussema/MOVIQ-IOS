import SwiftUI

struct LocalMultiplayerPlayersView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    @State private var groupNameInput: String = ""

    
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
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Text("Local Multiplayer")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                Spacer().frame(height: 20)
                
                // Instructions
                Text("Create teams (minimum 2, maximum 4)")
                    .foregroundColor(.white.opacity(0.7))
                    .font(.system(size: 14))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                Spacer().frame(height: 20)
                
                // Team Name Input
                HStack(spacing: 10) {
                    TextField("Team name (e.g., Team Alpha)", text: $groupNameInput)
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
                            createGroup()
                        }
                    
                    Button(action: createGroup) {
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .semibold)) // Larger plus
                            .foregroundColor(.white)
                            .frame(width: 48, height: 48)
                            .background(
                                Circle()
                                    .fill(Color(red: 0.72, green: 0.42, blue: 1.0))
                            )
                    }
                }
                .padding(.horizontal, 20)
                
                // Error Display
                if let error = viewModel.groupError {
                    Text(error)
                        .foregroundColor(Color(red: 1.0, green: 0.71, blue: 0.67))
                        .font(.system(size: 13))
                        .padding(.horizontal, 20)
                }
                
                Spacer().frame(height: 20)
                
                // Teams List
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(Array(viewModel.groups.enumerated()), id: \.element.id) { index, group in
                            ColoredGroupRow(
                                index: index,
                                group: group,
                                onRemove: {
                                    viewModel.removeGroup(group)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 80)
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
                                    viewModel.groups.count >= 2
                                    ? Color(red: 0.72, green: 0.42, blue: 1.0)
                                    : Color.white.opacity(0.2)
                                )
                        )
                }
                .disabled(viewModel.groups.count < 2)
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
    }
    
    private func createGroup() {
        if viewModel.createGroup(name: groupNameInput) {
            groupNameInput = ""
        }
    }
}

// MARK: - Colored Group Row
private struct ColoredGroupRow: View {
    let index: Int
    let group: PlayerGroup
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Color indicator
            Circle()
                .fill(group.color)
                .frame(width: 32, height: 32)
                .overlay(
                    Text("\(index + 1)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                )
            
            // Group Info (Name Only)
            Text(group.name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
            // Remove Button
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(width: 24, height: 24) // Larger touch target
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(group.color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}
