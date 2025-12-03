import SwiftUI
import UIKit

struct EventsListView: View {
    @StateObject private var viewModel = EventsViewModel()
    @State private var selectedTab = 0
    @State private var selectedEventType: EventType?
    @State private var isAppeared = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 🎥 Video Background matching Discover
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()
                
                // Gradient Overlay matching Discover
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
                
                VStack(spacing: 0) {
                    // 🌟 Premium Header with Back Button
                    HStack {
                        // Back Button
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Circle().fill(Color.white.opacity(0.15)))
                                .overlay(Circle().stroke(Color.white.opacity(0.3), lineWidth: 1))
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Cinematic Events")
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                            Text("Discover awards & ceremonies")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 12) {
                            // Refresh Button
                            Button(action: { viewModel.refreshEvents() }) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .padding(10)
                                    .background(Circle().fill(Color.white.opacity(0.15)))
                                    .overlay(Circle().stroke(Color.white.opacity(0.3), lineWidth: 1))
                            }
                            
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "9C27B0"), Color(hex: "E91E63")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 48, height: 48)
                                    .shadow(color: Color(hex: "E91E63").opacity(0.5), radius: 10, x: 0, y: 4)
                                
                                Image(systemName: "trophy.fill")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                    
                    // 🔍 Filters
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            PremiumFilterChip(
                                title: "All",
                                isSelected: selectedEventType == nil,
                                color: Color(hex: "9C27B0"),
                                action: {
                                    withAnimation {
                                        selectedEventType = nil
                                        viewModel.loadAllEvents(type: nil)
                                    }
                                }
                            )
                            PremiumFilterChip(
                                title: "Oscars",
                                isSelected: selectedEventType == .oscars,
                                color: Color(hex: "E91E63"),
                                action: {
                                    withAnimation {
                                        selectedEventType = .oscars
                                        viewModel.loadAllEvents(type: .oscars)
                                    }
                                }
                            )
                            PremiumFilterChip(
                                title: "Golden Globes",
                                isSelected: selectedEventType == .goldenGlobes,
                                color: Color(hex: "FFC107"),
                                action: {
                                    withAnimation {
                                        selectedEventType = .goldenGlobes
                                        viewModel.loadAllEvents(type: .goldenGlobes)
                                    }
                                }
                            )
                            PremiumFilterChip(
                                title: "César",
                                isSelected: selectedEventType == .cesar,
                                color: Color(hex: "2196F3"),
                                action: {
                                    withAnimation {
                                        selectedEventType = .cesar
                                        viewModel.loadAllEvents(type: .cesar)
                                    }
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 20)
                    
                    // Modern Tabs
                    HStack(spacing: 0) {
                        EventTabButton(title: "Upcoming", isSelected: selectedTab == 0) { selectedTab = 0 }
                        EventTabButton(title: "Finished", isSelected: selectedTab == 1) { selectedTab = 1 }
                    }
                    .background(Color.black.opacity(0.3))
                    .clipShape(Capsule())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    
                    // Content
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .tint(.white)
                    } else if eventsToShow.isEmpty {
                        EmptyStateView()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 20) {
                                ForEach(eventsToShow) { event in
                                    NavigationLink(destination: EventDetailView(eventId: event.id)) {
                                        PremiumEventCard(event: event)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 40)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                viewModel.loadAllEvents()
                withAnimation { isAppeared = true }
            }
            .onChange(of: selectedEventType) { newType in
                viewModel.loadAllEvents(type: newType)
            }
        }
    }
    
    private var eventsToShow: [Event] {
        switch selectedTab {
        case 0: return viewModel.upcomingEvents
        case 1: return viewModel.finishedEvents
        default: return []
        }
    }
}

struct PremiumFilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected ? color : Color.white.opacity(0.1)
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? color : Color.white.opacity(0.2), lineWidth: 1)
                )
        }
    }
}

struct EventTabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(isSelected ? .white : .gray)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    isSelected ? Color(hex: "9C27B0") : Color.clear
                )
                .clipShape(Capsule())
        }
    }
}

struct PremiumEventCard: View {
    let event: Event
    
