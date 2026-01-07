//
//  VisualQuizStartView.swift
//  MOVIQ
//
//  Created for Visual Quiz Mode
//

import SwiftUI

struct VisualQuizStartView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedRounds: Int? = 5
    @State private var selectedProducer: String = "All"
    @State private var selectedCategory: String = "All"
    @State private var navigateToGame = false
    
    private let roundsOptions = [5, 10, 15, 20]
    private let producers = ["All", "Disney", "Marvel", "Pixar", "Warner Bros", "Universal"]
    private let categories = ["All", "Action", "Comedy", "Animation", "Sci-Fi", "Horror"]
    
    private let lottieFile = "joystick"
    
    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let w = geo.size.width
            let isSmallScreen = h < 700
            
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(red: 26/255, green: 0, blue: 40/255),
                        Color(red: 60/255, green: 0, blue: 97/255)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    // Back Button
                    HStack {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: h * 0.028, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, h * 0.02)
                    
                    Spacer().frame(height: h * 0.02)
                    
                    // Title
                    VStack(spacing: 4) {
                        Text("Visual Quiz")
                            .font(.system(size: h * 0.032, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Identify movie posters/scenes")
                            .foregroundColor(.white.opacity(0.7))
                            .font(.system(size: h * 0.018))
                    }
                    
                    Spacer().frame(height: h * 0.03)
                    
                    // Animation
                    LottieView(filename: lottieFile)
                        .frame(width: w * 0.5, height: w * 0.5)
                    
                    Spacer().frame(height: h * 0.03)
                    
                    // Round Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Number of Rounds")
                            .foregroundColor(.white)
                            .font(.system(size: h * 0.019, weight: .semibold))
                        
                        HStack(spacing: 12) {
                            ForEach(roundsOptions, id: \.self) { r in
                                VisualRoundChip(
                                    value: r,
                                    isSelected: selectedRounds == r,
                                    fontSize: h * 0.019
                                ) {
                                    selectedRounds = r
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: h * 0.025)
                    
                    // Producer Selection
                    VisualSwipeSelector(
                        title: "Production Studio",
                        options: producers,
                        selectedOption: $selectedProducer,
                        titleFontSize: h * 0.02,
                        contentFontSize: h * 0.024,
                        height: h * 0.075
                    )
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: h * 0.02)
                    
                    // Category Selection
                    VisualSwipeSelector(
                        title: "Genre/Category",
                        options: categories,
                        selectedOption: $selectedCategory,
                        titleFontSize: h * 0.02,
                        contentFontSize: h * 0.024,
                        height: h * 0.075
                    )
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: h * 0.03)
                    
                    // Start Button
                    Button(action: {
                        if selectedRounds != nil {
                            navigateToGame = true
                        }
                    }) {
                        Text("Start Quiz")
                            .font(.system(size: h * 0.022, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: h * 0.065)
                            .foregroundColor(.white)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                selectedRounds == nil
                                ? AnyShapeStyle(Color.white.opacity(0.15))
                                : AnyShapeStyle(Color(red: 184/255, green: 107/255, blue: 255/255))
                            )
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, h * 0.04)
                    .disabled(selectedRounds == nil)
                    
                    // Navigation
                    NavigationLink(
                        destination:
                            selectedRounds != nil ?
                            AnyView(
                                VisualQuizView(
                                    viewModel: VisualQuizViewModel(
                                        rounds: selectedRounds!,
                                        category: selectedCategory,
                                        producer: selectedProducer
                                    )
                                )
                            )
                            :
                            AnyView(EmptyView()),
                        isActive: $navigateToGame
                    ) {
                        EmptyView()
                    }
                    .hidden()
                }
            }
        }
        .navigationBarHidden(true)
        .toolbar(.hidden)
    }
}

// MARK: - Components (Matching Visual Quiz Style)

private struct VisualRoundChip: View {
    let value: Int
    let isSelected: Bool
    let fontSize: CGFloat
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text("\(value)")
                .font(.system(size: fontSize, weight: isSelected ? .bold : .regular))
                .foregroundColor(isSelected ? .white : .white.opacity(0.8))
                .frame(minWidth: 50, minHeight: 40)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            isSelected
                            ? Color(red: 184/255, green: 107/255, blue: 255/255).opacity(0.25)
                            : Color.white.opacity(0.08)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isSelected ? Color(red: 184/255, green: 107/255, blue: 255/255) : Color.white.opacity(0.3),
                            lineWidth: 1.5
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

private struct VisualSwipeSelector: View {
    let title: String
    let options: [String]
    @Binding var selectedOption: String
    let titleFontSize: CGFloat
    let contentFontSize: CGFloat
    let height: CGFloat
    
    @State private var currentIndex: Int = 0
    @State private var slideOffset: CGFloat = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .foregroundColor(.white.opacity(0.9))
                .font(.system(size: titleFontSize, weight: .semibold))
            
            Text("Swipe left or right")
                .foregroundColor(.white.opacity(0.5))
                .font(.system(size: titleFontSize * 0.65))
            
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.1))
                    .frame(height: height)
                
                // Arrows
                HStack {
                    Text("◀")
                        .font(.system(size: contentFontSize * 0.75))
                        .foregroundColor(.white.opacity(currentIndex > 0 ? 0.8 : 0.15))
                    
                    Spacer()
                    
                    Text("▶")
                        .font(.system(size: contentFontSize * 0.75))
                        .foregroundColor(.white.opacity(currentIndex < options.count - 1 ? 0.8 : 0.15))
                }
                .padding(.horizontal, 18)
                
                // Content
                Text(options[currentIndex])
                    .font(.system(size: contentFontSize, weight: .bold))
                    .foregroundColor(.white)
                    .offset(x: slideOffset)
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                         slideOffset = value.translation.width / 1.5
                    }
                    .onEnded { value in
                        let threshold: CGFloat = 40
                        if value.translation.width < -threshold {
                            if currentIndex < options.count - 1 {
                                withAnimation {
                                    currentIndex += 1
                                    selectedOption = options[currentIndex]
                                }
                            } else {
                                withAnimation(.spring(response: 0.3)) { slideOffset = -20 }
                            }
                        } else if value.translation.width > threshold {
                            if currentIndex > 0 {
                                withAnimation {
                                    currentIndex -= 1
                                    selectedOption = options[currentIndex]
                                }
                            } else {
                                withAnimation(.spring(response: 0.3)) { slideOffset = 20 }
                            }
                        }
                        withAnimation { slideOffset = 0 }
                    }
            )
        }
        .onAppear {
            if let index = options.firstIndex(of: selectedOption) {
                currentIndex = index
            }
        }
    }
}
