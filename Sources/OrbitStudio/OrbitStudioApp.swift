import SwiftUI

@main
struct OrbitStudioApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
                .frame(minWidth: 980, minHeight: 680)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
