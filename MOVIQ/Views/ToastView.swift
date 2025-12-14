import SwiftUI

struct ToastView: View {
    let message: String
    let type: ToastType
    var onDismiss: () -> Void
    
    enum ToastType {
        case error
        case info
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type == .error ? "exclamationmark.triangle.fill" : "info.circle.fill")
                .foregroundColor(type == .error ? Color(hex: "#FF4CAB") : Color(hex: "#A259FF"))
            
            Text(message)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding()
        .background(Color(hex: "#32283C"))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
        .padding(.horizontal, 16)
        .transition(.move(edge: .top).combined(with: .opacity))
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                onDismiss()
            }
        }
    }
}
