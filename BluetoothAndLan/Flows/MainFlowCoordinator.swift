import SwiftUI

struct MainFlowCoordinator<
    R: RoutingLogic
>: View {
    
    private var router: R
    private let factory: MainScreenFactory<R>
    
    @State private var initialTab: MainScreens = .bluetoothScreen
    
    init(
        startScreen: MainScreens = .bluetoothScreen,
        router: R
    ) {
        self.router = router
        self.factory = MainScreenFactory(router: router)
    }
    
    var body: some View {
        TabBarView<R>(initialTab: initialTab, factory: factory)
    }
}
