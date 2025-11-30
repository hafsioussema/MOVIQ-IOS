import SwiftUI

struct FilterPillsView: View {
    let selectedFilter: FeedFilter
    let onFilterChange: (FeedFilter) -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(FeedFilter.allCases, id: \.self) { filter in
                    Button(action: { 
                        withAnimation(.spring(response: 0.3)) {
                            onFilterChange(filter)
                        }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: filter.icon)
                                .font(.system(size: 12, weight: .semibold))
                            Text(filter.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(selectedFilter == filter ? Color(hex: "#A259FF") : Color.white.opacity(0.05))
                        .foregroundColor(selectedFilter == filter ? .white : Color.white.opacity(0.7))
                        .cornerRadius(18)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

struct FilterPillsView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            FilterPillsView(selectedFilter: .trending, onFilterChange: { _ in })
        }
        .previewDevice("iPhone 14")
    }
}