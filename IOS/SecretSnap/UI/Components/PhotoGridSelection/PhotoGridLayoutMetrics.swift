import CoreGraphics

// MARK: - Coordinate space

/// Grid **content coordinates** used by hit-testing in `SelectionGestureCoordinator`.
///
/// - **Origin:** top-leading corner of the photo grid content (not the scroll viewport).
/// - **X:** increases toward trailing edge; spans `[0, gridWidth)`.
/// - **Y:** increases downward; includes scrolled content (`locationInScrollView.y + contentOffset.y`).
///
/// This matches UICollectionView-style content-space index paths: the coordinator converts
/// scroll-view touches via `PhotoGridContentCoordinate.contentPoint(locationInScrollView:contentOffsetY:)`.

enum PhotoGridContentCoordinate {
    /// Maps a touch in scroll-view bounds space to grid content space.
    static func contentPoint(locationInScrollView: CGPoint, contentOffsetY: CGFloat) -> CGPoint {
        CGPoint(x: locationInScrollView.x, y: locationInScrollView.y + contentOffsetY)
    }
}

// MARK: - Layout metrics

/// Uniform-grid math for O(selectionArea) hit tests instead of scanning every cell.
///
/// All point and rect arguments are in **grid content coordinates** (see above).
struct PhotoGridLayoutMetrics: Equatable, Sendable {
    let columnCount: Int
    let spacing: CGFloat
    let cellSize: CGFloat

    static func resolve(width: CGFloat, columnCount: Int, spacing: CGFloat) -> PhotoGridLayoutMetrics {
        let columns = max(1, columnCount)
        let totalSpacing = spacing * CGFloat(columns - 1)
        let cellSize = max(1, (width - totalSpacing) / CGFloat(columns))
        return PhotoGridLayoutMetrics(columnCount: columns, spacing: spacing, cellSize: cellSize)
    }

    /// Row/column stride including inter-cell spacing (used for index math).
    var gridHeightUnit: CGFloat { cellSize + spacing }

    func cellRect(row: Int, column: Int) -> CGRect {
        let x = CGFloat(column) * gridHeightUnit
        let y = CGFloat(row) * gridHeightUnit
        return CGRect(x: x, y: y, width: cellSize, height: cellSize)
    }

    /// Returns linear index for a content-space point, or `nil` if outside the grid bounds.
    func index(at point: CGPoint) -> Int? {
        guard point.x >= 0, point.y >= 0 else { return nil }
        let column = Int(point.x / gridHeightUnit)
        let row = Int(point.y / gridHeightUnit)
        guard column >= 0, column < columnCount else { return nil }
        let columnMaxX = CGFloat(column + 1) * cellSize + CGFloat(column) * spacing
        let rowMaxY = CGFloat(row + 1) * cellSize + CGFloat(row) * spacing
        guard point.x <= columnMaxX, point.y <= rowMaxY else { return nil }
        return row * columnCount + column
    }

    /// Indices whose cell rects intersect `rect`.
    /// When `spanFullRows` is true (finger past horizontal grid edge), every column in touched rows is included — Photos row-sweep behavior.
    func indices(intersecting rect: CGRect, spanFullRows: Bool = false) -> [Int] {
        guard rect.width > 0 || rect.height > 0 else { return [] }
        let minRow = max(0, Int(floor(rect.minY / gridHeightUnit)))
        let maxRow = max(minRow, Int(floor(rect.maxY / gridHeightUnit)))

        if spanFullRows {
            var indices: [Int] = []
            indices.reserveCapacity((maxRow - minRow + 1) * columnCount)
            for row in minRow...maxRow {
                for column in 0..<columnCount {
                    indices.append(row * columnCount + column)
                }
            }
            return indices
        }

        let minColumn = max(0, Int(floor(rect.minX / gridHeightUnit)))
        let maxColumn = min(columnCount - 1, Int(floor(rect.maxX / gridHeightUnit)))
        guard minColumn <= maxColumn else { return [] }

        var indices: [Int] = []
        indices.reserveCapacity((maxRow - minRow + 1) * (maxColumn - minColumn + 1))
        for row in minRow...maxRow {
            for column in minColumn...maxColumn {
                if cellRect(row: row, column: column).intersects(rect) {
                    indices.append(row * columnCount + column)
                }
            }
        }
        return indices
    }

    /// Dense samples along a segment so fast drags do not skip cells between frames.
    func indices(alongSegmentFrom start: CGPoint, to end: CGPoint) -> [Int] {
        let distance = hypot(end.x - start.x, end.y - start.y)
        let step = max(1, cellSize * 0.45)
        let samples = max(1, Int(ceil(distance / step)))
        var indices: [Int] = []
        indices.reserveCapacity(samples + 1)
        for sample in 0...samples {
            let t = CGFloat(sample) / CGFloat(samples)
            let point = CGPoint(
                x: start.x + (end.x - start.x) * t,
                y: start.y + (end.y - start.y) * t
            )
            if let index = index(at: point) {
                indices.append(index)
            }
        }
        return indices
    }
}
