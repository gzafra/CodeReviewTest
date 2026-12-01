import SwiftUI

struct PostDetailView: View {
    @StateObject private var viewModel: PostDetailViewModel
    @State private var showSavedConfirmation = false
    private let savedPostsUseCase = DefaultManageSavedPostsUseCase()

    init(postID: Int, getPostDetail: any GetPostDetailUseCaseProtocol) {
        _viewModel = StateObject(wrappedValue: PostDetailViewModel(postID: postID, getPostDetail: getPostDetail))
    }

    var body: some View {
        content
            .navigationTitle("Post detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if case .loaded(let post) = viewModel.state {
                        Button {
                            _ = savedPostsUseCase.execute(action: "save", post: post, newestFirst: true)
                            showSavedConfirmation = true
                        } label: {
                            Label("Save post", systemImage: "bookmark")
                        }
                        .accessibilityIdentifier("save-post")
                    }
                }
            }
            .alert("Post saved", isPresented: $showSavedConfirmation) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Find it in your saved posts.")
            }
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading post…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let post):
            PostDetailContentView(post: post)
        case .failed(let message):
            RetryView(message: message) { await viewModel.load() }
        }
    }
}
