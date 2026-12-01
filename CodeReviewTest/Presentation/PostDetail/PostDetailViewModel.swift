import Combine
import Foundation

@MainActor
final class PostDetailViewModel: ObservableObject {
    @Published private(set) var state: LoadState<Post> = .idle
    private let postID: Int
    private let getPostDetail: any GetPostDetailUseCase

    init(postID: Int, getPostDetail: any GetPostDetailUseCase) {
        self.postID = postID
        self.getPostDetail = getPostDetail
    }

    func load() async {
        if case .loading = state { return }
        state = .loading
        do {
            let post = try await getPostDetail.execute(id: postID)
            try Task.checkCancellation()
            state = .loaded(post)
        } catch {
            if Task.isCancelled || error is CancellationError {
                state = .idle
            } else {
                state = .failed(error.localizedDescription)
            }
        }
    }
}
