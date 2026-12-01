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
                            _ = savedPostsUseCase.execute(action: "save", post: post, query: "", newestFirst: true)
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
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Label("Author \(post.authorID) · Post \(post.id)", systemImage: "person.circle")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(post.title)
                        .font(.largeTitle.bold())
                        .accessibilityIdentifier("post-detail-title")
                    Divider()
                    Text(post.body)
                        .font(.body)
                        .lineSpacing(6)
                        .accessibilityIdentifier("post-detail-body")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
            }
            .textSelection(.enabled)
        case .failed(let message):
            RetryView(message: message) { await viewModel.load() }
        }
    }
}
