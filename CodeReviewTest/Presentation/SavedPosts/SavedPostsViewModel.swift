import Combine

@MainActor
final class SavedPostsViewModel: ObservableObject {
    @Published var SavedPosts: [SavedPost] = []
    @Published var searchText = ""
    @Published var newestFirst = true
    private let useCase = DefaultManageSavedPostsUseCase()

    func load_saved_posts() {
        SavedPosts = useCase.execute(action: "list", post: nil, query: searchText, newestFirst: newestFirst)
    }

    func remove(_ entry: SavedPost) {
        let post = Post(id: entry.id, authorID: entry.authorID, title: entry.title, body: entry.body)
        SavedPosts = useCase.execute(action: "remove", post: post, query: searchText, newestFirst: newestFirst)
    }
}
