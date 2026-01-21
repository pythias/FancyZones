import Foundation
import SwiftUI

struct ZoneLayout: Identifiable, Equatable {
    let id: UUID
    var name: String
    var rows: Int
    var columns: Int
    var gap: CGFloat
    var padding: CGFloat

    init(id: UUID = UUID(), name: String, rows: Int, columns: Int, gap: CGFloat, padding: CGFloat) {
        self.id = id
        self.name = name
        self.rows = rows
        self.columns = columns
        self.gap = gap
        self.padding = padding
    }
}

struct ZoneRect: Identifiable {
    let id = UUID()
    let rect: CGRect
}

final class ZoneStore: ObservableObject {
    @Published var layouts: [ZoneLayout]
    @Published var selectedLayoutID: ZoneLayout.ID

    init(layouts: [ZoneLayout]) {
        self.layouts = layouts
        self.selectedLayoutID = layouts.first?.id ?? UUID()
    }

    var selectedLayout: ZoneLayout {
        layouts.first(where: { $0.id == selectedLayoutID }) ?? layouts[0]
    }

    static var sample: ZoneStore {
        ZoneStore(layouts: [
            ZoneLayout(name: "三列", rows: 1, columns: 3, gap: 12, padding: 20),
            ZoneLayout(name: "2x2", rows: 2, columns: 2, gap: 12, padding: 20),
            ZoneLayout(name: "主从", rows: 1, columns: 2, gap: 16, padding: 20)
        ])
    }
}

final class OverlayState: ObservableObject {
    @Published var isVisible = true
    @Published var highlightIndex: Int? = nil
}

final class ZoneLayoutEngine {
    func makeZones(for layout: ZoneLayout, in bounds: CGRect) -> [ZoneRect] {
        let padded = bounds.insetBy(dx: layout.padding, dy: layout.padding)
        let rows = max(1, layout.rows)
        let columns = max(1, layout.columns)
        let totalGapWidth = CGFloat(columns - 1) * layout.gap
        let totalGapHeight = CGFloat(rows - 1) * layout.gap
        let cellWidth = max(0, (padded.width - totalGapWidth) / CGFloat(columns))
        let cellHeight = max(0, (padded.height - totalGapHeight) / CGFloat(rows))

        var zones: [ZoneRect] = []
        for row in 0..<rows {
            for column in 0..<columns {
                let originX = padded.minX + CGFloat(column) * (cellWidth + layout.gap)
                let originY = padded.minY + CGFloat(row) * (cellHeight + layout.gap)
                let rect = CGRect(x: originX, y: originY, width: cellWidth, height: cellHeight)
                zones.append(ZoneRect(rect: rect))
            }
        }
        return zones
    }
}
