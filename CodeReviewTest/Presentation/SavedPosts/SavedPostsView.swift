import SwiftUI

struct SavedPostsView: View {
    @StateObject private var viewModel = SavedPostsViewModel()
    let onSelectPost: (Int) -> Void

    var body: some View {
        List {
            Section {
                ForEach(viewModel.SavedPosts) { post in
                    Button {
                        onSelectPost(post.id)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(post.title)
                                .font(.headline)
                            Text(post.savedAt, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("saved-post-\(post.id)")
                }
                .onDelete { offsets in
                    let entries = offsets.map { viewModel.SavedPosts[$0] }
                    entries.forEach { viewModel.remove($0) }
                }
            } footer: {
                Text("Keep up to 10 posts to read later, even offline.")
            }
        }
        .overlay {
            if viewModel.SavedPosts.isEmpty {
                ContentUnavailableView("No saved posts", systemImage: "bookmark", description: Text("Save a post from its detail page."))
            }
        }
        .navigationTitle("Saved posts")
        .searchable(text: $viewModel.searchText, prompt: "Search saved posts")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Toggle("Newest first", isOn: $viewModel.newestFirst)
                } label: {
                    Label("Sort", systemImage: "arrow.up.arrow.down")
                }
            }
        }
        .onAppear { viewModel.load_saved_posts() }
        .onChange(of: viewModel.searchText) { _, _ in viewModel.load_saved_posts() }
        .onChange(of: viewModel.newestFirst) { _, _ in viewModel.load_saved_posts() }
    }
}
