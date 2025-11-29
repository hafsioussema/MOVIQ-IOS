//
//  FaceBounds.swift
//  MOVIQ
//
//  Face detection bounds model for Vision AI
//

import Foundation

/// Represents the normalized bounding box coordinates of a detected face
/// All values are normalized between 0.0 and 1.0 relative to image dimensions
struct FaceBounds: Codable, Equatable {
    let x: CGFloat      // Normalized x coordinate (0.0 - 1.0)
    let y: CGFloat      // Normalized y coordinate (0.0 - 1.0)
    let width: CGFloat  // Normalized width (0.0 - 1.0)
    let height: CGFloat // Normalized height (0.0 - 1.0)
    
    init(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
    
    /// Convert normalized coordinates to pixel coordinates for a given container size
    func toPixelCoordinates(containerWidth: CGFloat, containerHeight: CGFloat) -> (x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        return (
            x: x * containerWidth,
            y: y * containerHeight,
            width: width * containerWidth,
            height: height * containerHeight
        )
    }
}

// MARK: - FilmSubject Extension (defined in GeminiService.swift)
extension FilmSubject: Identifiable {
    /// Unique identifier for SwiftUI lists
    var id: String { label + type }
    
    /// Convert bounding box to FaceBounds if available
    var faceBounds: FaceBounds? {
        guard let bbox = bounding_box, bbox.count >= 4 else { return nil }
        let x1 = CGFloat(bbox[0])
        let y1 = CGFloat(bbox[1])
        let x2 = CGFloat(bbox[2])
        let y2 = CGFloat(bbox[3])
        return FaceBounds(x: x1, y: y1, width: x2 - x1, height: y2 - y1)
    }
}

