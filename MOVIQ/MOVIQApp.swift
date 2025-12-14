import SwiftUI  // ← OBLIGATOIRE

@main
struct MOVIQApp: App {
    @StateObject private var appViewModel = AppViewModel()
    @StateObject private var networkMonitor = NetworkMonitor()

    var body: some Scene {
        WindowGroup {
            ZStack {
                SplashView()
                    .environmentObject(appViewModel)
                    .environmentObject(networkMonitor)
                    .onOpenURL { url in
                        // Handle deep links (though ASWebAuthenticationSession handles OAuth callback automatically)
                        print("📱 App received URL: \(url)")
                        
                        // Additional deep link handling can be added here if needed
                        if url.scheme == "moviq" {
                            print("✅ MOVIQ deep link detected: \(url.absoluteString)")
                        }
                    }
                
                
                
                // Server Error Overlay
                if appViewModel.hasServerError {
                    ServerErrorView(onRetry: {
                        appViewModel.hasServerError = false
                        appViewModel.checkAuthentication()
                    })
                    .transition(.opacity)
                    .zIndex(99)
                }

                // Offline Overlay
                if !networkMonitor.isConnected {
                    OfflineView()
                        .environmentObject(networkMonitor)
                        .transition(.opacity)
                        .zIndex(100)
                }
                
                // Transient Error Toast
                if let message = appViewModel.errorMessage {
                    VStack {
                        Spacer()
                        ToastView(message: message, type: .error) {
                            withAnimation {
                                appViewModel.errorMessage = nil
                            }
                        }
                        .padding(.bottom, 20)
                    }
                    .zIndex(101)
                    .transition(.move(edge: .bottom))
                }
            }
            .animation(.easeInOut, value: networkMonitor.isConnected)
        }
    }
}