    var body: some View {
        VStack(spacing: 0) {
            // Banner Image
            ZStack(alignment: .top) {
                if let bannerUrl = event.bannerUrl, !bannerUrl.isEmpty, let url = URL(string: bannerUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            Color(hex: "2D2D3A")
                                .frame(height: 200)
                                .overlay(ProgressView().tint(.white))
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 200)
                                .frame(maxWidth: .infinity, alignment: .top) // Align top to keep heads/logos visible
                                .clipped()
                                .background(Color(hex: "1E1E2C")) // Fallback background
                        case .failure(_):
                            Color(hex: "2D2D3A")
                                .frame(height: 200)
                                .overlay(
                                    Image(systemName: "exclamationmark.triangle")
                                        .foregroundStyle(.white.opacity(0.5))
                                )
                        @unknown default:
                            Color(hex: "2D2D3A").frame(height: 200)
                        }
                    }
                    .frame(height: 200)
                    .clipped()
                } else {
                    Color(hex: "2D2D3A")
                        .frame(height: 200)
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundStyle(.white.opacity(0.2))
                                .font(.system(size: 40))
                        )
                }
                
                // Gradient Overlay
                LinearGradient(
                    colors: [.clear, Color(hex: "1E1E2C").opacity(0.9)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                // Badges
                HStack {
                    // Type Badge
                    HStack(spacing: 4) {
                        Image(systemName: "film.fill")
                            .font(.system(size: 10))
                        Text(event.type.rawValue)
                            .font(.system(size: 12, weight: .bold))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .foregroundStyle(.white)
                    
                    Spacer()
                    
                    if let status = event.status {
                        PremiumStatusBadge(status: status)
                    }
                }
                .padding(16)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(event.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                    
                    HStack(spacing: 16) {
                        HStack(spacing: 6) {
                            Image(systemName: "trophy.fill")
                                .foregroundStyle(Color(hex: "9C27B0"))
                                .font(.system(size: 14))
                            Text("\(event.edition)\(ordinalSuffix(event.edition)) Edition")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        
                        HStack(spacing: 6) {
                            Image(systemName: "calendar")
                                .foregroundStyle(Color(hex: "E91E63"))
                                .font(.system(size: 14))
                            Text(formatDate(event.startDate))
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                }
                
                Text(event.description)
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(2)
                
                // Stats
                HStack(spacing: 0) {
                    if event.totalParticipants > 0 {
                        EventStatItem(
                            icon: "person.2.fill",
                            value: "\(event.totalParticipants)",
                            label: "Participants",
                            color: Color(hex: "9C27B0")
                        )
                        
                        Divider()
                            .background(Color.white.opacity(0.1))
                            .frame(height: 30)
                        
                        EventStatItem(
                            icon: "brain.head.profile",
                            value: "\(event.totalPredictions)",
                            label: "Predictions",
                            color: Color(hex: "E91E63")
                        )
                    } else {
                        HStack {
                            Image(systemName: "play.fill")
                                .foregroundStyle(Color.green)
                            Text("Ouvert aux prédictions")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color.green)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(12)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(20)
        }
        .background(Color(hex: "1E1E2C").opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color(hex: "9C27B0").opacity(0.3), radius: 16, x: 0, y: 8)
    }
    
    private func ordinalSuffix(_ number: Int) -> String {
        let lastDigit = number % 10
        let lastTwoDigits = number % 100
        if lastTwoDigits >= 11 && lastTwoDigits <= 13 { return "th" }
        switch lastDigit {
        case 1: return "st"
        case 2: return "nd"
        case 3: return "rd"
        default: return "th"
        }
    }

    private func formatDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = inputFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "d MMM yyyy"
            outputFormatter.locale = Locale(identifier: "fr_FR")
            return outputFormatter.string(from: date)
        }
        
        return String(dateString.prefix(10))
    }
}

struct EventStatItem: View {
    let icon: String
    let value: String
    let label: String
    var color: Color = Color(hex: "9C27B0")
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .font(.system(size: 14))
                Text(value)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
    }
}

struct PremiumStatusBadge: View {
    let status: EventStatus
    
    var body: some View {
        Text(status.rawValue.uppercased())
            .font(.system(size: 10, weight: .bold))
            .tracking(1)
            .foregroundStyle(statusColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(statusColor.opacity(0.2))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(statusColor.opacity(0.5), lineWidth: 1)
            )
    }
    
    private var statusColor: Color {
        switch status {
        case .upcoming: return Color(hex: "4CAF50")
        case .ongoing: return Color(hex: "2196F3")
        case .finished: return Color(hex: "9E9E9E")
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 100, height: 100)
                Image(systemName: "calendar.badge.exclamationmark")
                    .font(.system(size: 48))
                    .foregroundStyle(.white.opacity(0.5))
            }
            
            VStack(spacing: 8) {
                Text("No Events Found")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                Text("Try adjusting your filters to see more results.")
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}
