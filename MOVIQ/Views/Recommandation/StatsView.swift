import SwiftUI

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()
    
    var body: some View {
        ZStack {
            AnimatedBackground()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(colors: [Color.white.opacity(0.15), Color.white.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 32, height: 32)
                                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                                Image(systemName: "chart.bar.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(LinearGradient(colors: [.white, .white.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            }
                            Text("Your Stats")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                        }
                        Text("Analysis of your viewing history")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.75))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    
                    if let stats = viewModel.viewingStats {
                        // Key Stats
                        VStack(spacing: 12) {
                            StatsCardRow(
                                icon: "🎬",
                                title: "Movies Watched",
                                value: String(stats.totalMoviesWatched),
                                color: .purple
                            )
                            
                            StatsCardRow(
                                icon: "⏱️",
                                title: "Hours Watched",
                                value: viewModel.formatHours(stats.totalHoursWatched),
                                color: .cyan
                            )
                            
                            StatsCardRow(
                                icon: "⭐",
                                title: "Average Rating",
                                value: String(format: "%.1f/5", stats.averageRating),
                                color: .yellow
                            )
                            
                            StatsCardRow(
                                icon: "🔥",
                                title: "Current Streak",
                                value: viewModel.getStreakInfo(),
                                color: .red
                            )
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
                        .padding()
                        
                        
                        // Top Genre
                        if let favoriteGenre = stats.favoriteGenre {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Favorite Genre")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Button(action: {
                                        // TODO: Navigate to genre details
                                    }) {
                                        Text("See more")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    }
                                }
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                HStack {
                                    Text(favoriteGenre)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text("\(stats.genreBreakdown[favoriteGenre] ?? 0) movies")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [.green.opacity(0.3), .teal.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .cornerRadius(12)
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
                            .padding()
                        }
                        
                        // Genres Breakdown
                        if !viewModel.topGenres.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Top Genres")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                    Spacer()
                                    Button(action: {}) {
                                        Text("See all")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    }
                                }
                                .padding(.horizontal)
                                
                                VStack(spacing: 10) {
                                    ForEach(viewModel.topGenres, id: \.genre) { genre, count in
                                        GenreBar(genre: genre, count: count, maxCount: viewModel.topGenres.first?.1 ?? 1)
                                    }
                                }
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
                            .padding()
                        }
                        
                        // Mood Distribution
                        if !viewModel.moodDistribution.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Mood Analysis")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                    Spacer()
                                    Button(action: {}) {
                                        Text("See all")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    }
                                }
                                .padding(.horizontal)
                                
                                VStack(spacing: 12) {
                                    ForEach(viewModel.moodDistribution, id: \.mood) { mood, count in
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(mood.capitalized)
                                                    .font(.caption)
                                                    .foregroundColor(.white)
                                                
                                                GeometryReader { geometry in
                                                    ZStack(alignment: .leading) {
                                                        RoundedRectangle(cornerRadius: 3)
                                                            .fill(Color.white.opacity(0.1))
                                                        
                                                        let maxCount = viewModel.moodDistribution.first?.1 ?? 1
                                                        let percentage = Double(count) / Double(maxCount)
                                                        
                                                        RoundedRectangle(cornerRadius: 3)
                                                            .fill(Color.cyan)
                                                            .frame(width: geometry.size.width * percentage)
                                                    }
                                                }
                                                .frame(height: 6)
                                            }
                                            
                                            Text("\(count)")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.7))
                                                .frame(width: 30, alignment: .trailing)
                                        }
                                    }
                                }
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
                            .padding()
                        }
                        
                        // Most Watched Actor
                        if let actor = stats.mostWatchedActor {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Favorite Actor")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.7))
                                        
                                        Text(actor)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.yellow)
                                }
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [.yellow.opacity(0.2), .orange.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .cornerRadius(12)
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
                            .padding()
                        }
                    } else if viewModel.isLoading {
                        ProgressView()
                            .frame(maxHeight: .infinity)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "chart.bar")
                                .font(.system(size: 40))
                                .foregroundColor(.white.opacity(0.4))
                            
                            Text("No statistics available")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .frame(maxHeight: 200)
                    }
                    
                    // Refresh Button
                    PrimaryButton(title: "Refresh", systemImage: "arrow.clockwise", isLoading: viewModel.isLoading, gradient: [Color.cyan.opacity(0.9), Color.blue.opacity(0.85)]) {
                        viewModel.fetchStatistics()
                    }
                    .padding()
                }
                .padding(.bottom, 110)
            }
        }
        .navigationTitle("Statistiques")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.fetchStatistics()
        }
    }
}

// MARK: - Stats Card Row
struct StatsCardRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(icon)
                    .font(.system(size: 20))
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.25), lineWidth: 0.6))
    }
}

// MARK: - Genre Bar
struct GenreBar: View {
    let genre: String
    let count: Int
    let maxCount: Int
    
    var percentage: Double {
        Double(count) / Double(maxCount)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(genre)
                    .font(.caption)
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(count)")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [.cyan, .blue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * percentage)
                }
            }
            .frame(height: 8)
        }
    }
}

#Preview {
    NavigationStack {
        StatsView()
    }
}
