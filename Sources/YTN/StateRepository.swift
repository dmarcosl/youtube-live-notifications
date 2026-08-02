import Foundation
import YTNCore

@MainActor
final class StateRepository {
    private let defaults = UserDefaults.standard
    private let key = "YouTubeLiveNotificationsState.v2"

    func load() -> YTNState {
        do {
            return try YTNStateCodec.decode(defaults.data(forKey: key))
        } catch {
            return YTNState()
        }
    }

    func save(_ state: YTNState) {
        guard let data = try? YTNStateCodec.encode(state) else { return }
        defaults.set(data, forKey: key)
    }
}
