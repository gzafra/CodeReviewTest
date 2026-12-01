import Foundation

final class DefaultSavedPostsStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> [SavedPost] {
        guard let data = defaults.data(forKey: "saved_posts") else { return [] }
        return (try? JSONDecoder().decode([SavedPost].self, from: data)) ?? []
    }

    func save(_ posts: [SavedPost]) {
        let data = try? JSONEncoder().encode(posts)
        defaults.set(data, forKey: "saved_posts")
    }
}
