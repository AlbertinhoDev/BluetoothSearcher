import SwiftUI

struct TabBarView<
    R: RoutingLogic
>: View {
    
    @State private var initialTab: MainScreens
    
    private let factory: MainScreenFactory<R>
    
    init(
        initialTab: MainScreens,
        factory: MainScreenFactory<R>
    ) {
        self._initialTab = State(initialValue: initialTab)
        self.factory = factory
    }
    
    //MARK: - Body
    var body: some View {
        TabView(selection: $initialTab) {
            ForEach(MainScreens.allCases, id: \.self) { screen in
                NavigationStack {
                    factory.view(for: screen)
                }
                .tabItem {
                    Label(screen.rawValue, systemImage: screen.icon)
                }
                .tag(screen)
            }
        }
        .overlay (
            Divider()
                .frame(height: 1)
                .background(Color.gray.opacity(0.3))
                .shadow(
                    color: .black.opacity(0.3),
                    radius: 3,
                    x: 0,
                    y: -0.5
                )
                .padding(.bottom, 50), alignment: .bottom
        )
        .tint(Color.accentColor)
        .onAppear {
            UITabBar.appearance().unselectedItemTintColor = UIColor(.secondary)
        }
    }
}
