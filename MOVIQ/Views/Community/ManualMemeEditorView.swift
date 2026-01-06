import SwiftUI
import UIKit

// ============================================================================
// DATA MODEL - Normalized Coordinates (0..1 relative to image bounds)
// ============================================================================

struct NormalizedTextItem: Identifiable, Equatable, Codable {
    let id: UUID
    var text: String
    var centerX: CGFloat      // 0.0 = left edge, 1.0 = right edge of image
    var centerY: CGFloat      // 0.0 = top edge, 1.0 = bottom edge of image
    var scale: CGFloat        // 1.0 = 48pt base size
    var rotation: Double      // degrees
    var colorHex: String      // Store color as hex for Codable
    
    static let baseFontSize: CGFloat = 48
    static let minScale: CGFloat = 0.33   // ~16pt minimum
    static let maxScale: CGFloat = 2.5    // ~120pt maximum
    
    var effectiveFontSize: CGFloat {
        Self.baseFontSize * scale
    }
    
    var color: Color {
        get { Color(hex: colorHex) }
        set { colorHex = newValue.toHex() }
    }
    
    init(
        id: UUID = UUID(),
        text: String = "TAP TO EDIT",
        centerX: CGFloat = 0.5,
        centerY: CGFloat = 0.5,
        scale: CGFloat = 1.0,
        rotation: Double = 0,
        color: Color = .white
    ) {
        self.id = id
        self.text = text
        self.centerX = centerX
        self.centerY = centerY
        self.scale = scale
        self.rotation = rotation
        self.colorHex = color.toHex()
    }
}

// ============================================================================
// MAIN VIEW - Production-Ready Meme Editor
// ============================================================================

struct ManualMemeEditorView: View {
    @ObservedObject var viewModel: MemeViewModel
    let template: MemeTemplate
    @Environment(\.presentationMode) var presentationMode
    
    // State
    @State private var textItems: [NormalizedTextItem] = []
    @State private var selectedItemId: UUID?
    @State private var editingItemId: UUID?
    @State private var isSaving = false
    @State private var loadedImage: UIImage?
    
    // Canvas geometry
    @State private var canvasSize: CGSize = .zero
    @State private var imageRect: CGRect = .zero
    
    // Drag tracking for smooth gestures
    @State private var lastDragTranslation: CGSize = .zero
    
    // Text editing
    // Removed editingText and showingTextEditor as we now edit inline
    
