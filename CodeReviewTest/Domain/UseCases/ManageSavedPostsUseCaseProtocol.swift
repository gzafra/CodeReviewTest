@MainActor
protocol ManageSavedPostsUseCaseProtocol {
    func execute(action: String, post: Post?, query: String, newestFirst: Bool) -> [SavedPost]
}
