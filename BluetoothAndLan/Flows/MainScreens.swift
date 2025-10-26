enum MainScreens: String, Hashable, CaseIterable {
    case bluetoothScreen = "Bluetooth"
    case lanScreen = "Wi-Fi"
    
    var icon: String {
        switch self {
        case .bluetoothScreen: return "b.circle"
        case .lanScreen: return "wifi.circle"
        }
    }
}
