import Foundation

struct Device: Identifiable, Hashable {
    var id = UUID().uuidString
    let name: String
    let date: Date
    let uuid: String
}
