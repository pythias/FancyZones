import SwiftUI

@main
struct FancyZonesMacApp: App {
    @StateObject private var zoneStore = ZoneStore.sample
    @StateObject private var overlayState = OverlayState()

    var body: some Scene {
        WindowGroup {
            ZoneEditorView(zoneStore: zoneStore, overlayState: overlayState)
                .frame(minWidth: 780, minHeight: 520)
        }
        .windowStyle(.titleBar)
    }
}
