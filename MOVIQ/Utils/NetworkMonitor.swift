import Foundation
import Network

class NetworkMonitor: ObservableObject {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    @Published var isConnected = true
    @Published var isExpensive = false
    
    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                print("🌐 Network Path Update: \(path.status)")
                // Simple logic: If satisfied, we are good.
                // We avoid active checks because they can fail during handover, causing "Offline" screen to stick.
                self?.isConnected = path.status == .satisfied
                self?.isExpensive = path.isExpensive
            }
        }
        monitor.start(queue: queue)
    }
    
    deinit {
        monitor.cancel()
    }
    
    func retry() {
        // 1. Check current path immediately
        if monitor.currentPath.status == .satisfied {
            print("✅ Retry: Monitor says satisfied. Updating UI.")
            self.isConnected = true
            return
        }
        
        // 2. If monitor is still stubborn, do a quick active check
        print("⚠️ Retry: Monitor says \(monitor.currentPath.status). Trying active check...")
        let url = URL(string: "https://www.google.com")!
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 2.0
        
        URLSession.shared.dataTask(with: request) { [weak self] _, response, _ in
            DispatchQueue.main.async {
                if let httpRaw = response as? HTTPURLResponse, httpRaw.statusCode == 200 {
                    print("✅ Retry: Active check success. Forcing online.")
                    self?.isConnected = true
                } else {
                    print("❌ Retry: Active check failed.")
                    // Do not force false here, keep current state
                }
            }
        }.resume()
    }
}
