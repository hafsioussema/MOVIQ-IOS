import SwiftUI

struct ContentPickerSheet: View {
    @Binding var searchQuery: String
    let searchResults: [TmdbContent]
    let isSearching: Bool
    let onSearch: (String) -> Void
    let onSelect: (TmdbContent) -> Void
    let onDismiss: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#1A1A24").ignoresSafeArea()
                
                VStack(spacing: 16) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(Color(hex: "#8B5CF6"))
                        
                        TextField("Search for a movie or TV show...", text: $searchQuery)
                            .foregroundColor(.white)
                            .onChange(of: searchQuery) { _, newValue in
                                onSearch(newValue)
                            }
                        
                        if !searchQuery.isEmpty {
                            Button(action: { searchQuery = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Results
                    if isSearching {
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#8B5CF6")))
                            .scaleEffect(1.5)
                        Spacer()
                    } else if searchQuery.isEmpty {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 64))
                                .foregroundColor(.gray)
                            Text("Search for a movie or TV show")
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    } else if searchResults.isEmpty {
                        Spacer()
                        Text("No results found")
                            .foregroundColor(.gray)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                                ForEach(searchResults) { content in
                                    VStack {
                                        AsyncImage(url: URL(string: content.posterUrl ?? "")) { phase in
                                            switch phase {
                                            case .empty:
                                                ProgressView()
                                                    .frame(width: 100, height: 150)
                                            case .success(let image):
                                                image
                                                    .resizable()
                                                    .aspectRatio(contentMode: .fill)
                                                    .frame(width: 100, height: 150)
                                                    .clipped()
                                            case .failure:
                                                ZStack {
                                                    Color(hex: "#0A0A0F")
                                                    Image(systemName: "film")
                                                        .foregroundColor(.gray)
                                                        .font(.system(size: 32))
                                                }
                                                .frame(width: 100, height: 150)
                                            @unknown default:
                                                EmptyView()
                                            }
                                        }
                                        .cornerRadius(8)
                                        
                                        Text(content.displayTitle)
                                            .font(.system(size: 10))
                                            .foregroundColor(.gray)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.center)
                                            .frame(width: 100)
                                    }
                                    .onTapGesture {
                                        onSelect(content)
                                    }
                                }
                            }
                            .padding()
                        }
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Search Content")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        onDismiss()
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#8B5CF6"))
                }
            }
        }
    }
}
