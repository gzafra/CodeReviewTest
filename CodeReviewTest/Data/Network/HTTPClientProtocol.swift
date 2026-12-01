import Foundation

protocol HTTPClientProtocol: Sendable {
    func get(path: String) async throws -> Data
}
