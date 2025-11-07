import SwiftUI

struct ResetPasswordView: View {
    let resetToken: String
    
    @StateObject private var vm = ResetPasswordViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var navigateToLogin = false
    
    var body: some View {
        VStack(spacing: 24) {
            
            // 🏷️ Titre principal
            VStack(alignment: .leading, spacing: 8) {
                Text("Reset Password")
                    .font(.title.bold())
                    .foregroundColor(.primaryPurple)
                
                Text("Enter your new password below.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.top, 40)
            
            // 🔐 Nouveau mot de passe
            VStack(alignment: .leading, spacing: 4) {
                ZStack(alignment: .trailing) {
                    Group {
                        if showPassword {
                            TextField("New Password", text: $vm.newPassword)
                        } else {
                            SecureField("New Password", text: $vm.newPassword)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.primaryPurple.opacity(0.3))
                    )
                    .onChange(of: vm.newPassword) { oldValue, newValue in
                        vm.hasEdited = true
                    }
                    
                    // 👁️ Icône œil : par défaut fermée (texte masqué)
                    Button {
                        withAnimation { showPassword.toggle() }
                    } label: {
                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(Color(hex: "#A259FF"))
                            .padding(.trailing, 16)
                    }
                }
            }
            .padding(.horizontal)
            
            // 🔁 Confirmation du mot de passe
            VStack(alignment: .leading, spacing: 4) {
                ZStack(alignment: .trailing) {
                    Group {
                        if showConfirmPassword {
                            TextField("Confirm Password", text: $vm.confirmPassword)
                        } else {
                            SecureField("Confirm Password", text: $vm.confirmPassword)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.primaryPurple.opacity(0.3))
                    )
                    .onChange(of: vm.confirmPassword) { oldValue, newValue in
                        vm.hasEdited = true
                    }
                    
                    // 👁️ Icône œil : par défaut fermée
                    Button {
                        withAnimation { showConfirmPassword.toggle() }
                    } label: {
                        Image(systemName: showConfirmPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(Color(hex: "#A259FF"))
                            .padding(.trailing, 16)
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
            
            // ⚠️ Message d’erreur global
            if let error = vm.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.subheadline)
                    .padding(.horizontal)
            }
            
            // 🟣 Bouton "Reset Password"
            Button(action: {
                vm.resetToken = resetToken
                vm.resetPassword()
            }) {
                if vm.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.primaryPurple)
                        .cornerRadius(25)
                } else {
                    Text("Reset Password")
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
        }
        .background(Color.lightBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        
        // ✅ Navigation automatique après succès
        .alert("Password Reset Successful", isPresented: $vm.isSuccess) {
            Button("OK", role: .cancel) {
                navigateToLogin = true
            }
        } message: {
            Text("Your password has been successfully updated.")
        }
        
        // 🚀 Redirection automatique après 2 secondes
        .onChange(of: vm.isSuccess) { _, newValue in
            if newValue {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    navigateToLogin = true
                }
            }
        }
        
        // 📍 Navigation vers LoginView
        .navigationDestination(isPresented: $navigateToLogin) {
            LoginView()
        }
    }
}

#Preview {
    NavigationStack {
        ResetPasswordView(resetToken: "")
    }
}
