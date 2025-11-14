import SwiftUI

struct FeedHeaderView: View {
    @Binding var searchText: String
    @Binding var showFilterMenu: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Logo
                Text("MOVIQ")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .kerning(1.2)
                
                // Search Bar
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14))
                        .foregroundColor(Color.white.opacity(0.5))
                    
                    TextField("", text: $searchText)
                        .placeholder(when: searchText.isEmpty) {
                            Text("Search movies, users...")
                                .foregroundColor(Color.white.opacity(0.4))
                                .font(.system(size: 14))
                        }
                        .foregroundColor(.white)
                        .font(.system(size: 14))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.08))
                .cornerRadius(25)
                
                // Filter Button
                Button(action: { showFilterMenu.toggle() }) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color(hex: "#A259FF"))
                        .frame(width: 44, height: 44)
                        .background(Color(hex: "#A259FF").opacity(0.15))
                        .cornerRadius(22)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .padding(.vertical, 8)
        .background(Color.clear)
    }
}

struct FeedHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            FeedHeaderView(searchText: .constant(""), showFilterMenu: .constant(false))
        }
        .previewDevice("iPhone 14")
    }
}
