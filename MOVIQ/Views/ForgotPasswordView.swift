import SwiftUI
import AVKit

struct ForgotPasswordView: View {
    @StateObject private var vm = ForgotPasswordViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 🎬 Fond vidéo depuis les Assets
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()
                
                // 🌫️ Voile léger pour lisibilité
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                
                // 🧱 Contenu principal
                VStack(spacing: 24) {
                    
                    // 🏷️ Titre principal
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Forgot Password?")
                            .font(.title.bold())
                            .foregroundColor(.primaryPurple)
                        
                        Text("Choose how you'd like to receive your reset code.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 60)
                    
                    // 📩 Sélecteur Email / SMS
                    HStack(spacing: 16) {
                        Button(action: { vm.method = .email }) {
                            Text("Email")
                                .fontWeight(.medium)
                                .foregroundColor(vm.method == .email ? .white : .primaryPurple)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(vm.method == .email ? Color.primaryPurple : Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.primaryPurple.opacity(0.3))
                                )
                        }
                        
                        Button(action: { vm.method = .sms }) {
                            Text("SMS")
                                .fontWeight(.medium)
                                .foregroundColor(vm.method == .sms ? .white : .primaryPurple)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(vm.method == .sms ? Color.primaryPurple : Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.primaryPurple.opacity(0.3))
                                )
                        }
                    }
                    .padding(.horizontal)
                    
                    // 🧾 Champ Email ou Téléphone
                    VStack(alignment: .leading, spacing: 4) {
                        if vm.method == .email {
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
                                    vm.hasEdited = true
                                }
                        } else {
                            TextField("Phone number", text: $vm.phone)
                                .keyboardType(.numberPad)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.primaryPurple.opacity(0.3))
                                )
                                .onChange(of: vm.phone) { _, _ in
                                    vm.hasEdited = true
                                }
                        }
                        
                        if let fieldError = vm.fieldError {
                            Text(fieldError)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.leading, 4)
                        }
                    }
                    .padding(.horizontal)
                    
                    // ⚠️ Erreur globale
                    if let error = vm.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.subheadline)
                            .padding(.horizontal)
                    }
                    
                    // 📤 Bouton d’envoi
                    Button(action: vm.sendReset) {
                        if vm.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.primaryPurple)
                                .cornerRadius(25)
                        } else {
                            Text(vm.method == .email ? "Send reset link" : "Send SMS code")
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
                    
                    // 🔙 Lien retour vers Login
                    HStack {
                        Text("Remember your password?")
                        Button("Log in") {
                            dismiss()
                        }
                        .foregroundColor(.primaryPurple)
                        .underline()
                    }
                    .font(.subheadline)
                    .padding(.bottom, 20)
                }
                .navigationBarHidden(true)
                .navigationDestination(isPresented: $vm.isSuccess) {
                    OTPValidationView(
                        method: vm.method,
                        destination: vm.method == .email ? vm.email : vm.phone
                    )
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ForgotPasswordView()
    }
}
