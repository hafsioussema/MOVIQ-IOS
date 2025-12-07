import SwiftUI

struct DiscoverView: View {
    @Binding var currentRoute: String
    @State private var isAppeared = false
    
    // Enhanced gradients matching RecommandationHomeView
    private let gradients: [[Color]] = [
        [Color(red: 0.4, green: 0.2, blue: 0.9), Color(red: 0.95, green: 0.25, blue: 0.6)],
        [Color(red: 0.1, green: 0.5, blue: 1.0), Color(red: 0.05, green: 0.25, blue: 0.85)],
        [Color(red: 1.0, green: 0.5, blue: 0.15), Color(red: 0.95, green: 0.15, blue: 0.35)],
        [Color(red: 0.15, green: 0.85, blue: 0.65), Color(red: 0.05, green: 0.45, blue: 0.85)],
        [Color(red: 0.85, green: 0.15, blue: 0.85), Color(red: 0.35, green: 0.15, blue: 0.9)]
    ]
    
    var body: some View {
        ZStack {
            // Same background as RecommandationHomeView
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            LinearGradient(
                colors: [
                    Color.black.opacity(0.6),
                    Color.purple.opacity(0.4),
                    Color.black.opacity(0.7)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Content
            VStack(spacing: 0) {
                // Premium header matching RecommandationHomeView
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 56, height: 56)
                                .blur(radius: 10)
                            
                            Image(systemName: "sparkles")
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, .cyan],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .cyan.opacity(0.6), radius: 10, x: 0, y: 4)
                        }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Discover")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, .white.opacity(0.9)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
                            
                            Text("Explore all MOVIQ features")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 68)
                .padding(.bottom, 18)
                .background(
                    ZStack {
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.7),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        
                        Rectangle()
                            .fill(Color.white.opacity(0.05))
                            .blur(radius: 20)
                    }
                    .edgesIgnoringSafeArea(.top)
                )
                .padding(.bottom, 12)
                .opacity(isAppeared ? 1 : 0)
                .offset(y: isAppeared ? 0 : -30)
                
                // Scrollable grid
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Features grid
                        let columns = [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ]
                        LazyVGrid(columns: columns, spacing: 16) {
                            // Suggestion
                            NavigationLink(destination: SuggestionView()) {
                                IconFeatureCard(
                                    systemIcon: "brain.head.profile",
                                    title: "Suggestion",
                                    subtitle: "Personalized movie",
                                    gradient: gradients[0],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())

                            // AI Assistant
                            NavigationLink(destination: ChatbotView()) {
                                IconFeatureCard(
                                    systemIcon: "bubble.left.and.bubble.right",
                                    title: "AI Assistant",
                                    subtitle: "Personalized advice",
                                    gradient: gradients[1],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())

                            // Analysis
                            NavigationLink(destination: VisionView()) {
                                IconFeatureCard(
                                    systemIcon: "camera.viewfinder",
                                    title: "Analysis",
                                    subtitle: "Image recognition",
                                    gradient: gradients[2],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())

                            // Statistics
                            NavigationLink(destination: StatsView()) {
                                IconFeatureCard(
                                    systemIcon: "chart.bar.fill",
                                    title: "Statistics",
                                    subtitle: "Your trends",
                                    gradient: gradients[3],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                            
                            // Watchlist
                            NavigationLink(destination: WatchlistView()) {
                                IconFeatureCard(
                                    systemIcon: "list.bullet.rectangle",
                                    title: "Watchlist",
                                    subtitle: "My playlists",
                                    gradient: gradients[4],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                            
                            // Globe
                            NavigationLink(destination: GlobeView()) {
                                IconFeatureCard(
                                    systemIcon: "globe",
                                    title: "Globe",
                                    subtitle: "Explore by country",
                                    gradient: [Color(hex: "00CED1"), Color(hex: "1E90FF")],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                            
                            // AI Roulette
                            NavigationLink(destination: AIRouletteView()) {
                                IconFeatureCard(
                                    systemIcon: "circle.fill",
                                    title: "AI Roulette",
                                    subtitle: "Holographic wheel",
                                    gradient: [Color(hex: "00FFFF"), Color(hex: "CC00FF")],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                            
                            // Roulette
                            NavigationLink(destination: RouletteEntryView()) {
                                IconFeatureCard(
                                    systemIcon: "die.face.5.fill",
                                    title: "Roulette",
                                    subtitle: "Swipe & discover",
                                    gradient: [Color(hex: "6B4CE5"), Color(hex: "1a1a2e")],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                            
                            // CineEar
                            NavigationLink(destination: CineEarView()) {
                                IconFeatureCard(
                                    systemIcon: "waveform.circle.fill",
                                    title: "CineEar",
                                    subtitle: "Audio Analysis",
                                    gradient: [Color(hex: "8E2DE2"), Color(hex: "4A00E0")],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                            

                            
                            // Advanced Search
                            NavigationLink(destination: AdvancedSearchView()) {
                                IconFeatureCard(
                                    systemIcon: "magnifyingglass",
                                    title: "Search",
                                    subtitle: "Advanced search",
                                    gradient: [Color(hex: "6B4CE5"), Color(hex: "9C27B0")],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                            
                            // Followed Actors
                            NavigationLink(destination: FollowedActorsAndRumorsView()) {
                                IconFeatureCard(
                                    systemIcon: "person.2.fill",
                                    title: "Followed Actors",
                                    subtitle: "My followed actors",
                                    gradient: [Color(hex: "4DABF7"), Color(hex: "2196F3")],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                            
                            // Events
                            NavigationLink(destination: EventsListView()) {
                                IconFeatureCard(
                                    systemIcon: "trophy.fill",
                                    title: "Events",
                                    subtitle: "Cinematic awards",
                                    gradient: [Color(hex: "ffd89b"), Color(hex: "19547b")],
                                    height: 140
                                )
                            }
                            .buttonStyle(EnhancedScaleButtonStyle())
                        }
                        .padding(.horizontal, 20)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 30)
                        
                        Spacer()
                            .frame(height: 100)
                    }
                    .padding(.top, 8)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                isAppeared = true
            }
        }
    }
}
