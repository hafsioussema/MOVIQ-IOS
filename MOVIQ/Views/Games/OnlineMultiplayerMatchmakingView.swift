import SwiftUI

struct OnlineMultiplayerMatchmakingView: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentAnimationIndex = 0
    // showFriendsDialog moved to ViewModel to persist state
    private let lottieFiles = ["Fire", "Idea", "Money"]
    private let cycleTimer = Timer.publish(every: 1.6, on: .main, in: .common).autoconnect()
    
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
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    Button(action: {
                        viewModel.cancelMatch()
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Online Multiplayer")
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
                
                Spacer()
                
                // Animation
                LottieView(filename: lottieFiles[currentAnimationIndex])
                    .id(lottieFiles[currentAnimationIndex])
                    .frame(width: 160, height: 160)
                    .onReceive(cycleTimer) { _ in
                        withAnimation {
                            currentAnimationIndex = (currentAnimationIndex + 1) % lottieFiles.count
                        }
                    }
                
                Spacer()
                
                // Settings
                VStack(spacing: 16) {
                    // Rounds Selection
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Number of rounds")
                            .foregroundColor(.white)
                            .font(.system(size: 14, weight: .semibold))
                        
                        HStack(spacing: 10) {
                            ForEach(viewModel.roundsOptions, id: \.self) { r in
                                RoundChip(
                                    value: r,
                                    isSelected: viewModel.selectedRounds == r
                                ) {
                                    viewModel.selectedRounds = r
                                }
                            }
                        }
                    }
                    
                    // Difficulty Selection
                    SwipeSelector(
                        title: "Difficulty",
                        options: viewModel.difficulties,
                        selectedOption: Binding(
                            get: { viewModel.selectedDifficulty },
                            set: { viewModel.selectedDifficulty = $0 }
                        )
                    )
                    
                    // Category Selection
                    SwipeSelector(
                        title: "Category",
                        options: viewModel.categories,
                        selectedOption: Binding(
                            get: { viewModel.selectedCategory },
                            set: { viewModel.selectedCategory = $0 }
                        )
                    )
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
            Spacer()
            
            // Buttons Row
            HStack(spacing: 12) {
                // Find Random Match
                Button(action: {
                    viewModel.findMatch(isPrivate: false)
                }) {
                    HStack {
                        if viewModel.isLoading {
                            ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                        } else {
                            Text("Find Match")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.vertical, 12)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(viewModel.isLoading ? Color.white.opacity(0.2) : Color(red: 0.25, green: 0.72, blue: 1.0))
                    )
                }
                .disabled(viewModel.isLoading)
                
                // Play with Friends
                Button(action: {
                    withAnimation {
                        viewModel.showFriendsDialog = true
                    }
                }) {
                    Text("Play with Friends")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(viewModel.isLoading ? Color.white.opacity(0.2) : Color(red: 0.61, green: 0.15, blue: 0.69))
                        )
                }
                .disabled(viewModel.isLoading)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.system(size: 13))
                    .foregroundColor(Color(red: 1.0, green: 0.71, blue: 0.67))
                    .padding(.horizontal, 24)
                    .padding(.bottom, 8)
            }
        } // End of VStack
        
        // Full Screen Overlay for Play with Friends (Inside ZStack)
        if viewModel.showFriendsDialog {
            PlayWithFriendsOverlay(viewModel: viewModel, isPresented: $viewModel.showFriendsDialog)
                .transition(.move(edge: .trailing))
                .zIndex(2) // Ensure it's on top
        }
    } // End of ZStack
    }
}

struct PlayWithFriendsOverlay: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    @Binding var isPresented: Bool
    @State private var isHostMode: Bool = true
    @State private var joinCodeInput: String = ""
    @State private var isScanning: Bool = false
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color.black, Color(red: 0.23, green: 0.0, blue: 0.27), Color(red: 0.29, green: 0.0, blue: 0.51)],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button(action: { withAnimation { isPresented = false } }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Text("Play with Friends")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.leading, 16)
                    Spacer()
                }
                .padding()
                
                // Tabs
                HStack(spacing: 0) {
                    Button(action: { isHostMode = true }) {
                        Text("Host")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(isHostMode ? Color(red: 0.61, green: 0.15, blue: 0.69) : Color.clear)
                    }
                    Button(action: { isHostMode = false }) {
                        Text("Join")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(!isHostMode ? Color(red: 0.25, green: 0.72, blue: 1.0) : Color.clear)
                    }
                }
                .frame(height: 50)
                .background(Color.white.opacity(0.1))
                .cornerRadius(25)
                .padding(.horizontal)
                
                Spacer().frame(height: 32)
                
                if isHostMode {
                    HostView(viewModel: viewModel)
                } else {
                    JoinView(viewModel: viewModel, joinCodeInput: $joinCodeInput)
                }
                
                Spacer()
            }
        }
        .onAppear {
            if isHostMode && viewModel.joinCode == nil {
                viewModel.findMatch(isPrivate: true)
            }
        }
        .onChange(of: isHostMode) { newValue in
            if newValue && viewModel.joinCode == nil {
                viewModel.findMatch(isPrivate: true)
            }
        }
    }
}

struct HostView: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    
    var body: some View {
        VStack {
            if let code = viewModel.joinCode {
                VStack(spacing: 24) {
                    Text("YOUR CODE")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .tracking(2)
                    
                    Text(code)
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold
                        .tracking(6)
                    
                    // QR Code Placeholder
                    Image(systemName: "qrcode")
                        .resizable()
                        .interpolation(.none)
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                        .overlay(
                            AsyncImage(url: URL(string: "https://api.qrserver.com/v1/create-qr-code/?size=300x300&data=\(code)")) { image in
                                image.resizable()
                            } placeholder: {
                                ProgressView()
                            }
                        )
                        .cornerRadius(16)
                    
                    if viewModel.matchStatus == "waiting" {
                        HStack {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            Text("Waiting for friend to join...")
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(20)
                .padding(.horizontal)
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white)) 
            }
        }
    }
}

