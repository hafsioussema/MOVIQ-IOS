import SwiftUI

struct OTPValidationView: View {
    let method: ResetMethod
    let destination: String
    
    @StateObject private var vm = OTPValidationViewModel()
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            
            // 🏷️ Titre
            VStack(alignment: .leading, spacing: 8) {
                Text("Verify your code")
                    .font(.title.bold())
                    .foregroundColor(.primaryPurple)
                
                Text("Enter the 6-digit code sent to your \(method == .email ? "email" : "phone"): \(destination)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.top, 40)
            
            // 🔢 OTP Input
            ZStack {
                HStack(spacing: 12) {
                    ForEach(0..<6, id: \.self) { index in
                        otpBox(for: index)
                    }
                }
                
                // Champ invisible (focus auto)
                TextField("", text: $vm.otpCode)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($isFocused)
                    .frame(width: 0, height: 0)
                    .opacity(0.05)
                    .onAppear {
                        vm.contact = destination
                        vm.method = method == .email ? "email" : "sms"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            self.isFocused = true
                        }
                    }
            }
            .padding(.horizontal)
            
            // ⚠️ Erreur OTP
            if let error = vm.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.subheadline)
                    .padding(.horizontal)
            }
            
            // ✅ Bouton Vérification
            Button(action: vm.verifyOTP) {
                if vm.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.primaryPurple)
                        .cornerRadius(25)
                } else {
                    Text("Verify code")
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
        .navigationDestination(isPresented: $vm.isSuccess) {
            ResetPasswordView(resetToken: vm.resetToken)
        }
    }
    
    // 🔲 Style des cases OTP
    private func otpBox(for index: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primaryPurple.opacity(0.3))
                .background(Color.white.cornerRadius(12))
                .frame(width: 45, height: 55)
            
            if index < vm.otpCode.count {
                let char = String(vm.otpCode[vm.otpCode.index(vm.otpCode.startIndex, offsetBy: index)])
                Text(char)
                    .font(.title2.bold())
                    .foregroundColor(.primaryPurple)
            }
        }
    }
}

#Preview {
    NavigationStack {
        OTPValidationView(method: .email, destination: "test@example.com")
    }
}
