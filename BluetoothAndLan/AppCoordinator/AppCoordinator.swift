import SwiftUI

struct AppCoordinator<
    R: RoutingLogic,
    F: GlobalFlowFactoryLogic
>: View where F.R == R {
    
    @StateObject private var router: R
    
    private let factory: F
    
    init(
        router: R,
        factory: F
    ) {
        _router = StateObject(wrappedValue: router)
        self.factory = factory
    }
    
    var body: some View {
        NavigationStack(path: $router.path) {
            currentFlowView
        }
        .environmentObject(router)
    }
    
    @ViewBuilder
    private var currentFlowView: some View {
        factory.makeCoordinator(for: .main, router: router)
    }
}
