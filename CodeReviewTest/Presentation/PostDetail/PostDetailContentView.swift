import SwiftUI

struct PostDetailContentView: View {
    let post: Post

    var body: some View {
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
    }
}
