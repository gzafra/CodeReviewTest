import Foundation

struct DefaultLocalPostDataSource: PostDataSourceProtocol {
    let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func fetchPosts() async throws -> [PostDTO] {
        try load("posts")
    }

    func fetchPost(id: Int) async throws -> PostDTO {
        try load("post-\(id)")
    }

    private func load<T: Decodable>(_ name: String) throws -> T {
        try Task.checkCancellation()
        guard let url = bundle.url(forResource: name, withExtension: "json", subdirectory: "Fixtures") else {
            throw LocalDataError.missingFixture(name)
        }
        return try JSONDecoder().decode(T.self, from: Data(contentsOf: url))
    }
}

enum LocalDataError: LocalizedError {
    case missingFixture(String)

    var errorDescription: String? {
        switch self {
        case .missingFixture(let name):
            "The sample data file \(name).json could not be found."
        }
    }
}
