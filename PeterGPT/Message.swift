import Foundation

struct Message: Identifiable, Codable {
    let id = UUID()
    let role: String
    var content: String
}
