//
//  VisionAnimationComponents.swift
//  MOVIQ
//
//  Vision AI Animation Components - Face Detection Effects
//

import SwiftUI

// MARK: - Vision Background Aura
struct VisionBackgroundAura: View {
    @State private var offset: CGFloat = -80
    
    var body: some View {
        RadialGradient(
            gradient: Gradient(colors: [
                Color.cyan.opacity(0.3),
                Color.clear
            ]),
            center: .center,
            startRadius: 20,
            endRadius: 300
        )
        .offset(x: offset, y: 0)
        .onAppear {
            withAnimation(
                Animation.linear(duration: 6.0)
                    .repeatForever(autoreverses: true)
            ) {
                offset = 80
            }
        }
    }
}

// MARK: - Vision Scanner Overlay
struct VisionScannerOverlay: View {
    let isActive: Bool
    let detectedSubjects: [FilmSubject]
    let faceBounds: FaceBounds?
    let analysisType: String
    let containerSize: CGSize
    
    @State private var scanOffset: CGFloat = -1.0
    
    var body: some View {
        ZStack {
            if isActive {
                // Dark overlay during scan
                Color.black.opacity(0.25)
                
                // Global horizontal scan line (while waiting for face detection)
                scanningLine
                
                // Vignette effect
                RadialGradient(
                    gradient: Gradient(colors: [
                        Color.clear,
                        Color.black.opacity(0.35)
                    ]),
                    center: .center,
                    startRadius: 100,
                    endRadius: 300
                )
            }
            
            // Face detection effect - ONLY for actor analysis
            if analysisType == "actor" && containerSize.width > 0 {
                if isActive {
                    if let faceBounds = faceBounds {
                        // Face detected - show effect around detected face
                        FaceScanEffect(
                            faceBounds: faceBounds,
                            containerSize: containerSize,
                            isAnalyzing: true
                        )
                    } else {
                        // Searching for face - show effect in center
                        let searchSize = min(containerSize.width, containerSize.height) * 0.5
                        let searchBounds = FaceBounds(
                            x: (containerSize.width - searchSize) / (2 * containerSize.width),
                            y: (containerSize.height - searchSize) / (2 * containerSize.height),
                            width: searchSize / containerSize.width,
                            height: searchSize / containerSize.height
                        )
                        FaceScanEffect(
                            faceBounds: searchBounds,
                            containerSize: containerSize,
                            isAnalyzing: true
                        )
                    }
                } else if let faceBounds = faceBounds {
                    // Analysis complete - show static effect
                    FaceScanEffect(
                        faceBounds: faceBounds,
                        containerSize: containerSize,
                        isAnalyzing: false
                    )
                }
            }
        }
        .onAppear {
            if isActive {
                startScanning()
            }
        }
        .onChange(of: isActive) { newValue in
            if newValue {
                startScanning()
            } else {
                scanOffset = -1.0
            }
        }
    }
    
    private var scanningLine: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.clear,
                        Color.cyan,
                        Color.clear
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 3)
            .offset(y: scanOffset * (containerSize.height / 2))
    }
    
    private func startScanning() {
        scanOffset = -1.0
        withAnimation(
            Animation.linear(duration: 1.6)
                .repeatForever(autoreverses: false)
        ) {
            scanOffset = 1.0
        }
    }
}

// MARK: - Face Scan Effect (Iron Man HUD / Cyberpunk Style)
struct FaceScanEffect: View {
    let faceBounds: FaceBounds
    let containerSize: CGSize
    let isAnalyzing: Bool
    
    @State private var pulse: CGFloat = 0.99
    @State private var scanProgress: CGFloat = 0.0
    
    var body: some View {
        let pixels = faceBounds.toPixelCoordinates(
            containerWidth: containerSize.width,
            containerHeight: containerSize.height
        )
        
        // Expand slightly for better visual (5% margin)
        let expandedWidth = pixels.width * 1.05
        let expandedHeight = pixels.height * 1.05
        let expandedX = pixels.x - (expandedWidth - pixels.width) / 2
        let expandedY = pixels.y - (expandedHeight - pixels.height) / 2
        
        // Clamp to container bounds
        let finalX = min(max(expandedX, 0), containerSize.width - expandedWidth)
        let finalY = min(max(expandedY, 0), containerSize.height - expandedHeight)
        let finalWidth = min(max(expandedWidth, 50), containerSize.width)
        let finalHeight = min(max(expandedHeight, 50), containerSize.height)
        
        ZStack {
            // Professional elegant frame
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: 2.5)
                .frame(width: finalWidth, height: finalHeight)
                .scaleEffect(pulse)
            
            // Discrete scan line (only during analysis)
            if isAnalyzing {
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.clear,
                                accentColor.opacity(0.4),
                                accentColor.opacity(0.7),
                                accentColor.opacity(0.4),
                                Color.clear
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: finalWidth, height: 2)
                    .offset(y: (scanProgress * finalHeight) - (finalHeight / 2))
                    .blendMode(.screen)
                    .opacity(0.5)
            }
            
            // Professional badge
            VStack(spacing: 4) {
                Text(isAnalyzing ? "🔍 Scanning..." : "✅ Face Detected")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("MOVIQ Vision AI")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(accentColor.opacity(0.9))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.black.opacity(0.85))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(accentColor.opacity(0.7), lineWidth: 1)
                    )
            )
            .offset(y: (finalHeight / 2) - 25)
        }
        .position(x: finalX + finalWidth / 2, y: finalY + finalHeight / 2)
        .onAppear {
            startAnimations()
        }
    }
    
    private var accentColor: Color {
        Color.cyan
    }
    
    private var borderColor: Color {
        isAnalyzing ? accentColor : Color(red: 0, green: 0.74, blue: 0.83)
    }
    
    private func startAnimations() {
        // Professional simple pulse animation
        withAnimation(
            Animation.easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
        ) {
            pulse = 1.01
        }
        
        // Scan progress animation
        if isAnalyzing {
            scanProgress = 0.0
            withAnimation(
                Animation.linear(duration: 2.5)
                    .repeatForever(autoreverses: false)
            ) {
                scanProgress = 1.0
            }
        }
    }
}

// MARK: - Enhanced Movie Card Placeholder (for loading state)
struct EnhancedMovieCardPlaceholder: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
                .frame(width: 140, height: 200)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 100, height: 12)
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 80, height: 10)
            }
            .padding(.horizontal, 4)
        }
        .opacity(isAnimating ? 0.5 : 1.0)
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 1.0)
                    .repeatForever(autoreverses: true)
            ) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Empty Actor State
struct EmptyActorStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 56, height: 56)
                
                Image(systemName: "film.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Text("No movies found")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
            
            Text("Try with another image or actor")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

// MARK: - Info Banner
struct InfoBanner: View {
    let icon: String
    let iconTint: Color
    let backgroundColor: Color
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(iconTint.opacity(0.16))
                    .frame(width: 24, height: 24)
                
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(iconTint)
            }
            
            Text(text)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.95))
                .lineSpacing(4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(backgroundColor)
        )
        .padding(.horizontal, 20)
    }
}


