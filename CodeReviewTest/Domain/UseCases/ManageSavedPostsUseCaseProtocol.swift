@MainActor
protocol ManageSavedPostsUseCaseProtocol {
    func execute(action: String, post: Post?, newestFirst: Bool) -> [SavedPost]
}
