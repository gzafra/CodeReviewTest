struct PostDTO: Decodable, Sendable {
    let id: Int
    let userId: Int
    let title: String
    let body: String

    func toDomain() -> Post {
        Post(id: id, authorID: userId, title: title, body: body)
    }
}
