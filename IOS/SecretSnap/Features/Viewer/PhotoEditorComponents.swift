import SwiftUI
import PencilKit
import UIKit

// MARK: - Markup (PencilKit)

enum MarkupInkKind: String, CaseIterable, Identifiable {
    case pen
    case marker
    case eraser

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pen: return L10n.penTool
        case .marker: return L10n.markerTool
        case .eraser: return L10n.eraserTool
        }
    }

    var systemImage: String {
        switch self {
        case .pen: return "pencil.tip"
        case .marker: return "highlighter"
        case .eraser: return "eraser"
        }
    }
}

struct MarkupColorOption: Identifiable {
    let id: String
    let uiColor: UIColor

    static let palette: [MarkupColorOption] = [
        .init(id: "black", uiColor: .black),
        .init(id: "white", uiColor: .white),
        .init(id: "red", uiColor: .systemRed),
        .init(id: "yellow", uiColor: .systemYellow),
        .init(id: "blue", uiColor: .systemBlue),
        .init(id: "green", uiColor: .systemGreen),
    ]
}

@MainActor
final class MarkupCanvasController: ObservableObject {
    weak var canvasView: PKCanvasView?

    var canUndo: Bool { canvasView?.undoManager?.canUndo ?? false }
    var canRedo: Bool { canvasView?.undoManager?.canRedo ?? false }

    func undo() {
        canvasView?.undoManager?.undo()
        objectWillChange.send()
    }

    func redo() {
        canvasView?.undoManager?.redo()
        objectWillChange.send()
    }
}

struct PhotoMarkupCanvas: UIViewRepresentable {
    @Binding var drawing: PKDrawing
    @Binding var canvasSize: CGSize
    var inkKind: MarkupInkKind
    var inkColor: UIColor
    var controller: MarkupCanvasController

    func makeCoordinator() -> Coordinator {
        Coordinator(drawing: $drawing, canvasSize: $canvasSize, controller: controller)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.drawingPolicy = .anyInput
        canvas.delegate = context.coordinator
        canvas.tool = makeTool()
        canvas.drawing = drawing
        context.coordinator.attach(canvas)
        return canvas
    }

    func updateUIView(_ canvasView: PKCanvasView, context: Context) {
        context.coordinator.attach(canvasView)
        canvasView.tool = makeTool()

        // Only push a cleared drawing from SwiftUI → UIKit (e.g. Clear button).
        if drawing.strokes.isEmpty, !canvasView.drawing.strokes.isEmpty {
            canvasView.drawing = PKDrawing()
        }
    }

    private func makeTool() -> PKTool {
        switch inkKind {
        case .pen:
            return PKInkingTool(.pen, color: inkColor, width: 3)
        case .marker:
            return PKInkingTool(.marker, color: inkColor.withAlphaComponent(0.85), width: 18)
        case .eraser:
            return PKEraserTool(.vector)
        }
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        let drawing: Binding<PKDrawing>
        let canvasSize: Binding<CGSize>
        let controller: MarkupCanvasController

        init(drawing: Binding<PKDrawing>, canvasSize: Binding<CGSize>, controller: MarkupCanvasController) {
            self.drawing = drawing
            self.canvasSize = canvasSize
            self.controller = controller
        }

        func attach(_ canvas: PKCanvasView) {
            controller.canvasView = canvas
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            let newDrawing = canvasView.drawing
            let newSize = canvasView.bounds.size
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if self.drawing.wrappedValue != newDrawing {
                    self.drawing.wrappedValue = newDrawing
                }
                if newSize.width > 1, newSize.height > 1, self.canvasSize.wrappedValue != newSize {
                    self.canvasSize.wrappedValue = newSize
                }
            }
        }
    }
}

// MARK: - Interactive crop (drag + pinch)

struct CropInteractivePreview: View {
    let image: UIImage
    @Binding var crop: PhotoCropState

    @State private var dragStartOffset = CGPoint.zero
    @GestureState private var magnifyBy: CGFloat = 1

