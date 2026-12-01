import Foundation

enum HTTPError: LocalizedError {
    case invalidResponse
    case statusCode(Int)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "The server returned an invalid response."
        case .statusCode(let code):
            "The request failed (HTTP \(code)). Please try again."
        }
    }
}
