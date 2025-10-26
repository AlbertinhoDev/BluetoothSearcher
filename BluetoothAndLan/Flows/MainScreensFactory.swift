import SwiftUI

struct MainScreenFactory<
    R: RoutingLogic,
> {
    
    var router: R
    
    @ViewBuilder
    func view(for screen: MainScreens) -> some View {
        switch screen {
        case .bluetoothScreen:
            MainScreen(viewModel: AssemblyMainScreens.createVM())
        case .lanScreen:
            WiFiScreen()
        }
    }
}
