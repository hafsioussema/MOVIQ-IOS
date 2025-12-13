import SwiftUI
import PhotosUI

struct WelcomeView: View {
    @StateObject var viewModel: WelcomeViewModel
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var showGreeting = false
    @State private var showAvatar = false
    @State private var showUploadButton = false
    @State private var selectedPhoto: PhotosPickerItem? = nil
    @State private var animateGlow = false

    var body: some View {
        ZStack {
            // 🌌 Fond animé MOVIQ
            LinearGradient(
                colors: [
                    Color.primaryPurple.opacity(0.85),
                    Color.black
                ],
                startPoint: animateGlow ? .topLeading : .bottomTrailing,
                endPoint: animateGlow ? .bottomTrailing : .topLeading
            )
            .animation(.easeInOut(duration: 6).repeatForever(autoreverses: true), value: animateGlow)
            .ignoresSafeArea()

            VStack(spacing: 32) {
                // 🎉 Message de bienvenue
                if showGreeting {
                    VStack(spacing: 10) {
                        Text("Welcome to")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.85))
                            .transition(.opacity)
                        Text("MOVIQ")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .purple.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: .purple.opacity(0.5), radius: 10, x: 0, y: 3)
                            .transition(.opacity.combined(with: .slide))
                    }
                    .padding(.top, 90)
                }

                // 🧑‍🎨 Avatar + Glow effect
                if showAvatar {
                    ZStack {
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [.purple, .pink.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 5
                            )
                            .frame(width: 190, height: 190)
                            .shadow(color: .purple.opacity(0.8), radius: 15)
                            .scaleEffect(animateGlow ? 1.05 : 0.95)
                            .opacity(0.7)
                            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateGlow)

                        if let avatarImage = viewModel.avatarImage {
                            Image(uiImage: avatarImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 170, height: 170)
                                .clipShape(Circle())
                                .shadow(color: .white.opacity(0.3), radius: 10)
                                .transition(.scale)
                        } else {
                            AsyncImage(url: viewModel.avatarURL) { image in
                                image.resizable()
                            } placeholder: {
                                ProgressView().tint(.white)
                            }
                            .scaledToFill()
                            .frame(width: 170, height: 170)
                            .clipShape(Circle())
                            .shadow(color: .white.opacity(0.3), radius: 10)
                            .transition(.scale)
                        }
                    }
                    .padding(.top, 20)
                }

                // 👤 Nom, âge, bio
                if showAvatar {
                    VStack(spacing: 6) {
                        Text("\(viewModel.onboardingData.username), \(viewModel.onboardingData.age) years old")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(.white)
                            .transition(.opacity)

                        if let bio = viewModel.onboardingData.bio {
                            Text("“\(bio)”")
                                .font(.body.italic())
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                                .transition(.opacity)
                        }
                    }
                }

                // 📸 Bouton de mise à jour de photo + Continue
                if showUploadButton {
                    VStack(spacing: 20) {
                        // Upload photo
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            HStack {
                                Image(systemName: "camera.fill")
                                    .font(.title3)
                                Text("Upload My Photo")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 50)
                            .background(
                                LinearGradient(
                                    colors: [.purple.opacity(0.8), .pink.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(30)
                            .shadow(color: .purple.opacity(0.5), radius: 10, y: 4)
                            .scaleEffect(showUploadButton ? 1.0 : 0.8)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7), value: showUploadButton)
                        }
                        .onChange(of: selectedPhoto) { _, newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let image = UIImage(data: data) {
                                    viewModel.updateAvatar(with: image)
                                }
                            }
                        }

                        // Continue button
                        Button {
                            Task {
                                await viewModel.completeSetupAndNavigate()
                            }
                        } label: {
                            HStack {
                                if viewModel.isCompletingSetup {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("Continue to MOVIQ")
                                        .fontWeight(.bold)
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.title3)
                                }
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 40)
                            .background(Color.primaryPurple)
                            .cornerRadius(30)
                            .shadow(color: .primaryPurple.opacity(0.5), radius: 10, y: 4)
                        }
                        .disabled(viewModel.isCompletingSetup)

                        // ⚠️ Error message
                        if let error = viewModel.uploadError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.horizontal, 40)
                                .multilineTextAlignment(.center)
                        }
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 20)
        }
        // 🌈 Animations à l'apparition
        .onAppear {
            withAnimation(.easeIn(duration: 0.9)) { showGreeting = true }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.spring(response: 0.7, dampingFraction: 0.8)) { showAvatar = true }
                animateGlow = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                withAnimation(.easeIn(duration: 0.6)) { showUploadButton = true }
            }

            // ✅ Callback pour désactiver l'onboarding une fois terminé
            viewModel.onSetupComplete = {
                appViewModel.shouldShowOnboarding = false
            }
        }
    }
}

#Preview {
    WelcomeView(
        viewModel: WelcomeViewModel(
            data: OnboardingData(
                username: "Hafsi Oussema",
                gender: "Male",
                dateOfBirth: Date(timeIntervalSince1970: 915148800),
                bio: "Passionate about creativity and mobile innovation."
            )
        )
    )
    .environmentObject(AppViewModel())
}
