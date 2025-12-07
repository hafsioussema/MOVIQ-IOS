import SwiftUI

struct DiscoverView: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(.system(size: 80))
                .foregroundColor(.primaryPurple)
            
            Text("Discover")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Text("Explore new content and opportunities")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}

#Preview {
    DiscoverView()
        .background(Color.black)
}