struct JoinView: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    @Binding var joinCodeInput: String
    @State private var showingScanner = false
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Enter your friend's 6-digit code")
                .foregroundColor(.white.opacity(0.7))
            
            TextField("", text: $joinCodeInput)
                .font(.system(size: 32, weight: .bold))
                .multilineTextAlignment(.center)
                .foregroundColor(.white)
                .keyboardType(.numberPad)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray, lineWidth: 1)
                )
                .padding(.horizontal, 32)
                .onChange(of: joinCodeInput) { newValue in
                    if newValue.count > 6 {
                        joinCodeInput = String(newValue.prefix(6))
                    }
                }
            
            Text("OR")
                .font(.caption)
                .foregroundColor(.gray)
            
            Button(action: {
                showingScanner = true
            }) {
                HStack {
                    Image(systemName: "qrcode.viewfinder")
                    Text("Scan QR Code")
                }
                .foregroundColor(Color(red: 0.25, green: 0.72, blue: 1.0))
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(red: 0.25, green: 0.72, blue: 1.0), lineWidth: 1)
                )
            }
            .sheet(isPresented: $showingScanner) {
                QRScannerView { code in
                    joinCodeInput = code
                    showingScanner = false
                    // Optional: Auto-submit if it's a valid code length
                    if code.count == 6 {
                         viewModel.joinPrivateGame(code: code)
                    }
                }
            }
            
            Button(action: {
                viewModel.joinPrivateGame(code: joinCodeInput)
            }) {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text("Connect")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(joinCodeInput.count == 6 ? Color(red: 0.25, green: 0.72, blue: 1.0) : Color.gray)
            )
            .disabled(joinCodeInput.count != 6 || viewModel.isLoading)
            .padding(.horizontal)
        }
    }
}

// MARK: - RoundChip (reuse from LocalMultiplayerSettingsView)
private struct RoundChip: View {
    let value: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text("\(value)")
                .font(.system(size: 14, weight: .semibold))
                .frame(minWidth: 44, minHeight: 36)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            isSelected
                            ? Color.white.opacity(0.2)
                            : Color.white.opacity(0.05)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isSelected ? Color.white : Color.white.opacity(0.3),
                            lineWidth: 1
                        )
                )
                .foregroundColor(.white)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - SwipeSelector (reuse from LocalMultiplayerSettingsView)
private struct SwipeSelector: View {
    let title: String
    let options: [String]
    @Binding var selectedOption: String
    
    @State private var currentIndex: Int = 0
    @State private var slideOffset: CGFloat = 0
    @State private var arrowAlpha: Double = 0.4
    @State private var pulseTimer: Timer?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .foregroundColor(.white)
                .font(.system(size: 14, weight: .semibold))
            
            Text("Swipe left or right")
                .foregroundColor(.white.opacity(0.55))
                .font(.system(size: 11))
            
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.12))
                    .frame(height: 50)
                
                // Arrows
                HStack {
                    Text("◀")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(currentIndex > 0 ? arrowAlpha : 0.15))
                    
                    Spacer()
                    
                    Text("▶")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(currentIndex < options.count - 1 ? arrowAlpha : 0.15))
                }
                .padding(.horizontal, 18)
                
                // Selected option with slide animation
                Text(options[currentIndex])
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .offset(x: slideOffset)
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        slideOffset = value.translation.width / 4
                    }
                    .onEnded { value in
                        let threshold: CGFloat = 75
                        
                        if value.translation.width < -threshold {
                            // Swipe left - next option
                            if currentIndex < options.count - 1 {
                                withAnimation {
                                    currentIndex += 1
                                    selectedOption = options[currentIndex]
                                    slideOffset = 0
                                }
                            } else {
                                // Bounce back
                                withAnimation(.spring(response: 0.3)) {
                                    slideOffset = -20
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    withAnimation {
                                        slideOffset = 0
                                    }
                                }
                            }
                        } else if value.translation.width > threshold {
                            // Swipe right - previous option
                            if currentIndex > 0 {
                                withAnimation {
                                    currentIndex -= 1
                                    selectedOption = options[currentIndex]
                                    slideOffset = 0
                                }
                            } else {
                                // Bounce back
                                withAnimation(.spring(response: 0.3)) {
                                    slideOffset = 20
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    withAnimation {
                                        slideOffset = 0
                                    }
                                }
                            }
                        } else {
                            // Reset if not enough swipe
                            withAnimation {
                                slideOffset = 0
                            }
                        }
                    }
            )
        }
        .onAppear {
            // Initialize index based on selected option
            if let index = options.firstIndex(of: selectedOption) {
                currentIndex = index
            }
            
            // Start arrow pulse animation
            pulseTimer = Timer.scheduledTimer(withTimeInterval: 0.9, repeats: true) { _ in
                withAnimation(.easeInOut(duration: 0.9)) {
                    arrowAlpha = arrowAlpha == 0.4 ? 1.0 : 0.4
                }
            }
        }
        .onDisappear {
            pulseTimer?.invalidate()
        }
        .onChange(of: selectedOption) { newValue in
            if let index = options.firstIndex(of: newValue) {
                currentIndex = index
            }
        }
    }
}

