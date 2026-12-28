import Foundation

struct Book: Decodable { let zh, en: Trip; let skylines: [String: String] }

struct Trip: Decodable {
    let title, intro, wear: String
    let route: [RouteStep]
    let games: [Game]
    let passes: [Pass]
    let days: [Day]
    let stays: [Stay]
    let weather: [Weather]
    let legs: [Leg]
    let costs: [Cost]
    let todos: [TodoGroup]
    let transport, notes: [InfoSection]
}
struct RouteStep: Decodable { let city, name, mode: String?; let label: String; let nights: Int? }
struct Game: Decodable, Identifiable {
    let date, weekday, awayKey, homeKey, away, home, awayColor, homeColor, tip, venue, section, row: String
    let seat: String?
    let price, tag, caption, svg: String
    var id: String { date }
}
struct Stop: Decodable { let code, place, time, date, weekday: String }
struct Pass: Decodable, Identifiable {
    let kind, carrier, color, mode: String
    let from, to: Stop
    let duration, note: String
    var id: String { from.date + from.code + from.time }
}
struct Day: Decodable, Identifiable {
    let n: Int
    let date, weekday, city, cityName, title, summary, stay: String
    let game: Bool
    let items: [Item]
    var id: Int { n }
}
struct Item: Decodable { let time, key, title, text: String; let game, friend: Bool }
struct Stay: Decodable { let city, name, dates, text: String }
struct Weather: Decodable { let city, name: String; let low, high: Int?; let text: String }
struct Leg: Decodable { let mode, title, time, text: String }
struct Cost: Decodable {
    let category, title, detail: String
    let link: String?
    let currency: String
    let amount: Double
    let status, state: String
}
struct TodoGroup: Decodable { let title: String; let items: [Todo] }
struct Todo: Decodable, Identifiable { let id, title, text: String; let due: String? }
struct InfoSection: Decodable { let title: String; let fares: [Fare]; let items: [Info] }
struct Fare: Decodable { let city, name, price, note: String }
struct Info: Decodable { let lead, text: String }

/// 行程上的一個時間點，已換算成真正的時刻（含當地時區）。
struct Moment { let date: Date; let zone: TimeZone; let day: Int; let index: Int; let title, clock: String }

enum Clock {
    static let taipei = TimeZone(identifier: "Asia/Taipei")!
    static let chicago = TimeZone(identifier: "America/Chicago")!
    static let eastern = TimeZone(identifier: "America/New_York")!
    static func zone(_ city: String) -> TimeZone { city == "chi" ? chicago : eastern }

    static func date(_ day: String, _ time: String, _ zone: TimeZone) -> Date? {
        let d = day.split(separator: "/").compactMap { Int($0) }, t = time.split(separator: ":").compactMap { Int($0) }
        guard d.count == 2, t.count == 2 else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        return cal.date(from: DateComponents(year: 2027, month: d[0], day: d[1], hour: t[0], minute: t[1]))
    }
    /// 測試時可以用 -fakeNow 2027-02-27T17:00:00-06:00 假裝成旅途中的某一刻。
    static var now: Date {
        #if DEBUG
        if let s = UserDefaults.standard.string(forKey: "fakeNow"), let d = ISO8601DateFormatter().date(from: s) { return d }
        #endif
        return Date()
    }
    static func daysUntil(_ date: Date, from now: Date) -> Int {
        let cal = Calendar.current
        return cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: date)).day ?? 0
    }
}

extension Trip {
    /// 依時間排好的行程，不含朋友自己走的那幾項。
    var moments: [Moment] {
        var out: [Moment] = []
        if let f = passes.first, let d = Clock.date(f.from.date, f.from.time, Clock.taipei) {
            out.append(Moment(date: d, zone: Clock.taipei, day: 1, index: -1, title: "\(f.carrier)，\(f.from.code)→\(f.to.code)", clock: f.from.time))
        }
        for day in days {
            for (i, item) in day.items.enumerated() where !item.friend {
                let parts = item.time.split(separator: " ").map(String.init)
                let zone = parts.count == 2 ? Clock.taipei : Clock.zone(day.city)
                guard let d = Clock.date(parts.count == 2 ? parts[0] : day.date, parts.last ?? "", zone) else { continue }
                out.append(Moment(date: d, zone: zone, day: day.n, index: i, title: item.title, clock: parts.last ?? ""))
            }
        }
        return out.sorted { $0.date < $1.date }
    }
}
