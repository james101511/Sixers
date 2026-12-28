import SwiftUI
import UserNotifications

enum AppTab: Hashable { case home, days, tickets, todo, more }
enum Sync: Equatable { case idle, loading, failed }

@MainActor @Observable
final class TripStore {
    private(set) var site: SiteData?
    private(set) var updated: Date?
    private(set) var sync = Sync.idle
    var tab = AppTab.home
    var day = 1
    var showPasses = false
    var english: Bool { didSet { UserDefaults.standard.set(english, forKey: "english"); reschedule() } }
    var appearance: Int { didSet { UserDefaults.standard.set(appearance, forKey: "appearance") } }
    private(set) var done: Set<String>
    private(set) var reminders: Bool
    var remindersDenied = false

    init() {
        let d = UserDefaults.standard
        english = d.object(forKey: "english") == nil ? !(Locale.preferredLanguages.first ?? "zh").hasPrefix("zh") : d.bool(forKey: "english")
        appearance = d.integer(forKey: "appearance")
        done = Set(d.stringArray(forKey: "done") ?? [])
        reminders = d.bool(forKey: "reminders")
        if let c = SiteData.cached(), let s = try? SiteData.parse(c.source) { site = s; updated = c.date }
        else if let b = try? SiteData.bundled() { site = try? SiteData.parse(b) }
        if let t = trip, let i = Self.today(t) { day = i }
        #if DEBUG
        if let s = d.string(forKey: "openTab"), let t = ["home": AppTab.home, "days": .days, "tickets": .tickets, "todo": .todo, "more": .more][s] { tab = t }
        showPasses = d.bool(forKey: "openPasses")
        if d.integer(forKey: "openDay") > 0 { day = d.integer(forKey: "openDay") }
        #endif
    }

    var trip: Trip? { english ? site?.book.en : site?.book.zh }
    func s(_ zh: String, _ en: String) -> String { english ? en : zh }
    var scheme: ColorScheme? { [nil, .light, .dark][min(max(appearance, 0), 2)] }

    /// 旅途中打開 app，直接停在今天。
    static func today(_ trip: Trip) -> Int? {
        trip.moments.last { $0.date <= Clock.now }.flatMap { m in m.index >= 0 ? m.day : nil }
    }

    func refresh() async {
        guard sync != .loading else { return }
        sync = .loading
        do {
            let source = try await SiteData.download()
            let fresh = try await Task.detached { try SiteData.parse(source) }.value
            try SiteData.save(source)
            site = fresh
            updated = Date()
            sync = .idle
            reschedule()
        } catch { sync = .failed }
    }

    func open(day n: Int) { day = n; tab = .days }

    func toggle(_ id: String) {
        if done.remove(id) == nil { done.insert(id) }
        UserDefaults.standard.set(Array(done), forKey: "done")
        reschedule()
    }

    // MARK: 期限提醒

    func setReminders(_ on: Bool) async {
        if on {
            let ok = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
            remindersDenied = !ok
            reminders = ok
        } else { reminders = false }
        UserDefaults.standard.set(reminders, forKey: "reminders")
        reschedule()
    }

    /// 期限前一天晚上八點和當天早上九點各提醒一次；打勾的就不再提醒。
    func reschedule() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard reminders, let trip else { return }
        for todo in trip.todos.flatMap(\.items) where !done.contains(todo.id) {
            guard let due = todo.due else { continue }
            let zone = trip.days.first { $0.date == due }.map { Clock.zone($0.city) } ?? Clock.taipei
            guard let morning = Clock.date(due, "09:00", zone) else { continue }
            for (tag, when, label) in [("eve", morning.addingTimeInterval(-13 * 3600), s("明天要處理", "Due tomorrow")), ("day", morning, s("今天要處理", "Due today"))] where when > Date() {
                let content = UNMutableNotificationContent()
                content.title = "\(label)：\(todo.title)"
                content.body = todo.text
                content.sound = .default
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: when.timeIntervalSinceNow, repeats: false)
                center.add(UNNotificationRequest(identifier: "\(todo.id).\(tag)", content: content, trigger: trigger))
            }
        }
    }
}
