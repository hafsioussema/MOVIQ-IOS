import SwiftUI
import AVKit

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding = false
    @State private var showDatePicker = false

    var body: some View {
        NavigationStack {
            ZStack {
                // 🎥 Fond vidéo MOVIQ
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()

                // 🌫️ Dégradé MOVIQ
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.65),
                        Color.primaryPurple.opacity(0.5)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // 🌀 Logo MOVIQ
                    Image("moviq_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                        .shadow(color: .white.opacity(0.25), radius: 8)
                        .padding(.top, 70)
                        .padding(.bottom, 20)

                    // 🧭 Pages d'onboarding
                    TabView(selection: $viewModel.currentPage) {
                        ForEach(Array(onboardingPages.enumerated()), id: \.offset) { index, page in
                            VStack(spacing: 24) {
                                OnboardingPageView(page: page)
                                    .frame(maxHeight: 220)

                                if viewModel.isLastPage {
                                    VStack(spacing: 18) {
                                        // 🎂 Date of Birth
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text("Date of Birth")
                                                .foregroundColor(.white.opacity(0.8))
                                                .font(.subheadline)
                                                .padding(.leading, 28)

                                            Button {
                                                showDatePicker.toggle()
                                            } label: {
                                                HStack {
                                                    Text(viewModel.formattedDate)
                                                        .foregroundColor(.white)
                                                    Spacer()
                                                    Image(systemName: "calendar")
                                                        .foregroundColor(.white.opacity(0.8))
                                                }
                                                .padding()
                                                .background(Color.white.opacity(0.15))
                                                .cornerRadius(12)
                                                .padding(.horizontal, 24)
                                            }
                                            .sheet(isPresented: $showDatePicker) {
                                                VStack {
                                                    DatePicker(
                                                        "Select your birth date",
                                                        selection: $viewModel.dateOfBirth,
                                                        in: ...Date(),
                                                        displayedComponents: .date
                                                    )
                                                    .datePickerStyle(.wheel)
                                                    .labelsHidden()
                                                    .padding()

                                                    Button("Done") {
                                                        showDatePicker = false
                                                    }
                                                    .font(.headline)
                                                    .padding()
                                                    .frame(maxWidth: .infinity)
                                                    .background(Color.primaryPurple)
                                                    .foregroundColor(.white)
                                                    .cornerRadius(12)
                                                    .padding()
                                                }
                                                .presentationDetents([.medium])
                                                .background(Color.black.opacity(0.9))
                                            }

                                            if !viewModel.isOldEnough {
                                                Text("⚠️ You must be at least 13 years old.")
                                                    .font(.caption)
                                                    .foregroundColor(.red)
                                                    .padding(.leading, 28)
                                            }
                                        }

                                        // 🚻 Gender
                                        Picker("Select Gender", selection: $viewModel.gender) {
                                            Text("Male").tag("Male")
                                            Text("Female").tag("Female")
                                            Text("Other").tag("Other")
                                        }
                                        .pickerStyle(SegmentedPickerStyle())
                                        .padding(.horizontal, 24)

                                        // 🧾 Bio (optionnel)
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text("Bio (Optional)")
                                                .foregroundColor(.white.opacity(0.8))
                                                .font(.subheadline)
                                                .padding(.leading, 28)

                                            TextField("Write a short bio...", text: $viewModel.bio, axis: .vertical)
                                                .lineLimit(3, reservesSpace: true)
                                                .padding()
                                                .background(Color.white.opacity(0.15))
                                                .cornerRadius(12)
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 24)
                                        }
                                    }
                                    .padding(.bottom, 40)
                                }
                            }
                            .tag(index)
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                    .animation(.easeInOut, value: viewModel.currentPage)
                    .padding(.bottom, 40)
                }

                // 🟣 Bouton flottant
                if viewModel.isLastPage && viewModel.isFormValid {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.6)) {
                                    viewModel.navigateToWelcome = true
                                }
                            }) {
                                HStack(spacing: 8) {
                                    Text("Start MOVIQ")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 22)
                                .background(
                                    LinearGradient(
                                        colors: [Color.primaryPurple, Color.purple.opacity(0.6)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .cornerRadius(30)
                                .shadow(color: .white.opacity(0.25), radius: 6, y: 3)
                                .transition(.opacity.combined(with: .scale))
                            }
                            .padding(.bottom, 40)
                            .padding(.trailing, 24)
                        }
                    }
                    .animation(.easeInOut(duration: 0.3), value: viewModel.isFormValid)
                }

                // 🚀 Navigation vers WelcomeView
                NavigationLink(
                    destination:
                        WelcomeView(
                            viewModel: WelcomeViewModel(
                                data: OnboardingData(
                                    fullName: viewModel.fullName.isEmpty ? "MOVIQ User" : viewModel.fullName,
                                    gender: viewModel.gender,
                                    dateOfBirth: viewModel.dateOfBirth,
                                    bio: viewModel.bio.isEmpty ? nil : viewModel.bio
                                )
                            )
                        )
                        .transition(.opacity.combined(with: .slide)),
                    isActive: $viewModel.navigateToWelcome
                ) {
                    EmptyView()
                }
                .hidden()
            }
        }
    }
}

#Preview {
    OnboardingView()
}
