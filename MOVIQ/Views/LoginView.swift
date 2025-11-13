import SwiftUI
import AVKit

// MARK: - 🎥 Vue pour la vidéo de fond (chargée depuis les Assets)
struct VideoBackgroundView: UIViewRepresentable {
    private let player: AVPlayer

    init(videoName: String) {
        // ✅ On charge la vidéo depuis les Assets avec NSDataAsset
        if let asset = NSDataAsset(name: videoName) {
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(videoName).mp4")
            try? asset.data.write(to: tempURL)
            
            let player = AVPlayer(url: tempURL)
            player.isMuted = true
            player.actionAtItemEnd = .none
            self.player = player

            // 🔁 Boucle automatique
            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: player.currentItem,
                queue: .main
            ) { _ in
                player.seek(to: .zero)
                player.play()
            }

        } else {
            print("⚠️ Impossible de charger la vidéo '\(videoName)' depuis les Assets.")
            self.player = AVPlayer()
        }
    }

    func makeUIView(context: Context) -> UIView {
        let view = PlayerView()
        view.configure(with: player)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

// MARK: - UIView personnalisée avec ajustement dynamique
final class PlayerView: UIView {
    private var playerLayer: AVPlayerLayer?

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = bounds
    }

    func configure(with player: AVPlayer) {
        let layer = AVPlayerLayer(player: player)
        layer.videoGravity = .resizeAspectFill
        layer.frame = bounds
        self.layer.addSublayer(layer)
        self.playerLayer = layer
        player.play()

        // 🔄 Gère la rotation
        NotificationCenter.default.addObserver(
            forName: UIDevice.orientationDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.playerLayer?.frame = self?.bounds ?? .zero
        }
    }
}

// MARK: - 🧩 LoginView
struct LoginView: View {
    @StateObject private var vm = LoginViewModel()
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var showPassword = false
    @AppStorage("rememberMe") private var rememberMe: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                // 🎥 Fond vidéo (comme l'état initial)
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()

                // 🧱 Contenu principal
                VStack(spacing: 24) {
                    // 🏷️ Titre principal MOVIQ
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Log in to MOVIQ")
                            .font(.title.bold())
                            .foregroundColor(.primaryPurple)
                        Text("Enter your MOVIQ account details below")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 60)

                    // ✉️ Champ Email
                    VStack(alignment: .leading, spacing: 4) {
                        ZStack(alignment: .trailing) {
                            TextField("Email", text: $vm.email)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .disableAutocorrection(true)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.primaryPurple.opacity(0.3))
                                )
                                .onChange(of: vm.email) { _, _ in
                                    vm.hasEditedEmail = true
                                }

                            if vm.isValidEmail(vm.email) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .padding(.trailing, 16)
                                    .transition(.scale)
                            }
                        }

                        if let emailError = vm.emailError {
                            Text(emailError)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.leading, 4)
                        }
                    }
                    .padding(.horizontal)

                    // 🔒 Champ Password
                    VStack(alignment: .leading, spacing: 4) {
                        ZStack(alignment: .trailing) {
                            Group {
                                if showPassword {
                                    TextField("Password", text: $vm.password)
                                } else {
                                    SecureField("Password", text: $vm.password)
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.primaryPurple.opacity(0.3))
                            )
                            .onChange(of: vm.password) { _, _ in
                                vm.hasEditedPassword = true
                            }

                            Button {
                                withAnimation { showPassword.toggle() }
                            } label: {
                                Image(systemName: showPassword ? "eye.fill" : "eye.slash.fill")
                                    .foregroundColor(Color(hex: "#A259FF"))
                                    .padding(.trailing, 16)
                            }
                        }

                        if let passwordError = vm.passwordError {
                            Text(passwordError)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.leading, 4)
                        }
                    }
                    .padding(.horizontal)

                    // ✅ Remember Me toggle (persisted)
                    HStack {
                        Toggle(isOn: $rememberMe) {
                            Text("Remember me")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Color.primaryPurple))
                        Spacer()
                    }
                    .padding(.horizontal)

                    // ⚠️ Erreur globale
                    if let error = vm.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.subheadline)
                            .padding(.horizontal)
                    }

                    // 🔗 Lien Forgot Password
                    NavigationLink(destination: ForgotPasswordView()) {
                        Text("Forgot password?")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.primaryPurple)
                            .underline()
                    }

                    // 🟣 Bouton Login
                    Button {
                        Task { await vm.login(rememberMe: rememberMe) }
                    } label: {
                        if vm.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.primaryPurple)
                                .cornerRadius(25)
                        } else {
                            Text("Log in")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.primaryPurple)
                                .cornerRadius(25)
                        }
                    }
                    .padding(.horizontal)
                    .disabled(!vm.isValid || vm.isLoading)
                    .opacity(vm.isValid ? 1 : 0.6)

                    // Ligne "or"
                    HStack {
                        Rectangle().frame(height: 1).foregroundColor(Color.gray.opacity(0.2))
                        Text("or")
                            .foregroundColor(.gray)
                        Rectangle().frame(height: 1).foregroundColor(Color.gray.opacity(0.2))
                    }
                    .padding(.horizontal)

                    // 🌐 Boutons sociaux
                    VStack(spacing: 12) {
                        Button {
                            print("Facebook login tapped")
                        } label: {
                            HStack {
                                Image("facebook_icon")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 20, height: 20)
                                Text("Sign in with Facebook")
                                    .fontWeight(.medium)
                            }
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(25)
                            .shadow(radius: 1)
                        }

                        Button {
                            Task { 
                                await vm.signInWithGoogle(rememberMe: rememberMe)
                            }
                        } label: {
                            HStack {
                                if vm.isGoogleAuthenticating {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .gray))
                                } else {
                                    Image("google_icon")
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: 20, height: 20)
                                    Text("Sign in with Google")
                                        .fontWeight(.medium)
                                }
                            }
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(25)
                            .shadow(radius: 1)
                        }
                        .disabled(vm.isGoogleAuthenticating)
                        .opacity(vm.isGoogleAuthenticating ? 0.6 : 1)
                    }
                    .padding(.horizontal)

                    Spacer()

                    // 🔗 Lien Sign up
                    HStack {
                        Text("Want to join MOVIQ?")
                        NavigationLink(destination: RegisterView()) {
                            Text("Sign up")
                                .foregroundColor(.primaryPurple)
                                .underline()
                        }
                    }
                    .font(.subheadline)
                    .padding(.bottom, 20)
                }
                .navigationBarHidden(true)
                .onAppear {
                    // Connect login success callback to AppViewModel
                    vm.onLoginSuccess = { profile in
                        appViewModel.userProfile = profile
                        if profile.hasCompletedSetup {
                            appViewModel.isAuthenticated = true
                            appViewModel.shouldShowOnboarding = false
                        } else {
                            appViewModel.isAuthenticated = true
                            appViewModel.shouldShowOnboarding = true
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    LoginView()
}