    // Colors
    let accentColor = Color(hex: "#8B5CF6") // Purple from hub
    let accentPink = Color(hex: "#EC4899")
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    topBar
                    canvasArea
                    if selectedItemId != nil {
                        bottomToolbar
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear { loadImage() }
            // Removed Alert for inline editing
            .overlay(savingOverlay)
        }
    }
    
    // ========================================================================
    // COORDINATE CONVERSION
    // ========================================================================
    
    private func normalizedToPixel(_ nx: CGFloat, _ ny: CGFloat) -> CGPoint {
        CGPoint(
            x: imageRect.minX + nx * imageRect.width,
            y: imageRect.minY + ny * imageRect.height
        )
    }
    
    private func pixelToNormalized(_ px: CGFloat, _ py: CGFloat) -> (CGFloat, CGFloat) {
        guard imageRect.width > 0, imageRect.height > 0 else { return (0.5, 0.5) }
        return (
            ((px - imageRect.minX) / imageRect.width).clampedValue(to: 0...1),
            ((py - imageRect.minY) / imageRect.height).clampedValue(to: 0...1)
        )
    }
    
    private func calculateImageRect(canvasSize: CGSize, imageSize: CGSize) -> CGRect {
        guard canvasSize.width > 0, canvasSize.height > 0,
              imageSize.width > 0, imageSize.height > 0 else { return .zero }
        
        let imageAspect = imageSize.width / imageSize.height
        let canvasAspect = canvasSize.width / canvasSize.height
        
        if imageAspect > canvasAspect {
            let height = canvasSize.width / imageAspect
            let top = (canvasSize.height - height) / 2
            return CGRect(x: 0, y: top, width: canvasSize.width, height: height)
        } else {
            let width = canvasSize.height * imageAspect
            let left = (canvasSize.width - width) / 2
            return CGRect(x: left, y: 0, width: width, height: canvasSize.height)
        }
    }
    
    // ========================================================================
    // TOP BAR
    // ========================================================================
    
    private var topBar: some View {
        HStack {
            Button(action: { presentationMode.wrappedValue.dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
            }
            
            Spacer()
            
            Button(action: saveMeme) {
                HStack(spacing: 4) {
                    if isSaving {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .black))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                    }
                    Text("Save")
                        .font(.system(size: 14, weight: .bold))
                }
                .foregroundColor(.black)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    LinearGradient(
                        colors: [accentColor, accentPink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
            }
            .disabled(isSaving || loadedImage == nil)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
    }
    
    // ========================================================================
    // CANVAS AREA
    // ========================================================================
    
    private var canvasArea: some View {
        GeometryReader { geometry in
            ZStack {
                // Background Image
                if let image = loadedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: accentColor))
                        .scaleEffect(1.5)
                }
                
                // Text Items
                ForEach(Array(textItems.enumerated()), id: \.element.id) { index, item in
                    let pixelPos = normalizedToPixel(item.centerX, item.centerY)
                    
                    DraggableTextItemView(
                        item: item,
                        pixelX: pixelPos.x,
                        pixelY: pixelPos.y,
                        isSelected: selectedItemId == item.id,
                        isEditing: editingItemId == item.id,
                        accentColor: accentColor,
                        onSelect: {
                            selectedItemId = item.id
                            editingItemId = nil
                        },
                        onStartEdit: {
                            selectedItemId = item.id
                            editingItemId = item.id
                            // No longer set editingText or showingTextEditor
                        },
                        onTextChange: { newText in
                            textItems[index].text = newText
                        },
                        onPositionChange: { dx, dy in
                            let currentPixel = normalizedToPixel(textItems[index].centerX, textItems[index].centerY)
                            let newX = currentPixel.x + dx
                            let newY = currentPixel.y + dy
                            let (nx, ny) = pixelToNormalized(newX, newY)
                            textItems[index].centerX = nx
                            textItems[index].centerY = ny
                        },
                        onScaleChange: { scaleDelta in
                            let newScale = textItems[index].scale * scaleDelta
                            textItems[index].scale = newScale.clampedValue(to: NormalizedTextItem.minScale...NormalizedTextItem.maxScale)
                        },
                        onRotationChange: { angleDelta in
                            textItems[index].rotation += angleDelta
                        },
                        onDelete: {
                            textItems.removeAll { $0.id == item.id }
                            selectedItemId = nil
                            editingItemId = nil
                        }
                    )
                }
                
                // Floating Add Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: addTextItem) {
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(
                                    LinearGradient(
                                        colors: [accentColor, accentPink],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 8)
                        }
                        .padding(16)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Removed surfaceColor background to show gradient
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                 RoundedRectangle(cornerRadius: 12)
                     .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .contentShape(Rectangle())
            .onAppear {
                canvasSize = geometry.size
                updateImageRect()
            }
            .onChange(of: geometry.size) { newSize in
                canvasSize = newSize
                updateImageRect()
            }
            .onTapGesture { location in
                if !hitTestTextItems(at: location) {
                    deselectAll()
                }
            }
        }
        .padding(8)
    }
    
    private func hitTestTextItems(at location: CGPoint) -> Bool {
        for item in textItems.reversed() {
            let pos = normalizedToPixel(item.centerX, item.centerY)
            let hitRadius = item.effectiveFontSize * CGFloat(item.text.count) * 0.35 + 40
            let distance = sqrt(pow(location.x - pos.x, 2) + pow(location.y - pos.y, 2))
            if distance <= hitRadius {
                if selectedItemId == item.id {
                    editingItemId = item.id
                    // showingTextEditor = true // Removed
                } else {
                    selectedItemId = item.id
                    editingItemId = nil
                }
                return true
            }
        }
        return false
    }
    
    private func updateImageRect() {
        guard let image = loadedImage else { return }
        imageRect = calculateImageRect(canvasSize: canvasSize, imageSize: image.size)
    }
    
    // ========================================================================
    // BOTTOM TOOLBAR
    // ========================================================================
    
    private var bottomToolbar: some View {
        VStack(spacing: 16) {
            if let selectedItem = textItems.first(where: { $0.id == selectedItemId }) {
                colorPickerSection(for: selectedItem)
                deleteButton
            }
        }
        .padding(16)
        .background(
            Color(hex: "#12121A").opacity(0.9)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        )
    }
    
    private func colorPickerSection(for selectedItem: NormalizedTextItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Color")
                .font(.system(size: 12))
                .foregroundColor(.gray)
            
            colorPickerRow(for: selectedItem)
            
            // Size slider
            Text("Size: \(Int(selectedItem.effectiveFontSize))pt")
                .font(.system(size: 12))
                .foregroundColor(accentColor)
                .padding(.top, 8)
            
            if let index = textItems.firstIndex(where: { $0.id == selectedItemId }) {
                Slider(
                    value: Binding(
                        get: { textItems[index].scale },
                        set: { textItems[index].scale = $0 }
                    ),
                    in: NormalizedTextItem.minScale...NormalizedTextItem.maxScale,
                    step: 0.05
                )
                .accentColor(accentColor)
                
                // Rotation slider
                Text("Rotation: \(Int(textItems[index].rotation))°")
                    .font(.system(size: 12))
                    .foregroundColor(accentColor)
                    .padding(.top, 8)
                
                Slider(
                    value: Binding(
                        get: { textItems[index].rotation },
                        set: { textItems[index].rotation = $0 }
                    ),
                    in: -180...180,
                    step: 5
                )
                .accentColor(accentColor)
            }
        }
    }
    
    private func colorPickerRow(for selectedItem: NormalizedTextItem) -> some View {
        let colors: [Color] = [.white, .black, .yellow, .red, .green, .blue, .purple, Color(hex: "#8B5CF6"), .orange]
        
        return HStack(spacing: 8) {
            ForEach(colors, id: \.self) { color in
                Circle()
                    .fill(color)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Circle()
                            .stroke(
                                selectedItem.color.toHexString() == color.toHexString() ? accentColor : Color.gray,
                                lineWidth: selectedItem.color.toHexString() == color.toHexString() ? 3 : 1
                            )
                    )
                    .onTapGesture {
                        if let index = textItems.firstIndex(where: { $0.id == selectedItemId }) {
                            textItems[index].colorHex = color.toHex()
                        }
                    }
            }
        }
    }
    
    private var deleteButton: some View {
        Button(action: deleteSelectedItem) {
            HStack {
                Image(systemName: "trash")
                Text("Delete Text")
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color(red: 0.9, green: 0.22, blue: 0.21))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
    
    // ========================================================================
    // SAVING OVERLAY
    // ========================================================================
    
    @ViewBuilder
    private var savingOverlay: some View {
        if isSaving {
            ZStack {
                Color.black.opacity(0.8).edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: accentColor))
                        .scaleEffect(1.5)
                    
                    Text("Creating your meme...")
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    // ========================================================================
    // HELPER FUNCTIONS
    // ========================================================================
    
    private func loadImage() {
        guard let url = URL(string: template.url) else { return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self.loadedImage = image
                    self.updateImageRect()
                }
            }
        }.resume()
    }
    
    private func addTextItem() {
        let newItem = NormalizedTextItem(
            text: "TAP TO EDIT",
            centerX: 0.5,
            centerY: 0.5,
            scale: 1.0
        )
        textItems.append(newItem)
        selectedItemId = newItem.id
        editingItemId = nil
    }
    
    private func deleteSelectedItem() {
        guard let id = selectedItemId else { return }
        textItems.removeAll { $0.id == id }
        selectedItemId = nil
        editingItemId = nil
    }
    
    private func deselectAll() {
        selectedItemId = nil
        editingItemId = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    // ========================================================================
    // SAVE MEME - Frontend-Only Rendering
    // ========================================================================
    
    @MainActor
    private func saveMeme() {
        guard let originalImage = loadedImage else { return }
        isSaving = true
        deselectAll()
        
        // Target: 1080 width, preserve aspect ratio
        let targetWidth: CGFloat = 1080
        let targetHeight = targetWidth * originalImage.size.height / originalImage.size.width
        let targetSize = CGSize(width: targetWidth, height: targetHeight)
        
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let finalImage = renderer.image { context in
            // Draw background image
            originalImage.draw(in: CGRect(origin: .zero, size: targetSize))
            
            // Draw text items
            for item in textItems {
                let x = item.centerX * targetSize.width
                let y = item.centerY * targetSize.height
                // Scale font size relative to canvas (canvasSize ~400pt, target 1080px)
                let scaleFactor = targetSize.width / canvasSize.width
                let fontSize = item.effectiveFontSize * scaleFactor
                
                // DRAWING: Two passes (Stroke then Fill) for perfect overlapping
                
                let font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
                let textUIColor = UIColor(item.color)
                let strokeUIColor: UIColor = (textUIColor == .black) ? .white : .black
                
                // Prepare attributes
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.alignment = .center
                
                // 1. Stroke Attributes
                let strokeAttributes: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: UIColor.clear,
                    .strokeColor: strokeUIColor,
                    .strokeWidth: fontSize / 12, // Positive = Stroke Only
                    .paragraphStyle: paragraphStyle
                ]
                
                // 2. Fill Attributes
                let fillAttributes: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: textUIColor,
                    .paragraphStyle: paragraphStyle
                ]
                
                // Calculate Rect using Fill Attributes (Standard size)
                let textSize = item.text.size(withAttributes: fillAttributes)
                let textRect = CGRect(
                    x: x - textSize.width / 2,
                    y: y - textSize.height / 2,
                    width: textSize.width,
                    height: textSize.height
                )
                
                context.cgContext.saveGState()
                context.cgContext.translateBy(x: x, y: y)
                context.cgContext.rotate(by: CGFloat(item.rotation) * .pi / 180)
                context.cgContext.translateBy(x: -x, y: -y)
                
                item.text.draw(in: textRect, withAttributes: strokeAttributes)
                item.text.draw(in: textRect, withAttributes: fillAttributes)
                
                context.cgContext.restoreGState()
            }
            
            // Watermark
            let watermarkFont = UIFont.boldSystemFont(ofSize: 28 * (targetSize.width / 1080))
            let watermarkAttributes: [NSAttributedString.Key: Any] = [
                .font: watermarkFont,
                .foregroundColor: UIColor.white.withAlphaComponent(0.7),
                .strokeColor: UIColor.black.withAlphaComponent(0.7),
                .strokeWidth: -3
            ]
            let watermark = "@MOVIQ"
            let watermarkSize = watermark.size(withAttributes: watermarkAttributes)
            let watermarkRect = CGRect(
                x: targetSize.width - watermarkSize.width - 20,
                y: targetSize.height - watermarkSize.height - 20,
                width: watermarkSize.width,
                height: watermarkSize.height
            )
            watermark.draw(in: watermarkRect, withAttributes: watermarkAttributes)
        }
        
        // Convert to PNG and upload
        if let data = finalImage.pngData() {
            Task {
                await viewModel.uploadManualMeme(
                    image: data,
                    templateId: template.id,
                    templateName: template.name,
                    captions: [:] // Text baked into image
                )
                isSaving = false
                presentationMode.wrappedValue.dismiss()
            }
        } else {
            isSaving = false
        }
    }
}

