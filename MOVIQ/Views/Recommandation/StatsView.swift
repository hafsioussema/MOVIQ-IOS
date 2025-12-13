import SwiftUI

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()
    @State private var isVisible = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Premium Dark Background
            Color(hex: "0F0F1A").ignoresSafeArea()
            
            // Animated Gradient Mesh
            GeometryReader { proxy in
                ZStack {
                    Circle()
                        .fill(Color(hex: "6B4CE5").opacity(0.2))
                        .frame(width: proxy.size.width * 0.8)
                        .offset(x: proxy.size.width * 0.4, y: -proxy.size.height * 0.2)
                        .blur(radius: 60)
                    
                    Circle()
                        .fill(Color(hex: "00BCD4").opacity(0.15))
                        .frame(width: proxy.size.width * 0.6)
                        .offset(x: -proxy.size.width * 0.2, y: proxy.size.height * 0.4)
                        .blur(radius: 60)
                }
            }
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "arrow.left")
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        Text("Your DNA")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // Invisible spacer for balance
                        Color.clear.frame(width: 44, height: 44)
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    if let stats = viewModel.viewingStats {
                        // 1. Key Metrics Grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            PremiumStatCard(
                                icon: "film.fill",
                                value: "\(stats.totalMoviesWatched)",
                                label: "Movies",
                                color: Color(hex: "7F5AF0")
                            )
                            PremiumStatCard(
                                icon: "clock.fill",
                                value: String(format: "%.1f", stats.totalHoursWatched),
                                label: "Hours",
                                color: Color(hex: "2CB67D")
                            )
                            PremiumStatCard(
                                icon: "star.fill",
                                value: String(format: "%.1f", stats.averageRating),
                                label: "Avg Rating",
                                color: Color(hex: "FF8906")
                            )
                            PremiumStatCard(
                                icon: "flame.fill",
                                value: viewModel.getStreakInfo(),
                                label: "Streak",
                                color: Color(hex: "FF3D00")
                            )
                        }
                        .padding(.horizontal)
                        .opacity(isVisible ? 1 : 0)
                        .offset(y: isVisible ? 0 : 20)
                        
                        // 2. Hero Cards (Genre & Mood)
                        HStack(spacing: 16) {
                            HeroStatCard(
                                title: "Top Genre",
                                value: stats.favoriteGenre ?? "N/A",
                                icon: "square.stack.3d.up.fill",
                                gradient: LinearGradient(colors: [Color(hex: "FF2E93"), Color(hex: "FF87AB")], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            
                            HeroStatCard(
                                title: "Vibe",
                                value: stats.dominantMood?.capitalized ?? "Neutral",
                                icon: "face.smiling.fill",
                                gradient: LinearGradient(colors: [Color(hex: "00C6FF"), Color(hex: "0072FF")], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                        }
                        .padding(.horizontal)
                        .opacity(isVisible ? 1 : 0)
                        .offset(y: isVisible ? 0 : 30)
                        .animation(.easeOut.delay(0.1), value: isVisible)
                        
                        // 3. Radar Chart
                        if !stats.genreBreakdown.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Label("Taste Profile", systemImage: "chart.pie.fill")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.9))
                                
                                ZStack {
                                    Color.white.opacity(0.05)
                                    RadarChart(data: stats.genreBreakdown)
                                        .frame(height: 250)
                                        .padding()
                                }
                                .cornerRadius(24)
                            }
                            .padding(.horizontal)
                            .opacity(isVisible ? 1 : 0)
                            .offset(y: isVisible ? 0 : 40)
                            .animation(.easeOut.delay(0.2), value: isVisible)
                        }
                        
                        // 4. Mood Wave
                        if !viewModel.moodDistribution.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Label("Emotional Journey", systemImage: "waveform.path.ecg")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.9))
                                
                                VStack(spacing: 12) {
                                    ForEach(Array(viewModel.moodDistribution.prefix(4)), id: \.mood) { mood, count in
                                        MoodBar(mood: mood, count: count, max: viewModel.moodDistribution.map{$0.count}.max() ?? 1)
                                    }
                                }
                                .padding(20)
                                .background(Color.white.opacity(0.05))
                                .cornerRadius(24)
                            }
                            .padding(.horizontal)
                            .opacity(isVisible ? 1 : 0)
                            .offset(y: isVisible ? 0 : 50)
                            .animation(.easeOut.delay(0.3), value: isVisible)
                        }
                        
                    } else if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity, minHeight: 300)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.fetchStatistics()
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                isVisible = true
            }
        }
    }
}

