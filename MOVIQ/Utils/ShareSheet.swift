import SwiftUI
import UIKit

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: applicationActivities
        )
        
        // Customize the share sheet appearance
        controller.completionWithItemsHandler = { activityType, completed, returnedItems, error in
            if completed {
                print("✅ Successfully shared via \(activityType?.rawValue ?? "unknown")")
            } else if let error = error {
                print("❌ Error sharing: \(error.localizedDescription)")
            }
        }
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}
