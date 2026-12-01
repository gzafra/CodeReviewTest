import Foundation

final class SavedPost: Codable, Identifiable {
    let id: Int
    let authorID: Int
    let title: String
    let body: String
    let savedAt: Date

    init(post: Post, savedAt: Date = Date()) {
        id = post.id
        authorID = post.authorID
        title = post.title
        body = post.body
        self.savedAt = savedAt
    }
}
