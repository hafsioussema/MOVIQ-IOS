import SwiftUI

struct LocalMultiplayerPlayersView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    @State private var groupNameInput: String = ""
    @State private var memberNameInput: String = ""
    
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
                
                if viewModel.currentEditingGroup == nil {
                    // Group Creation Mode
                    Text("Create groups (minimum 2, maximum 4)")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.system(size: 14))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                } else {
                    // Member Adding Mode
                    VStack(spacing: 4) {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(viewModel.currentEditingGroup?.color ?? .white)
                                .frame(width: 12, height: 12)
                            Text("Adding members to \(viewModel.currentEditingGroup?.name ?? "")")
                                .foregroundColor(.white.opacity(0.9))
                                .font(.system(size: 14, weight: .medium))
                        }
                        Text("Add 1-4 members, then tap Done")
                            .foregroundColor(.white.opacity(0.6))
                            .font(.system(size: 12))
                    }
                    .padding(.horizontal, 20)
                }
                
                // Animation
                LottieView(filename: "Gaming community", loopMode: .playOnce)
                    .frame(height: 140)
                    .padding(.bottom, 10)
                
                if viewModel.currentEditingGroup == nil {
                    // Group Name Input
                    HStack(spacing: 10) {
                        TextField("Group name (e.g., Team Alpha)", text: $groupNameInput)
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
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 48, height: 48)
                                .background(
                                    Circle()
                                        .fill(Color(red: 0.72, green: 0.42, blue: 1.0))
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                } else {
                    // Member Name Input
                    HStack(spacing: 10) {
                        TextField("Member name", text: $memberNameInput)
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
                                    .stroke(viewModel.currentEditingGroup?.color.opacity(0.6) ?? Color.white.opacity(0.4), lineWidth: 2)
                            )
                            .onSubmit {
                                addMember()
                            }
                        
                        Button(action: addMember) {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 48, height: 48)
                                .background(
                                    Circle()
                                        .fill(viewModel.currentEditingGroup?.color ?? Color(red: 0.72, green: 0.42, blue: 1.0))
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Current group members
                    if let group = viewModel.currentEditingGroup, !group.members.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Members (\(group.members.count)/4)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            
                            ForEach(Array(group.members.enumerated()), id: \.element) { index, member in
                                HStack {
                                    Circle()
                                        .fill(group.color)
                                        .frame(width: 8, height: 8)
                                    Text(member)
                                        .font(.system(size: 14))
                                        .foregroundColor(.white)
                                    Spacer()
                                }
                                .padding(.vertical, 6)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Done/Cancel buttons
                    HStack(spacing: 12) {
                        Button(action: {
                            viewModel.cancelEditingGroup()
                            groupNameInput = ""
                            memberNameInput = ""
                        }) {
                            Text("Cancel")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white.opacity(0.1))
                                )
                        }
                        
                        Button(action: {
                            viewModel.finishEditingGroup()
                            if viewModel.currentEditingGroup == nil {
                                groupNameInput = ""
                                memberNameInput = ""
                            }
                        }) {
                            Text("Done")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(viewModel.currentEditingGroup?.members.isEmpty == false ? (viewModel.currentEditingGroup?.color ?? Color(red: 0.72, green: 0.42, blue: 1.0)) : Color.white.opacity(0.2))
                                )
                        }
                        .disabled(viewModel.currentEditingGroup?.members.isEmpty != false)
                    }
                    .padding(.horizontal, 20)
                }
                
                if let error = viewModel.groupError {
                    Text(error)
                        .foregroundColor(Color(red: 1.0, green: 0.71, blue: 0.67))
                        .font(.system(size: 13))
                        .padding(.horizontal, 20)
                }
                
                // Groups List
                ScrollView {
                    if viewModel.groups.isEmpty && viewModel.currentEditingGroup == nil {
                        VStack(spacing: 8) {
                            Image(systemName: "person.3.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.white.opacity(0.3))
                            Text("No groups yet")
                                .foregroundColor(.white.opacity(0.6))
                                .font(.system(size: 14, weight: .medium))
                            Text("Create at least 2 groups to continue")
                                .foregroundColor(.white.opacity(0.5))
                                .font(.system(size: 12))
                        }
                        .padding(.top, 40)
                    } else if viewModel.currentEditingGroup == nil {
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
                    }
                }
                
                // Continue Button (only show when not editing)
                if viewModel.currentEditingGroup == nil {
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
    }
    
    private func createGroup() {
        if viewModel.createGroup(name: groupNameInput) {
            // Successfully created, now in member-adding mode
            memberNameInput = ""
        }
    }
    
    private func addMember() {
        viewModel.addMemberToCurrentGroup(name: memberNameInput)
        if viewModel.groupError == nil {
            memberNameInput = ""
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
            
            // Group Info
            VStack(alignment: .leading, spacing: 6) {
                Text(group.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                // Members list
                HStack(spacing: 4) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 11))
                        .foregroundColor(group.color)
                    Text(group.members.joined(separator: ", "))
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }
            }
            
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
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(group.color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}
