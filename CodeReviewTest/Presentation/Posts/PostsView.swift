import SwiftUI

struct PostsView: View {
    @StateObject private var viewModel: PostsViewModel
    private let dataSourceName: String
    private let onSelectPost: (Int) -> Void
    private let onShowSavedPosts: () -> Void

    init(getPosts: any GetPostsUseCaseProtocol, dataSourceName: String, onSelectPost: @escaping (Int) -> Void, onShowSavedPosts: @escaping () -> Void) {
        self.dataSourceName = dataSourceName
        self.onSelectPost = onSelectPost
        self.onShowSavedPosts = onShowSavedPosts
        _viewModel = StateObject(wrappedValue: PostsViewModel(getPosts: getPosts))
    }

    var body: some View {
        content
            .navigationTitle("Posts")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: onShowSavedPosts) {
                        Label("Saved", systemImage: "bookmark")
                    }
                    .accessibilityIdentifier("show-saved-posts")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Text(dataSourceName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading posts…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let posts):
            if posts.isEmpty {
                ContentUnavailableView("No posts yet", systemImage: "text.page", description: Text("New posts will appear here."))
            } else {
                List(posts) { post in
                    Button {
                        onSelectPost(post.id)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(post.title)
                                    .font(.headline)
                                Text(post.body)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                            Spacer(minLength: 12)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("post-row-\(post.id)")
                }
                .listStyle(.insetGrouped)
                .refreshable { await viewModel.load() }
            }
        case .failed(let message):
            RetryView(message: message) { await viewModel.load() }
        }
    }
}
