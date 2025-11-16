// GameMode.swift
import Foundation

struct GameMode: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let iconName: String   // Placeholder icon (SF Symbol or custom later)
}
