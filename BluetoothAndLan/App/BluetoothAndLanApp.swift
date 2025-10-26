import SwiftUI

@available(iOS 16.0, *)
@main
struct BluetothAndLanApp: App {
    private let router = Router()
    private let factory = GlobalFlowFactory<Router>()

    var body: some Scene {
        WindowGroup {
            AppCoordinator(router: router, factory: factory)
        }
    }
}
