import Combine
import Foundation

@MainActor
final class PostsViewModel: ObservableObject {
    @Published private(set) var state: LoadState<[Post]> = .idle
    private let getPosts: any GetPostsUseCaseProtocol

    init(getPosts: any GetPostsUseCaseProtocol) {
        self.getPosts = getPosts
    }

    func load() async {
        if case .loading = state { return }
        state = .loading
        do {
            let posts = try await getPosts.execute()
            try Task.checkCancellation()
            state = .loaded(posts)
        } catch {
            // Navigation can cancel a SwiftUI .task; this is not a user-facing error.
            if Task.isCancelled || error is CancellationError {
                state = .idle
            } else {
                state = .failed(error.localizedDescription)
            }
        }
    }
}
