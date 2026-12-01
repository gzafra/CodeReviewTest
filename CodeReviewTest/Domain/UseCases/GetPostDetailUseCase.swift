protocol GetPostDetailUseCase: Sendable {
    func execute(id: Int) async throws -> Post
}

struct DefaultGetPostDetailUseCase: GetPostDetailUseCase {
    let repository: any PostRepository

    func execute(id: Int) async throws -> Post {
        try await repository.post(id: id)
    }
}
