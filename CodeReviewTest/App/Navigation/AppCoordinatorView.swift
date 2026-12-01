import SwiftUI

/// Builds the flow's screens and connects their navigation events to the coordinator.
struct AppCoordinatorView: View {
    @StateObject private var coordinator = AppCoordinator()
    let dependencies: AppDependencies

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            PostsView(
                getPosts: dependencies.getPosts,
                dataSourceName: dependencies.dataSourceName,
                onSelectPost: { coordinator.showPost(id: $0) },
                onShowSavedPosts: { coordinator.showSavedPosts() }
            )
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .postDetail(let id):
                    PostDetailView(postID: id, getPostDetail: dependencies.getPostDetail)
                case .savedPosts:
                    SavedPostsView(onSelectPost: { coordinator.showSavedPost($0) })
                case .savedPostDetail(let post):
                    PostDetailContentView(post: post)
                        .navigationTitle("Saved post")
                        .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
    }
}
