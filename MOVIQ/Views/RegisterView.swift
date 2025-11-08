import SwiftUI
import AVKit

struct RegisterView: View {
    @StateObject private var vm = RegisterViewModel()
    @Environment(\.dismiss) private var dismiss
    
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 🎬 Fond vidéo animé depuis les Assets
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()
                
                // 🌫️ Voile violet sombre pour lisibilité
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.4),
                        Color.primaryPurple.opacity(0.25)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        // 🏷️ Titre principal MOVIQ
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Create your MOVIQ account")
                                .font(.title.bold())
                                .foregroundColor(.primaryPurple)
                            
                            Text("Join us and start showcasing your talent")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.85))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 60)
                        
                        // 🧾 Champs du formulaire
                        VStack(alignment: .leading, spacing: 16) {
                            
                            // Full Name
                            formField(
                                title: "Full name",
                                text: $vm.fullName,
                                error: vm.fullNameError,
                                onChange: { if !vm.hasEditedName { vm.hasEditedName = true } }
                            )
                            
                            // Email
                            formField(
                                title: "Email",
                                text: $vm.email,
                                keyboard: .emailAddress,
                                error: vm.emailError,
                                onChange: { if !vm.hasEditedEmail { vm.hasEditedEmail = true } }
                            )
                            
                            // Password
                            secureField(
                                title: "Password",
                                text: $vm.password,
                                show: $showPassword,
                                error: vm.passwordError,
                                onChange: { if !vm.hasEditedPassword { vm.hasEditedPassword = true } }
                            )
                            
                            // Confirm Password
                            secureField(
                                title: "Confirm password",
                                text: $vm.confirmPassword,
                                show: $showConfirmPassword,
                                error: vm.confirmPasswordError,
                                onChange: { if !vm.hasEditedConfirm { vm.hasEditedConfirm = true } }
                            )
                        }
                        .padding(.horizontal)
                        
                        // ⚠️ Erreur globale
                        if let error = vm.errorMessage {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.subheadline)
                                .padding(.horizontal)
                        }
                        
                        // 🟣 Bouton Register
                        Button(action: vm.register) {
                            if vm.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.primaryPurple)
                                    .cornerRadius(25)
                            } else {
                                Text("Create account")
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
                        
                        Spacer()
                        
                        // 🔗 Lien Login MOVIQ
                        HStack {
                            Text("Already have an account?")
                                .foregroundColor(.white.opacity(0.9))
                            Button("Log in") {
                                dismiss()
                            }
                            .foregroundColor(.primaryPurple)
                            .underline()
                        }
                        .font(.subheadline)
                        .padding(.bottom, 20)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationBarHidden(true)
            .alert(vm.alertTitle, isPresented: $vm.showAlert) {
                Button("OK", role: .cancel) {
                    if vm.isRegistered {
                        dismiss()
                    }
                }
            } message: {
                Text(vm.alertMessage)
            }
        }
    }
    
    // MARK: - 🔤 Champ classique (Nom, Email)
    private func formField(
        title: String,
        text: Binding<String>,
        keyboard: UIKeyboardType = .default,
        error: String? = nil,
        onChange: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            TextField(title, text: text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .padding()
                .background(Color.white.opacity(0.9))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.primaryPurple.opacity(0.3))
                )
                .onChange(of: text.wrappedValue) { _, _ in onChange() }
            
            if let error = error {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
    }
    
    // MARK: - 🔒 Champ mot de passe
    private func secureField(
        title: String,
        text: Binding<String>,
        show: Binding<Bool>,
        error: String? = nil,
        onChange: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ZStack(alignment: .trailing) {
                Group {
                    if show.wrappedValue {
                        TextField(title, text: text)
                    } else {
                        SecureField(title, text: text)
                    }
                }
                .padding()
                .background(Color.white.opacity(0.9))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.primaryPurple.opacity(0.3))
                )
                .onChange(of: text.wrappedValue) { _, _ in onChange() }
                
                Button(action: { withAnimation { show.wrappedValue.toggle() } }) {
                    Image(systemName: show.wrappedValue ? "eye.slash.fill" : "eye.fill")
                        .foregroundColor(Color(hex: "#A259FF"))
                        .padding(.trailing, 16)
                }
            }
            
            if let error = error {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
}
