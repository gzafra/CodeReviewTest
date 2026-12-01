struct DefaultGetPostsUseCase: GetPostsUseCaseProtocol {
    let repository: any PostRepositoryProtocol

    func execute() async throws -> [Post] {
        try await repository.posts()
    }
}
