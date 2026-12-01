import Foundation

struct DefaultRemotePostDataSource: PostDataSourceProtocol {
    let client: any HTTPClientProtocol

    func fetchPosts() async throws -> [PostDTO] {
        let data = try await client.get(path: "posts")
        return try JSONDecoder().decode([PostDTO].self, from: data)
    }

    func fetchPost(id: Int) async throws -> PostDTO {
        let data = try await client.get(path: "posts/\(id)")
        return try JSONDecoder().decode(PostDTO.self, from: data)
    }
}
