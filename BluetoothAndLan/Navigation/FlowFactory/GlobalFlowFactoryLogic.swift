import SwiftUI

protocol GlobalFlowFactoryLogic {
    associatedtype someView: View
    associatedtype R: RoutingLogic
    func makeCoordinator(for flow: GlobalFlows, router: R) -> someView
}
