import SwiftUI

struct ServerErrorView: View {
    var onRetry: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "#120A1F"), Color(hex: "#1E0B36")],
                startPoint: .top,
                endPoint: .bottom
            )
            .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 24) {
                // Illustration container
                ZStack {
                    Circle()
                        .fill(Color(hex: "#FF453A").opacity(0.1))
                        .frame(width: 160, height: 160)
                    
                    Circle()
                        .stroke(Color(hex: "#FF453A").opacity(0.3), lineWidth: 1)
                        .frame(width: 200, height: 200)
                    
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 64))
                        .foregroundColor(Color(hex: "#FF453A"))
                }
                .padding(.bottom, 16)
                
                // Text content
                VStack(spacing: 8) {
                    Text("Server Unavailable")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("We're having trouble connecting to the MOVIQ servers. Please try again later.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                // Retry Button
                Button(action: onRetry) {
                    Text("Retry")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#FF453A"), Color(hex: "#D0342C")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(24)
                }
                .padding(.top, 16)
            }
        }
    }
}

struct ServerErrorView_Previews: PreviewProvider {
    static var previews: some View {
        ServerErrorView(onRetry: {})
    }
}
