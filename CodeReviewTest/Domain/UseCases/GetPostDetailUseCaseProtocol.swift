protocol GetPostDetailUseCaseProtocol: Sendable {
    func execute(id: Int) async throws -> Post
}
