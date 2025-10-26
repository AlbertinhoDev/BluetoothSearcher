import SwiftUI

struct GlobalFlowFactory<
    R: RoutingLogic
>: GlobalFlowFactoryLogic {
    
    @ViewBuilder func makeCoordinator(for flow: GlobalFlows, router: R) -> some View {
        switch flow {
        case .main:
            MainFlowCoordinator<R>(router: router)
        }
    }
}
