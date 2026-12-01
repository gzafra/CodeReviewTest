struct DefaultPostRepository: PostRepository {
    let dataSource: any PostDataSource

    func posts() async throws -> [Post] {
        try await dataSource.fetchPosts().map { $0.toDomain() }
    }

    func post(id: Int) async throws -> Post {
        try await dataSource.fetchPost(id: id).toDomain()
    }
}
