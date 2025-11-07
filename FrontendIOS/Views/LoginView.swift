import SwiftUI

struct LoginView: View {
    @StateObject private var vm = LoginViewModel()
    @State private var showPassword = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                
                // 🏷️ Titre principal
                VStack(alignment: .leading, spacing: 8) {
                    Text("Log in to Planora")
                        .font(.title.bold())
                        .foregroundColor(.primaryPurple)
                    Text("Enter your existing account details below")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.top, 60)
                
                // ✉️ Champ Email avec tick ✅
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
                
                // ⚠️ Message d’erreur global
                if let error = vm.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.subheadline)
                        .padding(.horizontal)
                }
                
                // 🔗 Lien Forgot Password (gras)
                NavigationLink(destination: ForgotPasswordView()) {
                    Text("Forgot password?")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.primaryPurple)
                        .underline()
                }
                
                // 🟣 Bouton Login
                Button {
                    Task { await vm.login() }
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
                        print("Google login tapped")
                    } label: {
                        HStack {
                            Image("google_icon")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 20, height: 20)
                            Text("Sign in with Google")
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
                }
                .padding(.horizontal)
                
                Spacer()
                
                // 🔗 Lien Sign up
                HStack {
                    Text("Want to join Planora?")
                    NavigationLink(destination: RegisterView()) {
                        Text("Sign up")
                            .foregroundColor(.primaryPurple)
                            .underline()
                    }
                }
                .font(.subheadline)
                .padding(.bottom, 20)
            }
            .background(Color.lightBackground.ignoresSafeArea())
            .navigationBarHidden(true)
            
            // ✅ Navigation automatique si login réussi
            .navigationDestination(isPresented: $vm.isAuthenticated) {
                HomeView()
            }
        }
    }
}

#Preview {
    LoginView()
}
