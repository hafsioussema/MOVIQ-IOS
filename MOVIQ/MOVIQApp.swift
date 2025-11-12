import SwiftUI  // ← OBLIGATOIRE

@main
struct MOVIQApp: App {
    @StateObject private var appViewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            SplashView()
                .environmentObject(appViewModel)
                .onOpenURL { url in
                    // Handle deep links (though ASWebAuthenticationSession handles OAuth callback automatically)
                    print("📱 App received URL: \(url)")
                    
                    // Additional deep link handling can be added here if needed
                    if url.scheme == "moviq" {
                        print("✅ MOVIQ deep link detected: \(url.absoluteString)")
                    }
                }
        }
    }
}
