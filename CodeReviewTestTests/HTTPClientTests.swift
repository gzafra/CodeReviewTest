import Foundation
import Testing
@testable import CodeReviewTest

struct HTTPClientTests {
    private func makeClient() -> URLSessionHTTPClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSessionHTTPClient(
            baseURL: URL(string: "https://example.test")!,
            session: URLSession(configuration: configuration)
        )
    }

    @Test func successfulRequestReturnsBody() async throws {
        let data = try await makeClient().get(path: "posts/42")
        #expect(String(decoding: data, as: UTF8.self) == "fixture response")
    }

    @Test func nonSuccessfulStatusThrows() async {
        do {
            _ = try await makeClient().get(path: "failure")
            Issue.record("Expected HTTP 503 to fail")
        } catch HTTPError.statusCode(let code) {
            #expect(code == 503)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }
}

/// Deterministic transport: never makes a real network request.
private final class StubURLProtocol: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url else { return }
        let statusCode = url.path == "/failure" ? 503 : 200
        let response = HTTPURLResponse(url: url, statusCode: statusCode, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("fixture response".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
