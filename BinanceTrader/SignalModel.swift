
import Foundation

struct Signal: Codable {
    let seq: Int
    let time: String
    let symbol: String
    let period: String
    let qty: Int
    let action: String
}

struct WelcomeMessage: Codable {
    let type: String
    let seq: Int
    let msg: String
}

struct StatusMessage: Codable {
    let type: String
    let clients: Int
    let seq: Int
}
