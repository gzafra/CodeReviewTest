protocol PostRepository: Sendable {
    func posts() async throws -> [Post]
    func post(id: Int) async throws -> Post
}
