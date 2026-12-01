protocol GetPostsUseCase: Sendable {
    func execute() async throws -> [Post]
}

struct DefaultGetPostsUseCase: GetPostsUseCase {
    let repository: any PostRepository

    func execute() async throws -> [Post] {
        try await repository.posts()
    }
}
