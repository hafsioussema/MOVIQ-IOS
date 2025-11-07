import SwiftUI

struct RegisterView: View {
    @StateObject private var vm = RegisterViewModel()
    @Environment(\.dismiss) private var dismiss
    
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
            
                // 🏷️ Titre principal
                VStack(alignment: .leading, spacing: 8) {
                    Text("Create your Planora account")
                        .font(.title.bold())
                        .foregroundColor(.primaryPurple)
                    
                    Text("Join us and start planning smarter")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.top, 40)
                
                // 🧾 Champs du formulaire
                VStack(alignment: .leading, spacing: 16) {
                    
                    // Full Name
                    VStack(alignment: .leading, spacing: 4) {
                        TextField("Full name", text: $vm.fullName)
                            .textInputAutocapitalization(.words)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.primaryPurple.opacity(0.3))
                            )
                            .onChange(of: vm.fullName) { oldValue, newValue in
                                if !vm.hasEditedName { vm.hasEditedName = true }
                            }
                        
                        if let error = vm.fullNameError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                    
                    // Email
                    VStack(alignment: .leading, spacing: 4) {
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
                            .onChange(of: vm.email) { oldValue, newValue in
                                if !vm.hasEditedEmail { vm.hasEditedEmail = true }
                            }
                        
                        if let error = vm.emailError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                    
                    // Password
                    VStack(alignment: .leading, spacing: 4) {
                        ZStack(alignment: .trailing) {
                            Group {
                                if showPassword {
                                    TextField("Password", text: $vm.password)
                                } else {
                                    SecureField("Password", text: $vm.password)
                                        .textContentType(.newPassword)
                                        .autocorrectionDisabled(true)
                                        .textInputAutocapitalization(.never)
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.primaryPurple.opacity(0.3))
                            )
                            .onChange(of: vm.password) { oldValue, newValue in
                                if !vm.hasEditedPassword { vm.hasEditedPassword = true }
                            }
                            
                            // 👁️ toggle
                            Button(action: { withAnimation { showPassword.toggle() } }) {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(Color(hex: "#A259FF"))
                                    .padding(.trailing, 16)
                            }
                        }
                        
                        if let error = vm.passwordError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                    
                    // Confirm Password
                    VStack(alignment: .leading, spacing: 4) {
                        ZStack(alignment: .trailing) {
                            Group {
                                if showConfirmPassword {
                                    TextField("Confirm password", text: $vm.confirmPassword)
                                } else {
                                    SecureField("Confirm password", text: $vm.confirmPassword)
                                        .textContentType(.newPassword)
                                        .autocorrectionDisabled(true)
                                        .textInputAutocapitalization(.never)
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
                                if !vm.hasEditedConfirm { vm.hasEditedConfirm = true }
                            }
                            
                            Button(action: { withAnimation { showConfirmPassword.toggle() } }) {
                                Image(systemName: showConfirmPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(Color(hex: "#A259FF"))
                                    .padding(.trailing, 16)
                            }
                        }
                        
                        if let error = vm.confirmPasswordError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                }
                .padding(.horizontal)
                
                // ⚠️ Erreur globale (sous forme de texte)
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
                
                // 🔗 Lien Login
                HStack {
                    Text("Already have an account?")
                    Button("Log in") {
                        dismiss()
                    }
                    .foregroundColor(.primaryPurple)
                    .underline()
                }
                .font(.subheadline)
                .padding(.bottom, 20)
            }
            .background(Color.lightBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            // ✅ Alertes dynamiques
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
}
