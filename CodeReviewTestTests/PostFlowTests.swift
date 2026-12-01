import Foundation
import Testing
@testable import CodeReviewTest

struct PostFlowTests {
    @Test func bundledListAndEveryDetailAgree() async throws {
        let repository = DefaultPostRepository(dataSource: DefaultLocalPostDataSource())
        let posts = try await DefaultGetPostsUseCase(repository: repository).execute()
        #expect(posts.count == 3)
        #expect(Set(posts.map(\.id)).count == posts.count)
        for post in posts {
            let detail = try await DefaultGetPostDetailUseCase(repository: repository).execute(id: post.id)
            #expect(detail == post)
            #expect(!detail.body.isEmpty)
        }
    }

    @Test func missingLocalDetailThrows() async {
        await #expect(throws: LocalDataError.self) {
            try await DefaultLocalPostDataSource().fetchPost(id: 999)
        }
    }

    @Test func remoteListAndDetailUseCorrectPathsAndMapFields() async throws {
        let client = DefaultStubHTTPClient()
        let repository = DefaultPostRepository(dataSource: DefaultRemotePostDataSource(client: client))
        let posts = try await DefaultGetPostsUseCase(repository: repository).execute()
        let detail = try await DefaultGetPostDetailUseCase(repository: repository).execute(id: 42)
        #expect(posts == [samplePost])
        #expect(detail == samplePost)
        #expect(await client.paths == ["posts", "posts/42"])
    }

    @Test func malformedRemoteJSONThrows() async {
        let dataSource = DefaultRemotePostDataSource(client: DefaultInvalidJSONClient())
        await #expect(throws: DecodingError.self) {
            try await dataSource.fetchPosts()
        }
    }

    @Test @MainActor func listRecoversAfterFailure() async {
        let viewModel = PostsViewModel(getPosts: DefaultFlakyPostsUseCase())
        await viewModel.load()
        guard case .failed(let message) = viewModel.state else {
            Issue.record("Expected an error state")
            return
        }
        #expect(!message.isEmpty)
        await viewModel.load()
        guard case .loaded(let posts) = viewModel.state else {
            Issue.record("Expected retry to load posts")
            return
        }
        #expect(posts == [samplePost])
    }

    @Test @MainActor func emptyListIsAValidLoadedState() async {
        let viewModel = PostsViewModel(getPosts: DefaultEmptyPostsUseCase())
        await viewModel.load()
        guard case .loaded(let posts) = viewModel.state else {
            Issue.record("Expected loaded state for empty results")
            return
        }
        #expect(posts.isEmpty)
    }

    @Test @MainActor func cancellationDoesNotDisplayAnError() async {
        let viewModel = PostsViewModel(getPosts: DefaultCancelledPostsUseCase())
        await viewModel.load()
        guard case .idle = viewModel.state else {
            Issue.record("Expected cancellation to restore idle state")
            return
        }
    }

    @Test @MainActor func detailLoadsUsingRequestedID() async {
        let client = DefaultStubHTTPClient()
        let repository = DefaultPostRepository(dataSource: DefaultRemotePostDataSource(client: client))
        let viewModel = PostDetailViewModel(postID: 42, getPostDetail: DefaultGetPostDetailUseCase(repository: repository))
        await viewModel.load()
        guard case .loaded(let post) = viewModel.state else {
            Issue.record("Expected loaded detail")
            return
        }
        #expect(post == samplePost)
        #expect(await client.paths == ["posts/42"])
    }

    @Test @MainActor func missingDetailProducesErrorState() async {
        let repository = DefaultPostRepository(dataSource: DefaultLocalPostDataSource())
        let viewModel = PostDetailViewModel(postID: 999, getPostDetail: DefaultGetPostDetailUseCase(repository: repository))
        await viewModel.load()
        guard case .failed(let message) = viewModel.state else {
            Issue.record("Expected an error for a missing detail")
            return
        }
        #expect(message.contains("post-999.json"))
    }
}

private let samplePost = Post(id: 42, authorID: 7, title: "A sample title", body: "A sample body")
private let sampleJSON = #"{"id":42,"userId":7,"title":"A sample title","body":"A sample body"}"#

private actor DefaultStubHTTPClient: HTTPClientProtocol {
    private(set) var paths: [String] = []

    func get(path: String) async throws -> Data {
        paths.append(path)
        return Data((path == "posts" ? "[\(sampleJSON)]" : sampleJSON).utf8)
    }
}

private struct DefaultInvalidJSONClient: HTTPClientProtocol {
    func get(path: String) async throws -> Data {
        Data("not JSON".utf8)
    }
}

private actor DefaultFlakyPostsUseCase: GetPostsUseCaseProtocol {
    private var attempts = 0

    func execute() async throws -> [Post] {
        attempts += 1
        if attempts == 1 { throw URLError(.notConnectedToInternet) }
        return [samplePost]
    }
}

private struct DefaultEmptyPostsUseCase: GetPostsUseCaseProtocol {
    func execute() async throws -> [Post] { [] }
}

private struct DefaultCancelledPostsUseCase: GetPostsUseCaseProtocol {
    func execute() async throws -> [Post] { throw CancellationError() }
}
