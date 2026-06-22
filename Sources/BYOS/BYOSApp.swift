import SwiftUI

@main
struct BYOSApp: App {
    @State private var flow = AppFlowViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(flow)
                .frame(minWidth: 900, idealWidth: 900, minHeight: 600, idealHeight: 600)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 900, height: 600)
    }
}
