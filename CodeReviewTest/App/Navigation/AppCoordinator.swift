import Combine

enum AppRoute: Hashable {
    case postDetail(id: Int)
    case savedPosts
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
}
