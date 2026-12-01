import SwiftUI

@main
struct CodeReviewTestApp: App {
    private let dependencies = AppDependencies.make()

    var body: some Scene {
        WindowGroup {
            AppCoordinatorView(dependencies: dependencies)
                .tint(.indigo)
        }
    }
}