// ============================================================================
// DRAGGABLE TEXT ITEM VIEW - Smooth 60 FPS Gestures
// ============================================================================

struct DraggableTextItemView: View {
    let item: NormalizedTextItem
    let pixelX: CGFloat
    let pixelY: CGFloat
    let isSelected: Bool
    let isEditing: Bool
    let accentColor: Color
    let onSelect: () -> Void
    let onStartEdit: () -> Void
    let onTextChange: (String) -> Void // New callback
    let onPositionChange: (CGFloat, CGFloat) -> Void
    let onScaleChange: (CGFloat) -> Void
    let onRotationChange: (Double) -> Void
    let onDelete: () -> Void
    
    // Gesture state for smooth tracking
    @State private var dragOffset: CGSize = .zero
    @GestureState private var gestureScale: CGFloat = 1.0
    @GestureState private var gestureRotation: Angle = .zero
    
    var body: some View {
        ZStack {
            // Selection UI
            if isSelected && !isEditing {
                selectionOverlay
            }
            
            // Text content
            textContent
        }
        .position(x: pixelX + dragOffset.width, y: pixelY + dragOffset.height)
        .scaleEffect(item.scale * gestureScale)
        .rotationEffect(.degrees(item.rotation) + gestureRotation)
        .zIndex(isSelected ? 1000 : 0)
        // Only enable drag if NOT editing to avoid conflict with text selection
        .highPriorityGesture(isEditing ? nil : dragGesture)
        .simultaneousGesture(magnificationGesture)
        .simultaneousGesture(rotationGesture)
        .onTapGesture(count: 2) { onStartEdit() }
        .onTapGesture(count: 1) {
            if isSelected {
                onStartEdit()
            } else {
                onSelect()
            }
        }
    }
    
