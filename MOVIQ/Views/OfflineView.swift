import SwiftUI

struct OfflineView: View {
    @EnvironmentObject var networkMonitor: NetworkMonitor
    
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
                        .fill(Color(hex: "#A259FF").opacity(0.1))
                        .frame(width: 160, height: 160)
                    
                    Circle()
                        .stroke(Color(hex: "#A259FF").opacity(0.3), lineWidth: 1)
                        .frame(width: 200, height: 200)
                    
                    Image(systemName: "wifi.slash")
                        .font(.system(size: 64))
                        .foregroundColor(Color(hex: "#A259FF"))
                }
                .padding(.bottom, 16)
                
                // Text content
                VStack(spacing: 8) {
                    Text("No Internet Connection")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Please check your network settings and try again.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                // Retry Button
                Button(action: {
                    networkMonitor.retry()
                }) {
                    Text("Try Again")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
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

struct OfflineView_Previews: PreviewProvider {
    static var previews: some View {
        OfflineView()
            .environmentObject(NetworkMonitor())
    }
}
