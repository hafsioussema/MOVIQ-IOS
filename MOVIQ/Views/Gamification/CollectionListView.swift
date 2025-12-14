import SwiftUI

struct CollectionListView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = GamificationViewModel()
    @State private var selectedCard: Card? = nil
    
    // Adaptive Grid
    private let columns = [
        GridItem(.adaptive(minimum: 100), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [
                        Color.black,
                        Color(red: 59/255, green: 10/255, blue: 69/255), // #3B0A45
                        Color(red: 75/255, green: 0, blue: 130/255)   // #4B0082
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack {
                    // Summary Stats
                    if !viewModel.isLoading {
                        HStack {
                            Text("\(ownedCount) / \(viewModel.allCards.count) Cards Collected")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Spacer()
                        }
                        .padding()
                    }
                    
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .tint(Color(red: 184/255, green: 107/255, blue: 255/255))
                            .scaleEffect(1.5)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(viewModel.allCards) { card in
                                    CardItem(
                                        card: card,
                                        isOwned: isOwned(card)
                                    ) {
                                        if isOwned(card) {
                                            selectedCard = card
                                        }
                                    }
                                }
                            }
                            .padding(16)
                        }
                    }
                }
            }
            .navigationTitle("My Collection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
                .onAppear {
                    viewModel.loadData()
                }
        }
        .overlay {
            if let card = selectedCard {
                ZStack {
                    Color.black.opacity(0.8)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation {
                                selectedCard = nil
                            }
                        }
                    
                    CardDetailView(card: card)
                        .padding(24)
                        .transition(.scale.combined(with: .opacity))
                }
                .zIndex(100)
            }
        }
    }
    
    private var ownedCount: Int {
        guard let profile = viewModel.profile else { return 0 }
        return Set(profile.collectionCards.map { $0.cardId }).count
    }
    
    private func isOwned(_ card: Card) -> Bool {
        guard let profile = viewModel.profile else { return false }
        return profile.collectionCards.contains { $0.cardId == card.id }
    }
}

// MARK: - Card Item View
struct CardItem: View {
    let card: Card
    let isOwned: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            withAnimation(.spring()) {
                action()
            }
        }) {
            VStack {
                ZStack {
                    // Card Image or placeholder
                    if isOwned {
                        AsyncImage(url: URL(string: card.imageUrl)) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Color.gray.opacity(0.3)
                        }
                    } else {
                        Color(red: 42/255, green: 42/255, blue: 42/255) // #2A2A2A
                        Text("?")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                    }
                }
                .aspectRatio(0.67, contentMode: .fit) // Poster ratio
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isOwned ? rarityColor(card.rarity) : Color.clear, lineWidth: isOwned ? 2 : 0)
                )
                
                Spacer().frame(height: 8)
                
                Text(isOwned ? card.title : "???")
                    .font(.caption)
                    .foregroundColor(isOwned ? .white : .gray)
                    .lineLimit(1)
            }
        }
        .disabled(!isOwned)
    }
    
    func rarityColor(_ rarity: String) -> Color {
        switch rarity {
        case "COMMON": return Color(red: 176/255, green: 190/255, blue: 197/255) // #B0BEC5
        case "RARE": return Color(red: 66/255, green: 165/255, blue: 245/255)   // #42A5F5
        case "EPIC": return Color(red: 170/255, green: 0, blue: 255/255)        // #AA00FF
        case "LEGENDARY": return Color(red: 255/255, green: 215/255, blue: 0)   // #FFD700
        default: return .white
        }
    }
}

// MARK: - Detail View
struct CardDetailView: View {
    let card: Card
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text(card.rarity)
                .foregroundColor(rarityColor(card.rarity))
                .fontWeight(.bold)
                .font(.subheadline)
                .padding(.top, 8)
            
            AsyncImage(url: URL(string: card.imageUrl)) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                ProgressView()
            }
            .frame(maxHeight: 350)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(rarityColor(card.rarity), lineWidth: 2)
            )
            .shadow(color: rarityColor(card.rarity).opacity(0.3), radius: 10)
            
            Text(card.title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 4) {
                Text("Collection Set")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(card.collectionSetId.replacingOccurrences(of: "_", with: " ").uppercased())
                    .font(.subheadline)
                    .foregroundColor(.white)
            }
            .padding(.bottom, 8)
        }
        .padding(24)
        .background(Color(red: 26/255, green: 26/255, blue: 26/255)) // #1A1A1A
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(rarityColor(card.rarity), lineWidth: 2)
        )
        .shadow(radius: 20)
    }
    
    func rarityColor(_ rarity: String) -> Color {
        switch rarity {
        case "COMMON": return Color(red: 176/255, green: 190/255, blue: 197/255)
        case "RARE": return Color(red: 66/255, green: 165/255, blue: 245/255)
        case "EPIC": return Color(red: 170/255, green: 0, blue: 255/255)
        case "LEGENDARY": return Color(red: 255/255, green: 215/255, blue: 0)
        default: return .white
        }
    }
}
