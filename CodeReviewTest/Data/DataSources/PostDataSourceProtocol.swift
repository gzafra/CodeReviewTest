protocol PostDataSourceProtocol: Sendable {
    func fetchPosts() async throws -> [PostDTO]
    func fetchPost(id: Int) async throws -> PostDTO
}