    // MARK: - Gestures
    
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                onSelect()
                let deltaX = value.translation.width - dragOffset.width
                let deltaY = value.translation.height - dragOffset.height
                onPositionChange(deltaX, deltaY)
                dragOffset = value.translation
            }
            .onEnded { _ in
                dragOffset = .zero
            }
    }
    
    private var magnificationGesture: some Gesture {
        MagnificationGesture()
            .updating($gestureScale) { value, state, _ in
                state = value
            }
            .onEnded { value in
                onScaleChange(value)
            }
    }
    
    private var rotationGesture: some Gesture {
        RotationGesture()
            .updating($gestureRotation) { value, state, _ in
                state = value
            }
            .onEnded { value in
                onRotationChange(value.degrees)
            }
    }
    
    // MARK: - Selection Overlay
    
    private var selectionOverlay: some View {
        ZStack {
            // Dashed border
            RoundedRectangle(cornerRadius: 8)
                .stroke(style: StrokeStyle(lineWidth: 2, dash: [10, 5]))
                .foregroundColor(accentColor)
                .frame(width: estimatedWidth + 32, height: estimatedHeight + 24)
            
            // Corner handles
            ForEach(0..<4, id: \.self) { index in
                Circle()
                    .fill(accentColor)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    .offset(cornerOffset(for: index))
            }
            
            // Delete button
            Button(action: onDelete) {
                Image(systemName: "trash.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(Color(red: 0.9, green: 0.22, blue: 0.21))
                    .clipShape(Circle())
            }
            .offset(y: -(estimatedHeight / 2 + 24))
            
            // Size indicator
            Text("\(Int(item.effectiveFontSize))pt")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(accentColor)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.black.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .offset(y: estimatedHeight / 2 + 20)
        }
    }
    
    // MARK: - Text Content
    
    private var textContent: some View {
        let strokeColor: Color = (item.color == .black) ? .white : .black
        
        return ZStack {
            if isEditing {
                // Inline Editor
                TextField("", text: Binding(
                    get: { item.text },
                    set: { onTextChange($0) }
                ))
                .font(.system(size: item.effectiveFontSize, weight: .black))
                .foregroundColor(item.color)
                .multilineTextAlignment(.center)
                .fixedSize() // Allow growing
                .background(Color.black.opacity(0.5)) // Contrast for editing
            } else {
                // View Mode (Stroke + Fill)
                ZStack {
                    Text(item.text)
                        .font(.system(size: item.effectiveFontSize, weight: .black))
                        .foregroundColor(.clear)
                        .overlay(
                            Text(item.text)
                                .font(.system(size: item.effectiveFontSize, weight: .black))
                                .foregroundColor(strokeColor)
                                .offset(x: 1.5, y: 1.5) // Simple shadow/stroke sim for preview
                        )
                    
                    Text(item.text)
                        .font(.system(size: item.effectiveFontSize, weight: .black))
                        .foregroundColor(item.color)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(isEditing ? Color.white.opacity(0.2) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .shadow(color: .black.opacity(isSelected ? 0.3 : 0.1), radius: isSelected ? 8 : 2)
    }
    
    // MARK: - Helpers
    
    private var estimatedWidth: CGFloat {
        CGFloat(item.text.count) * item.effectiveFontSize * 0.6
    }
    
    private var estimatedHeight: CGFloat {
        item.effectiveFontSize * 1.3
    }
    
    private func cornerOffset(for index: Int) -> CGSize {
        let halfWidth = (estimatedWidth + 32) / 2
        let halfHeight = (estimatedHeight + 24) / 2
        
        switch index {
        case 0: return CGSize(width: -halfWidth, height: -halfHeight)
        case 1: return CGSize(width: halfWidth, height: -halfHeight)
        case 2: return CGSize(width: -halfWidth, height: halfHeight)
        case 3: return CGSize(width: halfWidth, height: halfHeight)
        default: return .zero
        }
    }
}

// ============================================================================
// LOCAL EXTENSIONS (private to this file to avoid redeclaration)
// ============================================================================

private extension CGFloat {
    func clampedValue(to limits: ClosedRange<CGFloat>) -> CGFloat {
        Swift.min(Swift.max(self, limits.lowerBound), limits.upperBound)
    }
}

private extension Color {
    func toHexString() -> String {
        guard let components = UIColor(self).cgColor.components else { return "#FFFFFF" }
        let r = Int((components[0] * 255).rounded())
        let g = Int((components.count > 1 ? components[1] * 255 : components[0] * 255).rounded())
        let b = Int((components.count > 2 ? components[2] * 255 : components[0] * 255).rounded())
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
