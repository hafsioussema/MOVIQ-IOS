import SwiftUICore

// MARK: - Time Unit View
struct TimeUnitView: View {
    let value: Int
    let unit: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(String(format: "%02d", value))
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color(hex: "FFD700"))
                .frame(width: 50, height: 50)
                .background(Color.black.opacity(0.3))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "FFD700").opacity(0.3), lineWidth: 1)
                )
            
            Text(unit)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
        }
    }
}
