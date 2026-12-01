struct Post: Identifiable, Hashable, Sendable {
    let id: Int
    let authorID: Int
    let title: String
    let body: String
}