    var body: some View {
        GeometryReader { geo in
            let cropRect = cropFrame(in: geo.size)
            let fitted = fittedImageSize(image: image, in: geo.size)
            let maxPan = maxPan(for: fitted, cropRect: cropRect, zoom: effectiveZoom)

            ZStack {
                Color.black

                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .scaleEffect(effectiveZoom)
                    .offset(
                        x: crop.offsetX * maxPan.width,
                        y: crop.offsetY * maxPan.height
                    )
                    .gesture(combinedGesture(maxPan: maxPan))

                CropGuideOverlay(aspect: crop.aspect, cropRect: cropRect)
            }
        }
    }

    private var effectiveZoom: CGFloat {
        max(crop.zoom * magnifyBy, 1)
    }

    private func combinedGesture(maxPan: CGSize) -> some Gesture {
        let drag = DragGesture()
            .onChanged { value in
                guard maxPan.width > 0 || maxPan.height > 0 else { return }
                let nx = dragStartOffset.x + value.translation.width / max(maxPan.width, 1)
                let ny = dragStartOffset.y + value.translation.height / max(maxPan.height, 1)
                crop.offsetX = min(max(nx, -1), 1)
                crop.offsetY = min(max(ny, -1), 1)
            }
            .onEnded { _ in
                dragStartOffset = CGPoint(x: crop.offsetX, y: crop.offsetY)
            }

        let pinch = MagnificationGesture()
            .updating($magnifyBy) { value, state, _ in
                state = value
            }
            .onEnded { value in
                let newZoom = min(max(crop.zoom * value, 1), 4)
                crop.zoom = newZoom
                dragStartOffset = clampedOffset(dragStartOffset, zoom: newZoom, maxPan: maxPan)
                crop.offsetX = dragStartOffset.x
                crop.offsetY = dragStartOffset.y
            }

        return pinch.simultaneously(with: drag)
    }

    private func clampedOffset(_ point: CGPoint, zoom: CGFloat, maxPan: CGSize) -> CGPoint {
        let overflowX = max(0, (zoom - 1) * maxPan.width)
        let overflowY = max(0, (zoom - 1) * maxPan.height)
        let limitX = maxPan.width > 0 ? min(1, overflowX / maxPan.width) : 0
        let limitY = maxPan.height > 0 ? min(1, overflowY / maxPan.height) : 0
        return CGPoint(
            x: min(max(point.x, -limitX), limitX),
            y: min(max(point.y, -limitY), limitY)
        )
    }

    private func fittedImageSize(image: UIImage, in container: CGSize) -> CGSize {
        let imageAspect = image.size.width / max(image.size.height, 1)
        let containerAspect = container.width / max(container.height, 1)
        if imageAspect > containerAspect {
            let w = container.width
            return CGSize(width: w, height: w / imageAspect)
        } else {
            let h = container.height
            return CGSize(width: h * imageAspect, height: h)
        }
    }

    private func cropFrame(in size: CGSize) -> CGRect {
        let inset: CGFloat = 12
        let maxW = size.width - inset * 2
        let maxH = size.height - inset * 2
        guard let ratio = crop.aspect.aspectRatio else {
            return CGRect(x: inset, y: inset, width: maxW, height: maxH)
        }
        var w = maxW
        var h = w / ratio
        if h > maxH {
            h = maxH
            w = h * ratio
        }
        return CGRect(x: (size.width - w) / 2, y: (size.height - h) / 2, width: w, height: h)
    }

    private func maxPan(for fitted: CGSize, cropRect: CGRect, zoom: CGFloat) -> CGSize {
        let scaledW = fitted.width * zoom
        let scaledH = fitted.height * zoom
        return CGSize(
            width: max(0, (scaledW - cropRect.width) / 2),
            height: max(0, (scaledH - cropRect.height) / 2)
        )
    }
}

struct CropGuideOverlay: View {
    let aspect: CropAspect
    var cropRect: CGRect?

    var body: some View {
        GeometryReader { geo in
            let rect = cropRect ?? defaultRect(in: geo.size)
            ZStack {
                Color.black.opacity(0.45)
                    .mask {
                        Rectangle()
                            .overlay {
                                Rectangle()
                                    .frame(width: rect.width, height: rect.height)
                                    .position(x: rect.midX, y: rect.midY)
                                    .blendMode(.destinationOut)
                            }
                            .compositingGroup()
                    }
                    .allowsHitTesting(false)

                Rectangle()
                    .strokeBorder(Color.white.opacity(0.9), lineWidth: 1)
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
                    .allowsHitTesting(false)

                // Rule-of-thirds grid
                CropGridLines()
                    .stroke(Color.white.opacity(0.35), lineWidth: 0.5)
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
                    .allowsHitTesting(false)
            }
        }
    }

