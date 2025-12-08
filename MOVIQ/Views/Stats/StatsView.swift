import SwiftUI
import Charts

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()
    @State private var selectedPeriod: StatsPeriod = .week
    @State private var showDetails = false
    @Namespace private var animation
    
    var body: some View {
        ZStack {
            // Background gradient animé
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.2, green: 0.1, blue: 0.3),
                    Color.black
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Header avec titre animé
                    headerView
                    
                    // Période selector
                    periodSelector
                    
                    // Cartes de statistiques principales
                    statsCardsGrid
                    
                    // Graphique d'activité
                    activityChart
                    
                    // Répartition par genre
                    genreDistribution
                    
                    // Top acteurs/films
                    topItemsSection
                    
                    // Temps de visionnage
                    watchTimeSection
                }
                .padding(.horizontal)
                .padding(.top, 20)
                .padding(.bottom, 100)
            }
        }
        .onAppear {
            viewModel.loadStats()
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("Vos Statistiques")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Découvrez votre activité")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Avatar avec badge
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                    )
                
                // Badge de niveau
                Circle()
                    .fill(Color.yellow)
                    .frame(width: 20, height: 20)
                    .overlay(
                        Text("\(viewModel.userLevel)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.black)
                    )
                    .offset(x: 5, y: -5)
            }
        }
        .padding(.top, 10)
    }
    
    // MARK: - Period Selector
    private var periodSelector: some View {
        HStack(spacing: 12) {
            ForEach(StatsPeriod.allCases, id: \.self) { period in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedPeriod = period
                        viewModel.changePeriod(period)
                    }
                }) {
                    Text(period.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(selectedPeriod == period ? .white : .gray)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            ZStack {
                                if selectedPeriod == period {
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [.purple, .pink],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .matchedGeometryEffect(id: "period", in: animation)
                                } else {
                                    Capsule()
                                        .fill(Color.white.opacity(0.1))
                                }
                            }
                        )
                }
            }
        }
    }
    
    // MARK: - Stats Cards Grid
    private var statsCardsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 15) {
            StatsCard(
                title: "Films vus",
                value: "\(viewModel.stats.moviesWatched)",
                icon: "film.fill",
                color: .purple,
                trend: viewModel.stats.moviesTrend
            )
            
            StatsCard(
                title: "Acteurs",
                value: "\(viewModel.stats.actorsDiscovered)",
                icon: "person.2.fill",
                color: .pink,
                trend: viewModel.stats.actorsTrend
            )
            
            StatsCard(
                title: "Temps total",
                value: viewModel.stats.totalWatchTime,
                icon: "clock.fill",
                color: .blue,
                trend: viewModel.stats.timeTrend
            )
            
            StatsCard(
                title: "Streak",
                value: "\(viewModel.stats.currentStreak) j",
                icon: "flame.fill",
                color: .orange,
                trend: viewModel.stats.streakTrend
            )
        }
    }
    
    // MARK: - Activity Chart
    private var activityChart: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Activité")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.05))
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.purple.opacity(0.5), .pink.opacity(0.5)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                
                if #available(iOS 16.0, *) {
                    Chart {
                        ForEach(viewModel.activityData) { data in
                            LineMark(
                                x: .value("Jour", data.day),
                                y: .value("Films", data.count)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .interpolationMethod(.catmullRom)
                            
                            AreaMark(
                                x: .value("Jour", data.day),
                                y: .value("Films", data.count)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        .purple.opacity(0.3),
                                        .pink.opacity(0.1)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .interpolationMethod(.catmullRom)
                        }
                    }
                    .chartXAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisValueLabel()
                                .foregroundStyle(.gray)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisValueLabel()
                                .foregroundStyle(.gray)
                        }
                    }
                    .frame(height: 200)
                    .padding()
                }
            }
        }
    }
    
    // MARK: - Genre Distribution
    private var genreDistribution: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Genres préférés")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.05))
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.blue.opacity(0.5), .purple.opacity(0.5)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                
                VStack(spacing: 12) {
                    ForEach(viewModel.genreData) { genre in
                        GenreBar(genre: genre)
                    }
                }
                .padding()
            }
        }
    }
    
    // MARK: - Top Items Section
    private var topItemsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Top Acteurs")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(viewModel.topActors) { actor in
                        TopActorCard(actor: actor)
                    }
                }
            }
        }
    }
    
    // MARK: - Watch Time Section
    private var watchTimeSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Temps de visionnage")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.purple.opacity(0.3),
                                Color.pink.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                VStack(spacing: 20) {
                    // Cercle de progression
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.1), lineWidth: 15)
                            .frame(width: 150, height: 150)
                        
                        Circle()
                            .trim(from: 0, to: viewModel.watchTimeProgress)
                            .stroke(
                                LinearGradient(
                                    colors: [.purple, .pink, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 15, lineCap: .round)
                            )
                            .frame(width: 150, height: 150)
                            .rotationEffect(.degrees(-90))
                            .animation(.spring(response: 1.0), value: viewModel.watchTimeProgress)
                        
                        VStack {
                            Text("\(Int(viewModel.watchTimeProgress * 100))%")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("de votre objectif")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    HStack(spacing: 30) {
                        VStack {
                            Text("\(viewModel.stats.hoursThisWeek)")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            Text("Cette semaine")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        VStack {
                            Text("\(viewModel.stats.averagePerDay)")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            Text("Par jour")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(30)
            }
        }
    }
}

// MARK: - Stats Card Component
struct StatsCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let trend: Double
    
    @State private var animateValue = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            color.opacity(0.3),
                            color.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(color.opacity(0.5), lineWidth: 1)
                )
            
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(color)
                    
                    Spacer()
                    
                    // Trend indicator
                    HStack(spacing: 2) {
                        Image(systemName: trend >= 0 ? "arrow.up.right" : "arrow.down.right")
                            .font(.system(size: 10, weight: .bold))
                        Text("\(abs(Int(trend)))%")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(trend >= 0 ? .green : .red)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill((trend >= 0 ? Color.green : Color.red).opacity(0.2))
                    )
                }
                
                Spacer()
                
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .scaleEffect(animateValue ? 1 : 0.5)
                    .opacity(animateValue ? 1 : 0)
                
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .frame(height: 130)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                animateValue = true
            }
        }
    }
}

// MARK: - Genre Bar Component
struct GenreBar: View {
    let genre: GenreData
    @State private var animateWidth = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(genre.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(genre.count) films")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.1))
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [genre.color, genre.color.opacity(0.6)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: animateWidth ? geometry.size.width * CGFloat(genre.percentage) : 0)
                        .animation(.spring(response: 1.0, dampingFraction: 0.7).delay(0.2), value: animateWidth)
                }
            }
            .frame(height: 12)
        }
        .onAppear {
            animateWidth = true
        }
    }
}

// MARK: - Top Actor Card Component
struct TopActorCard: View {
    let actor: TopActor
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .bottomTrailing) {
                // Photo de l'acteur
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                    )
                
                // Badge de position
                Circle()
                    .fill(Color.yellow)
                    .frame(width: 25, height: 25)
                    .overlay(
                        Text("#\(actor.rank)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.black)
                    )
                    .offset(x: 5, y: 5)
            }
            
            Text(actor.name)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
            
            Text("\(actor.moviesCount) films")
                .font(.system(size: 10))
                .foregroundColor(.gray)
        }
        .frame(width: 100)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(0.05))
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Preview
struct StatsView_Previews: PreviewProvider {
    static var previews: some View {
        StatsView()
    }
}
