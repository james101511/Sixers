import SwiftUI

/// 隊徽第一次連網時下載，之後存在手機裡，沒網路也看得到。
struct TeamLogo: View {
    let team: String
    let size: CGFloat
    @State private var image: UIImage?
    private static let codes = ["籃網": "bkn", "公牛": "chi", "黃蜂": "cha", "七六人": "phi", "湖人": "lal"]

    var body: some View {
        ZStack {
            Circle().fill(.white)
            if let image { Image(uiImage: image).resizable().scaledToFit().padding(size * 0.12) }
            else { Text((Self.codes[team] ?? "").uppercased()).font(.jersey(size * 0.4)).foregroundStyle(Color(white: 0.2)) }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
        .task(id: team) { image = await Self.load(team) }
    }

    private static func load(_ team: String) async -> UIImage? {
        guard let code = codes[team] else { return nil }
        let file = URL.applicationSupportDirectory.appending(path: "logo-\(code).png")
        if let data = try? Data(contentsOf: file), let image = UIImage(data: data) { return image }
        guard let url = URL(string: "https://a.espncdn.com/i/teamlogos/nba/500/\(code).png"),
              let (data, _) = try? await URLSession.shared.data(from: url), let image = UIImage(data: data) else { return nil }
        try? FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
        try? data.write(to: file, options: .atomic)
        return image
    }
}
