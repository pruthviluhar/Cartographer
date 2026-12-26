import SwiftUI
import SwiftData
import UserNotifications

enum LibraryChange {
    enum Item: String { case map = "Map", place = "Place", route = "Route" }

    case created(Item, String)
    case updated(Item, String)
    case deleted(Item, String)
    case imported(String)
    case favorite(Item, String, Bool)
    case pinned(String, Bool)
    case cleared

    enum Topic: Hashable {
        case created(Item), updated(Item), deleted(Item)
        case imported, favorited(Item), unfavorited(Item), pinned, unpinned, cleared

        var key: String {
            switch self {
            case .created(let item): return "\(item.rawValue).created"
            case .updated(let item): return "\(item.rawValue).updated"
            case .deleted(let item): return "\(item.rawValue).deleted"
            case .imported: return "Map.imported"
            case .favorited(let item): return "\(item.rawValue).favorited"
            case .unfavorited(let item): return "\(item.rawValue).unfavorited"
            case .pinned: return "Map.pinned"
            case .unpinned: return "Map.unpinned"
            case .cleared: return "Library.cleared"
            }
        }

        var title: String {
            switch self {
            case .created(let item): return "\(item.rawValue) Created"
            case .updated(let item): return "\(item.rawValue) Updated"
            case .deleted(let item): return "\(item.rawValue) Deleted"
            case .imported: return "Map Imported"
            case .favorited(let item): return "\(item.rawValue) Favorited"
            case .unfavorited(let item): return "\(item.rawValue) Removed from Favorites"
            case .pinned: return "Map Pinned"
            case .unpinned: return "Map Unpinned"
            case .cleared: return "Library Cleared"
            }
        }
    }

    var topic: Topic {
        switch self {
        case .created(let item, _): return .created(item)
        case .updated(let item, _): return .updated(item)
        case .deleted(let item, _): return .deleted(item)
        case .imported: return .imported
        case .favorite(let item, _, let added): return added ? .favorited(item) : .unfavorited(item)
        case .pinned(_, let pinned): return pinned ? .pinned : .unpinned
        case .cleared: return .cleared
        }
    }

    var message: (title: String, body: String) {
        let body: String
        switch self {
        case .created(_, let name): body = "“\(name)” was saved."
        case .updated(_, let name): body = "Your changes to “\(name)” were saved."
        case .deleted(_, let name): body = "“\(name)” was deleted."
        case .imported(let name): body = "“\(name)” was added to your library."
        case .favorite(_, let name, let added):
            body = added ? "“\(name)” was added to Favorites." : "“\(name)” was removed from Favorites."
        case .pinned(let name, let pinned):
            body = pinned ? "“\(name)” was pinned." : "“\(name)” was unpinned."
        case .cleared: body = "Your maps, places and routes were deleted from this device."
        }
        return (topic.title, body)
    }
}

extension ModelContext {
    @MainActor func deleteRouteReporting(_ route: RouteModel) throws {
        let name = route.name
        if let map = route.map {
            map.routeCount = map.routes.filter { $0.id != route.id }.count
        }
        delete(route)
        do {
            try saveReporting(.deleted(.route, name))
        } catch {
            rollback()
            throw error
        }
    }


    // Only explicit user actions should produce alerts. Background saves still reconcile reminders.
    @MainActor func saveReporting(_ change: LibraryChange) throws {
        guard hasChanges else { return }
        try save()
        LibraryAlerts.shared.report(change)
    }
}

@MainActor @Observable
final class LibraryAlerts {
    static let shared = LibraryAlerts()
    private var center: UNUserNotificationCenter { .current() }
    private let presenter = AlertPresenter()
    private var account: String?
    private var names: [UUID: String] = [:]
    private(set) var dates: [UUID: Date] = [:]
    private(set) var enabled = false
    private(set) var reminders = true
    private(set) var updates = true
    private var mutedTopics: Set<String> = []
    private(set) var requesting = false
    private(set) var denied = false
    var issue: String?
    private var allowed = false
    private var generation = 0
    private static let updateID = "library.update"
    private static let testID = "library.test"

    private init() {}

    // Keep recent actions distinct while allowing sign-out and opt-out to clear their notifications.
    private static let updateIDs = (0..<48).map { updateID + "." + String($0) }
    private var nextUpdate = UserDefaults.standard.integer(forKey: "Cartographer.nextUpdate")

    private var key: String { "Cartographer.alerts." + (account ?? "none") }
    private func reminderID(_ id: UUID) -> String { "library.place." + id.uuidString }

    func start(_ accountKey: String, places: [PlaceModel]) {
        center.delegate = presenter
        center.removePendingNotificationRequests(withIdentifiers: [Self.updateID])
        if account != accountKey {
            if account != nil { stop() }
            account = accountKey
            let defaults = UserDefaults.standard
            enabled = defaults.object(forKey: key + ".enabled") as? Bool ?? false
            reminders = defaults.object(forKey: key + ".reminders") as? Bool ?? true
            mutedTopics = Set(defaults.stringArray(forKey: key + ".mutedTopics") ?? [])
            updates = defaults.object(forKey: key + ".updates") as? Bool ?? true
            dates = (defaults.data(forKey: key).flatMap { try? JSONDecoder().decode([UUID: Date].self, from: $0) }) ?? [:]
        }
        reconcile(places)
        refresh()
    }

