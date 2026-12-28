import SwiftUI

/// 顏色沿用網站的設計系統：深海軍藍為主，三座城市各一色，紅色只標座位和期限。
struct RGB {
    let r, g, b: Double
    init(_ hex: String) {
        let v = UInt32(hex.trimmingCharacters(in: ["#"]), radix: 16) ?? 0
        r = Double(v >> 16 & 255) / 255; g = Double(v >> 8 & 255) / 255; b = Double(v & 255) / 255
    }
    private init(_ r: Double, _ g: Double, _ b: Double) { self.r = r; self.g = g; self.b = b }
    /// 和 CSS 的 color-mix(in srgb, self k, other) 一樣。
    func mix(_ k: Double, _ o: RGB) -> RGB { RGB(r * k + o.r * (1 - k), g * k + o.g * (1 - k), b * k + o.b * (1 - k)) }
    var color: Color { Color(.sRGB, red: r, green: g, blue: b) }
}

enum Ink {
    static func pair(_ light: String, _ dark: String) -> Color {
        Color(uiColor: UIColor { UIColor($0.userInterfaceStyle == .dark ? RGB(dark).color : RGB(light).color) })
    }
    static let bg = pair("f6f5f2", "0c0f14"), card = pair("ffffff", "151a21"), text = pair("161b26", "eceff4")
    static let mute = pair("5d6472", "98a1b0"), line = pair("e6e4df", "262d38"), soft = pair("eeece8", "1f2630")
    static let court = pair("12284f", "0b1a36"), court2 = pair("1d3c70", "142c57")
    static let accent = pair("2a5592", "93b7ec"), red = pair("b0303f", "ef8a94"), ok = pair("2f7355", "7cc7a2"), warn = pair("8f5a1e", "e0ab6f")
    static let fly = pair("2a5592", "93b7ec"), train = pair("2c675b", "7fbfae")

    static func cityRGB(_ c: String, dark: Bool) -> RGB {
        switch c {
        case "chi": RGB(dark ? "7d2433" : "8c2a3a")
        case "phi": RGB(dark ? "234a82" : "2a5592")
        default: RGB(dark ? "255a50" : "2c675b")
        }
    }
    static func city(_ c: String) -> Color {
        Color(uiColor: UIColor { UIColor(cityRGB(c, dark: $0.userInterfaceStyle == .dark).color) })
    }
}

extension Font {
    /// 數字、代碼和標題用的窄體字，像球衣號碼。
    static func jersey(_ size: CGFloat) -> Font { .system(size: size, weight: .bold).width(.compressed) }
}

extension View {
    func card() -> some View {
        background(Ink.card, in: .rect(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Ink.line, lineWidth: 1))
    }
    func page() -> some View { background(Ink.bg.ignoresSafeArea()) }
}

struct Heading: View {
    let text: String
    var body: some View {
        Text(text).font(.title2.bold()).foregroundStyle(Ink.text)
            .frame(maxWidth: .infinity, alignment: .leading).accessibilityAddTraits(.isHeader)
    }
}

/// 票券中間的撕線，兩側各有一個缺口。
struct Tear: View {
    var body: some View {
        Line().stroke(Ink.line, style: StrokeStyle(lineWidth: 1.5, dash: [5, 5])).frame(height: 1.5).padding(.horizontal, 18)
            .frame(height: 20)
            .overlay(alignment: .leading) { notch.offset(x: -10) }
            .overlay(alignment: .trailing) { notch.offset(x: 10) }
    }
    private var notch: some View { Circle().fill(Ink.bg).overlay(Circle().strokeBorder(Ink.line, lineWidth: 1)).frame(width: 20, height: 20) }
    private struct Line: Shape { func path(in r: CGRect) -> Path { Path { $0.move(to: .init(x: 0, y: r.midY)); $0.addLine(to: .init(x: r.maxX, y: r.midY)) } } }
}

struct ModeIcon: View {
    let mode: String
    var body: some View { Image(systemName: mode == "train" ? "tram.fill" : "airplane").accessibilityHidden(true) }
}
