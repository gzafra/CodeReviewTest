import Combine

enum AppRoute: Hashable {
    case postDetail(id: Int)
    case savedPosts
    case savedPostDetail(post: Post)
}

/// Owns navigation state for a single window. SwiftUI updates the path on back navigation.
@MainActor
final class AppCoordinator: ObservableObject {
    @Published var path: [AppRoute] = []

    func showPost(id: Int) {
        path.append(.postDetail(id: id))
    }

    func showSavedPosts() {
        path.append(.savedPosts)
    }

    func showSavedPost(_ savedPost: SavedPost) {
        let post = Post(
            id: savedPost.id,
            authorID: savedPost.authorID,
            title: savedPost.title,
            body: savedPost.body
        )
        path.append(.savedPostDetail(post: post))
    }
}
