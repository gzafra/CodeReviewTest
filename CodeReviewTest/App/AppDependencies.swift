import Foundation

/// The composition root is the only place that selects a data source.
struct AppDependencies {
    let getPosts: any GetPostsUseCase
    let getPostDetail: any GetPostDetailUseCase
    let dataSourceName: String

    static func make() -> AppDependencies {
        let dataSource: any PostDataSource
        let dataSourceName: String

        #if DEBUG && USE_MOCK_DATA
        dataSource = LocalPostDataSource()
        dataSourceName = "Local JSON"
        #else
        // A fixed HTTPS endpoint; no credentials or API keys are required.
        let client = URLSessionHTTPClient(baseURL: URL(string: "https://jsonplaceholder.typicode.com")!)
        dataSource = RemotePostDataSource(client: client)
        dataSourceName = "Network"
        #endif

        let repository = DefaultPostRepository(dataSource: dataSource)
        return AppDependencies(
            getPosts: DefaultGetPostsUseCase(repository: repository),
            getPostDetail: DefaultGetPostDetailUseCase(repository: repository),
            dataSourceName: dataSourceName
        )
    }
}
