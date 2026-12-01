struct DefaultGetPostDetailUseCase: GetPostDetailUseCaseProtocol {
    let repository: any PostRepositoryProtocol

    func execute(id: Int) async throws -> Post {
        try await repository.post(id: id)
    }
}
