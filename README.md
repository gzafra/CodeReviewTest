# CodeReviewTest

A small SwiftUI iOS template with a posts list, a detail screen, MVVM, and Clean Architecture. It uses Swift concurrency and dependency injection, with no third-party runtime dependencies.

## Run

1. Open `CodeReviewTest.xcodeproj` in Xcode 16 or newer (created and verified with Xcode 26.2).
2. Select the **CodeReviewTest** scheme and an iOS simulator.
3. Run with **⌘R**. Tap a post to load its detail; swipe down on the list to refresh.

The deployment target is **iOS 17.0**. For a physical device, select your development team in Signing & Capabilities and adjust the bundle identifier if necessary.

## Local JSON or network

| Scheme / configuration | Data source |
| --- | --- |
| `CodeReviewTest` / Debug | Bundled JSON, works offline |
| `CodeReviewTest-Network` / DebugNetwork | HTTPS API |
| Either scheme / Release (Archive) | HTTPS API |

Debug defines `DEBUG` and `USE_MOCK_DATA` under **Swift Active Compilation Conditions**. `AppDependencies.make()` uses `#if DEBUG && USE_MOCK_DATA` to select the local data source. Removing `USE_MOCK_DATA` from Debug also enables the network path. Release always selects the network path.

The network source calls the public [JSONPlaceholder API](https://jsonplaceholder.typicode.com/): `GET /posts` for the list and `GET /posts/{id}` for detail. It requires no API key. Network content differs from the small local sample. HTTP failures, decoding failures, and connection errors are surfaced with a retry action; there is no silent fallback to mocks.

`Resources/Fixtures/posts.json` supplies the local list. Each `post-{id}.json` supplies the independently loaded detail. When adding a local post, add both its list entry and its matching detail file.

## Structure

```text
CodeReviewTest/
  App/            App entry point and dependency composition
  Domain/         Post entity, repository contract, list/detail use cases
  Data/           DTO mapping, repository, local/remote data sources, HTTP client
  Presentation/   SwiftUI views, MainActor view models, loading/error states
  Resources/      Bundled JSON fixtures
CodeReviewTestTests/     Unit and integration tests
CodeReviewTestUITests/   List → detail → back UI test
```

The dependency flow is **View → ViewModel → UseCase → Repository contract**. The Data layer implements the repository and delegates to a selected data source. The Domain layer does not import SwiftUI or depend on networking/storage. The App layer wires concrete implementations together.

Views pass a post ID to the detail screen, which loads through its own use case. View models expose idle, loading, loaded, and failed states. Cancellation is handled separately from user-facing errors. Dependencies are protocol-based so tests can substitute local or controlled implementations.

## Tests

Use **⌘U** with the `CodeReviewTest` scheme. The suite checks bundled list/detail consistency, missing fixtures, DTO mapping, remote endpoint paths, invalid JSON, HTTP status handling, view-model retry/cancellation/empty states, and navigation. Tests do not depend on the live API.

From the command line, substitute an available simulator name:

```sh
xcodebuild -project CodeReviewTest.xcodeproj \
  -scheme CodeReviewTest \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  CODE_SIGNING_ALLOWED=NO test
```

## Project generation

The generated Xcode project and shared schemes are committed, so XcodeGen is **not required to open or build** the app. `project.yml` is the project configuration source. If you change targets, build settings, or files, regenerate with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
xcodegen generate
```

This is a minimal development template. It does not configure a signing team, an App Store icon, or distribution assets.
