import SwiftUI

struct PostsView: View {
    @StateObject private var viewModel: PostsViewModel
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _viewModel = StateObject(wrappedValue: PostsViewModel(getPosts: dependencies.getPosts))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Posts")
                .navigationDestination(for: Int.self) { postID in
                    PostDetailView(postID: postID, getPostDetail: dependencies.getPostDetail)
                }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text(dependencies.dataSourceName)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .task { await viewModel.load() }
        }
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
                    NavigationLink(value: post.id) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(post.title)
                                .font(.headline)
                            Text(post.body)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .padding(.vertical, 6)
                    }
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