// MARK: - Components

struct PremiumStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .padding(10)
                    .background(color.opacity(0.2))
                    .clipShape(Circle())
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(16)
        .frame(height: 110)
        .background(
            LinearGradient(
                colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

struct HeroStatCard: View {
    let title: String
    let value: String
    let icon: String
    let gradient: LinearGradient
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            gradient
            
            VStack(alignment: .leading, spacing: 4) {
                Spacer()
                Text(title.uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1)
                    .foregroundColor(.white.opacity(0.8))
                
                Text(value)
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            .padding(16)
            
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.2))
                .position(x: 120, y: 30) // Approximate position
        }
        .frame(height: 120)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

struct RadarChart: View {
    let data: [String: Int]
    
    private var sortedData: [(key: String, value: Int)] {
        Array(data.sorted { $0.value > $1.value }.prefix(5))
    }
    
    private var maxValue: Double {
        Double(sortedData.map { $0.value }.max() ?? 1)
    }
    
    var body: some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let radius = min(proxy.size.width, proxy.size.height) / 2 * 0.8
            
            ZStack {
                // Background Web
                backgroundWeb(center: center, radius: radius)
                
                // Data Shape
                if !sortedData.isEmpty {
                    generatePath(center: center, radius: radius)
                        .fill(Color(hex: "6B4CE5").opacity(0.3))
                    
                    generatePath(center: center, radius: radius)
                        .stroke(Color(hex: "6B4CE5"), lineWidth: 2)
                }
                
                // Labels
                radarLabels(center: center, radius: radius)
            }
        }
    }
    
    private func backgroundWeb(center: CGPoint, radius: CGFloat) -> some View {
        ForEach([0.25, 0.5, 0.75, 1.0], id: \.self) { scale in
            PolygonShape(sides: 5, radius: Double(radius * scale), center: center)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        }
    }
    
    private func radarLabels(center: CGPoint, radius: CGFloat) -> some View {
        ForEach(0..<sortedData.count, id: \.self) { index in
            let item = sortedData[index]
            let totalCount = Double(sortedData.count)
            let angle = (Double(index) / totalCount) * 2 * .pi - .pi / 2
            let labelX = center.x + CGFloat(cos(angle)) * (radius + 20)
            let labelY = center.y + CGFloat(sin(angle)) * (radius + 20)
            
            Text(item.key)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.7))
                .position(x: labelX, y: labelY)
        }
    }
    
    private func generatePath(center: CGPoint, radius: CGFloat) -> Path {
        Path { path in
            for (index, item) in sortedData.enumerated() {
                let angle = (Double(index) / Double(sortedData.count)) * 2 * .pi - .pi / 2
                let valueScale = Double(item.value) / maxValue
                let pointRadius = Double(radius) * valueScale
                let x = center.x + CGFloat(cos(angle) * pointRadius)
                let y = center.y + CGFloat(sin(angle) * pointRadius)
                
                if index == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            path.closeSubpath()
        }
    }
}

struct PolygonShape: Shape {
    let sides: Int
    let radius: Double
    let center: CGPoint
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for i in 0..<sides {
            let angle = (Double(i) / Double(sides)) * 2 * .pi - .pi / 2
            let x = center.x + cos(angle) * radius
            let y = center.y + sin(angle) * radius
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

struct MoodBar: View {
    let mood: String
    let count: Int
    let max: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(mood.capitalized)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                Spacer()
                Text("\(count)%")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 6)
                    
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "00C6FF"), Color(hex: "0072FF")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: proxy.size.width * (Double(count) / Double(max)), height: 6)
                }
            }
            .frame(height: 6)
        }
    }
}


