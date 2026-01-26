import SwiftUI

struct ZoneEditorView: View {
    @ObservedObject var zoneStore: ZoneStore
    @ObservedObject var overlayState: OverlayState

    private let layoutEngine = ZoneLayoutEngine()

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            overlayPreview
        }
        .toolbar {
            ToolbarItemGroup {
                Toggle("显示覆盖层", isOn: $overlayState.isVisible)
                Button("添加布局") {
                    let newLayout = ZoneLayout(name: "新布局", rows: 1, columns: 3, gap: 12, padding: 20)
                    zoneStore.layouts.append(newLayout)
                    zoneStore.selectedLayoutID = newLayout.id
                }
            }
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("布局列表")
                .font(.headline)
            List(selection: $zoneStore.selectedLayoutID) {
                ForEach(zoneStore.layouts) { layout in
                    Text(layout.name)
                        .tag(layout.id)
                }
            }
            .frame(minWidth: 200)

            layoutEditor
            Spacer()
        }
        .padding()
    }

    private var layoutEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("布局设置")
                .font(.headline)
            TextField("名称", text: binding(for: \ZoneLayout.name))
            HStack {
                Stepper("行: \(zoneStore.selectedLayout.rows)", value: binding(for: \ZoneLayout.rows), in: 1...6)
            }
            HStack {
                Stepper("列: \(zoneStore.selectedLayout.columns)", value: binding(for: \ZoneLayout.columns), in: 1...6)
            }
            HStack {
                Text("间距")
                Slider(value: binding(for: \ZoneLayout.gap), in: 0...32)
                Text("\(Int(zoneStore.selectedLayout.gap))")
            }
            HStack {
                Text("内边距")
                Slider(value: binding(for: \ZoneLayout.padding), in: 0...48)
                Text("\(Int(zoneStore.selectedLayout.padding))")
            }
        }
    }

    private var overlayPreview: some View {
        GeometryReader { proxy in
            ZStack {
                Rectangle()
                    .fill(Color.black.opacity(0.02))
                if overlayState.isVisible {
                    let zones = layoutEngine.makeZones(for: zoneStore.selectedLayout, in: proxy.frame(in: .local))
                    ForEach(Array(zones.enumerated()), id: \.offset) { index, zone in
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                            .foregroundColor(overlayState.highlightIndex == index ? .blue : .gray)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.blue.opacity(overlayState.highlightIndex == index ? 0.12 : 0.04))
                            )
                            .frame(width: zone.rect.width, height: zone.rect.height)
                            .position(x: zone.rect.midX, y: zone.rect.midY)
                            .onHover { isHovering in
                                Task { @MainActor in
                                    overlayState.highlightIndex = isHovering ? index : nil
                                }
                            }
                    }
                }
            }
            .ignoresSafeArea()
        }
    }

    private func binding<T>(for keyPath: WritableKeyPath<ZoneLayout, T>) -> Binding<T> {
        Binding(
            get: { zoneStore.selectedLayout[keyPath: keyPath] },
            set: { newValue in
                guard let index = zoneStore.layouts.firstIndex(where: { $0.id == zoneStore.selectedLayoutID }) else {
                    return
                }
                zoneStore.layouts[index][keyPath: keyPath] = newValue
            }
        )
    }
}
