protocol GetPostsUseCaseProtocol: Sendable {
    func execute() async throws -> [Post]
}