    private func defaultRect(in size: CGSize) -> CGRect {
        let inset: CGFloat = 12
        let maxW = size.width - inset * 2
        let maxH = size.height - inset * 2
        guard let ratio = aspect.aspectRatio else {
            return CGRect(x: inset, y: inset, width: maxW, height: maxH)
        }
        var w = maxW
        var h = w / ratio
        if h > maxH {
            h = maxH
            w = h * ratio
        }
        return CGRect(x: (size.width - w) / 2, y: (size.height - h) / 2, width: w, height: h)
    }
}

private struct CropGridLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let thirdW = rect.width / 3
        let thirdH = rect.height / 3
        for i in 1...2 {
            let x = rect.minX + thirdW * CGFloat(i)
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
            let y = rect.minY + thirdH * CGFloat(i)
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        return path
    }
}

// MARK: - Privacy mask canvas

struct PrivacyMaskCanvas: View {
    let image: UIImage
    @Binding var strokes: [PrivacyMaskStroke]
    var maskKind: PrivacyMaskKind

    @State private var dragOrigin: CGPoint?
    @State private var dragCurrent: CGPoint?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.clear
                ForEach(strokes) { stroke in
                    privacyOverlay(stroke: stroke, in: geo.size)
                }
                if let dragOrigin, let dragCurrent {
                    let rect = normalizedRect(from: dragOrigin, to: dragCurrent, in: geo.size)
                    privacyOverlay(
                        stroke: PrivacyMaskStroke(rect: rect, kind: maskKind),
                        in: geo.size
                    )
                    .opacity(0.85)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 4)
                    .onChanged { value in
                        if dragOrigin == nil { dragOrigin = value.startLocation }
                        dragCurrent = value.location
                    }
                    .onEnded { value in
                        let start = dragOrigin ?? value.startLocation
                        let rect = normalizedRect(from: start, to: value.location, in: geo.size)
                        if rect.width > 0.01, rect.height > 0.01 {
                            strokes.append(PrivacyMaskStroke(rect: rect, kind: maskKind))
                        }
                        dragOrigin = nil
                        dragCurrent = nil
                    }
            )
        }
    }

    @ViewBuilder
    private func privacyOverlay(stroke: PrivacyMaskStroke, in size: CGSize) -> some View {
        let rect = CGRect(
            x: stroke.rect.minX * size.width,
            y: stroke.rect.minY * size.height,
            width: stroke.rect.width * size.width,
            height: stroke.rect.height * size.height
        )
        Group {
            switch stroke.kind {
            case .mosaic:
                Rectangle()
                    .fill(Color.black.opacity(0.25))
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: rect.width, height: rect.height)
                            .blur(radius: 0)
                            .drawingGroup()
                    }
                    .mask { Rectangle().frame(width: rect.width, height: rect.height) }
            case .blur:
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .overlay { Color.black.opacity(0.35) }
            }
        }
        .frame(width: rect.width, height: rect.height)
        .position(x: rect.midX, y: rect.midY)
        .allowsHitTesting(false)
    }

    private func normalizedRect(from start: CGPoint, to end: CGPoint, in size: CGSize) -> CGRect {
        guard size.width > 0, size.height > 0 else { return .zero }
        let x1 = min(max(start.x / size.width, 0), 1)
        let y1 = min(max(start.y / size.height, 0), 1)
        let x2 = min(max(end.x / size.width, 0), 1)
        let y2 = min(max(end.y / size.height, 0), 1)
        return CGRect(
            x: min(x1, x2),
            y: min(y1, y2),
            width: max(abs(x2 - x1), 0.01),
            height: max(abs(y2 - y1), 0.01)
        )
    }
}

// MARK: - Saving HUD

struct EditorSavingOverlay: View {
    let message: String

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView()
                    .controlSize(.large)
                    .tint(.white)
                Text(message)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .padding(24)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .allowsHitTesting(true)
    }
}