    func stop() {
        generation += 1
        clearScheduled()
        account = nil
        mutedTopics = []
        allowed = false
        enabled = false
        requesting = false
        names = [:]
        dates = [:]
        issue = nil
    }

    func clearLibrary() {
        clearScheduled()
        dates = [:]
        names = [:]
        persist()
    }

    private func clearScheduled() {
        cancel(dates.keys.map(reminderID) + [Self.updateID, Self.testID] + Self.updateIDs)
    }

    private func cancel(_ ids: [String]) {
        guard !ids.isEmpty else { return }
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
    }

    private func persist() {
        guard account != nil else { return }
        let defaults = UserDefaults.standard
        defaults.set(enabled, forKey: key + ".enabled")
        defaults.set(reminders, forKey: key + ".reminders")
        defaults.set(updates, forKey: key + ".updates")
        defaults.set(try? JSONEncoder().encode(dates), forKey: key)
    }

    func refresh(request: Bool = false) {
        guard account != nil, !requesting else { return }
        generation += 1
        let version = generation
        requesting = request
        Task {
            defer { if generation == version { requesting = false } }
            do {
                if request {
                    _ = try await center.requestAuthorization(options: [.alert, .sound])
                }
                let status = await center.notificationSettings().authorizationStatus
                guard generation == version else { return }
                allowed = [.authorized, .provisional, .ephemeral].contains(status)
                denied = status == .denied
                if request { enabled = allowed }
                if !allowed {
                    enabled = false
                    clearScheduled()
                    if request { issue = "Allow notifications in iOS Settings, then turn them on here." }
                }
                persist()
                reschedule()
            } catch {
                if generation == version { issue = error.localizedDescription }
            }
        }
    }

    func setEnabled(_ value: Bool) {
        if value { refresh(request: true) }
        else {
            generation += 1
            requesting = false
            enabled = false
            clearScheduled()
            persist()
        }
    }

    func setReminders(_ value: Bool) {
        reminders = value
        persist()
        reschedule()
    }

    func setUpdates(_ value: Bool) {
        updates = value
        if !value { cancel([Self.updateID] + Self.updateIDs) }
        persist()
    }

    func reconcile(_ places: [PlaceModel]) {
        let previous = names
        names = Dictionary(places.map { ($0.id, $0.name) }, uniquingKeysWith: { a, _ in a })
        let removed = dates.keys.filter { names[$0] == nil }
        cancel(removed.map(reminderID))
        dates = dates.filter { names[$0.key] != nil && $0.value > Date() }
        persist()
        for (id, date) in dates where previous[id] != names[id] {
            schedule(id, at: date)
        }
    }

    func setDate(_ date: Date?, for id: UUID) {
        if let date {
            guard date > Date(), names[id] != nil else {
                issue = "Choose a future time for a saved place."
                return
            }
            guard dates[id] != nil || dates.count < 60 else {
                issue = "Remove a reminder before adding another. You can have 60 upcoming reminders."
                return
            }
            dates[id] = date
            schedule(id, at: date)
        } else {
            dates[id] = nil
            cancel([reminderID(id)])
        }
        persist()
    }

    private func reschedule() {
        guard enabled, allowed, reminders else {
            cancel(dates.keys.map(reminderID))
            return
        }
        dates = dates.filter { $0.value > Date() }
        for (id, date) in dates { schedule(id, at: date) }
    }

    private func schedule(_ id: UUID, at date: Date) {
        guard enabled, allowed, reminders, let name = names[id], date > Date() else { return }
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second, .timeZone], from: date)
        send(id: reminderID(id), title: "Place Reminder", body: "Remember to visit \(name).",
             trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false))
    }

    func librarySaved(context: ModelContext) {
        guard account != nil else { return }
        do {
            let places = try context.fetch(FetchDescriptor<PlaceModel>())
            reconcile(places)
        } catch { issue = error.localizedDescription }
    }

    func isAllowed(_ topic: LibraryChange.Topic) -> Bool {
        !mutedTopics.contains(topic.key)
    }

    func setAllowed(_ value: Bool, for topic: LibraryChange.Topic) {
        guard account != nil else { return }
        if value { mutedTopics.remove(topic.key) }
        else { mutedTopics.insert(topic.key) }
        UserDefaults.standard.set(mutedTopics.sorted(), forKey: key + ".mutedTopics")
    }

    func report(_ change: LibraryChange) {
        guard account != nil, enabled, updates, isAllowed(change.topic) else { return }
        let message = change.message
        let id = Self.updateIDs[nextUpdate % Self.updateIDs.count]
        nextUpdate = (nextUpdate + 1) % Self.updateIDs.count
        UserDefaults.standard.set(nextUpdate, forKey: "Cartographer.nextUpdate")
        send(id: id, title: message.title, body: message.body, trigger: nil)
    }

    private func send(id: String, title: String, body: String, trigger: UNNotificationTrigger?) {
        let content = UNMutableNotificationContent()
        if id.hasPrefix(Self.updateID) { content.threadIdentifier = Self.updateID }
        content.title = title
        content.body = body
        content.sound = .default
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        let owner = account
        center.add(request) { error in
            if let error {
                Task { @MainActor in
                    if self.account == owner { self.issue = error.localizedDescription }
                }
            }
        }
    }
}

private final class AlertPresenter: NSObject, UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                             willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
