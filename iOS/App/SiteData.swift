import Foundation
import JavaScriptCore

/// 網站是唯一的資料來源。app 內附一份網站檔案，連得上網時改用線上最新版。
struct SiteData {
    let book: Book
    let style: String

    static let files = ["index.html", "en.js", "arena.js", "skyline.js"]
    static var base: URL {
        #if DEBUG
        if let s = UserDefaults.standard.string(forKey: "siteBase"), let u = URL(string: s) { return u }
        #endif
        return URL(string: "https://james101511.github.io/Sixers/")!
    }
    enum Failure: Error { case missing(String), markers, script(String) }

    /// 只執行網站裡放資料的那一段，用獨立的 JSContext，碰不到檔案、網路或手機功能。
    static func parse(_ source: [String: String]) throws -> SiteData {
        guard let html = source["index.html"], let en = source["en.js"], let arena = source["arena.js"], let sky = source["skyline.js"]
        else { throw Failure.missing("site") }
        guard let url = Bundle.main.url(forResource: "bridge", withExtension: "js") else { throw Failure.missing("bridge.js") }
        guard let a = html.range(of: "const PLANS={"), let b = html.range(of: "const $=id", range: a.upperBound..<html.endIndex),
              let s = html.range(of: "<style>"), let e = html.range(of: "</style>", range: s.upperBound..<html.endIndex)
        else { throw Failure.markers }
        guard let js = JSContext() else { throw Failure.script("context") }
        var problem: String?
        js.exceptionHandler = { _, value in problem = problem ?? value?.toString() }
        let env = "var window=this,navigator={language:'zh'},location={search:''};"
        for part in [env, en, arena, sky, String(html[a.lowerBound..<b.lowerBound])] {
            js.evaluateScript(part)
            if let problem { throw Failure.script(problem) }
        }
        let json = js.evaluateScript(try String(contentsOf: url, encoding: .utf8))?.toString() ?? ""
        if let problem { throw Failure.script(problem) }
        let book = try JSONDecoder().decode(Book.self, from: Data(json.utf8))
        guard !book.zh.days.isEmpty, book.zh.days.count == book.en.days.count else { throw Failure.missing("days") }
        return SiteData(book: book, style: String(html[s.upperBound..<e.lowerBound]))
    }

    static func bundled() throws -> [String: String] {
        try Dictionary(uniqueKeysWithValues: files.map { name in
            guard let url = Bundle.main.url(forResource: name, withExtension: nil) else { throw Failure.missing(name) }
            return (name, try String(contentsOf: url, encoding: .utf8))
        })
    }

    private static var cache: URL {
        URL.applicationSupportDirectory.appending(path: "site.json")
    }
    private struct Saved: Codable { let shipped: String; let date: Date; let source: [String: String] }

    /// 上次下載的版本。app 更新過、內附的網站檔案也變了，就不用舊的。
    static func cached() -> (source: [String: String], date: Date)? {
        guard let data = try? Data(contentsOf: cache), let saved = try? JSONDecoder().decode(Saved.self, from: data),
              let shipped = try? bundled()["index.html"], saved.shipped == shipped else { return nil }
        return (saved.source, saved.date)
    }
    static func save(_ source: [String: String]) throws {
        try FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
        let saved = Saved(shipped: try bundled()["index.html"] ?? "", date: Date(), source: source)
        try JSONEncoder().encode(saved).write(to: cache, options: .atomic)
    }

    static func download() async throws -> [String: String] {
        try await withThrowingTaskGroup(of: (String, String).self) { group in
            for name in files {
                group.addTask {
                    let request = URLRequest(url: base.appending(path: name), cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
                    let (data, response) = try await URLSession.shared.data(for: request)
                    guard (response as? HTTPURLResponse)?.statusCode == 200, let text = String(data: data, encoding: .utf8)
                    else { throw Failure.missing(name) }
                    return (name, text)
                }
            }
            return try await group.reduce(into: [:]) { $0[$1.0] = $1.1 }
        }
    }
}
