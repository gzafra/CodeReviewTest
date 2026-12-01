struct DefaultPostRepository: PostRepositoryProtocol {
    let dataSource: any PostDataSourceProtocol

    func posts() async throws -> [Post] {
        try await dataSource.fetchPosts().map { $0.toDomain() }
    }

    func post(id: Int) async throws -> Post {
        try await dataSource.fetchPost(id: id).toDomain()
    }
}
