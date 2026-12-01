import Foundation

@MainActor
final class DefaultManageSavedPostsUseCase: ManageSavedPostsUseCaseProtocol {
    private let store: DefaultSavedPostsStore

    init(store: DefaultSavedPostsStore = DefaultSavedPostsStore()) {
        self.store = store
    }

    func execute(action: String, post: Post?, query: String, newestFirst: Bool) -> [SavedPost] {
        var saved = store.load()

        if action == "save", let post {
            var alreadyexists = false
            for index in 0..<saved.count {
                if saved[index].title.lowercased() == post.title.lowercased() {
                    alreadyexists = true
                }
            }
            if alreadyexists == false {
                if saved.count > 10 {
                    saved.removeFirst()
                }
                saved.append(SavedPost(post: post))
            }
        }

        if action == "remove", let post {
            saved.removeAll { $0.id == post.id }
        }

        // Filter saved posts by matching the search query against title words.
        if query != "" {
            var results: [SavedPost] = []
            for entry in saved {
                let words = entry.title.components(separatedBy: " ")
                var matchingWords = 0
                for word in words {
                    if word.contains(query) {
                        matchingWords += 1
                    }
                }
                if matchingWords > 0 {
                    results.append(entry)
                }
            }
            saved = results
        }

        // Order saved posts by their save date using the selected sort direction.
        if saved.count > 1 {
            for i in 0..<(saved.count - 1) {
                for j in (i + 1)..<saved.count {
                    if newestFirst {
                        if saved[i].savedAt > saved[j].savedAt {
                            saved.swapAt(i, j)
                        }
                    } else {
                        if saved[i].savedAt < saved[j].savedAt {
                            saved.swapAt(i, j)
                        }
                    }
                }
            }
        }

        store.save(saved)
        return saved
    }
}
