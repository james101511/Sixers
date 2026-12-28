import SwiftUI

/// 網站 skyline.js 產生的 SVG，直接畫成原生向量圖。
struct Skyline: View {
    let svg: String
    let city: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let shapes = SVG.shapes(svg)
        let dark = scheme == .dark
        Canvas { ctx, size in
            let k = size.width / 400
            ctx.scaleBy(x: k, y: k)
            for s in shapes { draw(s, in: ctx, Ink.cityRGB(city, dark: dark), hi: RGB(dark ? "c9d2e2" : "ffffff")) }
        }
        .aspectRatio(400 / 150, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func draw(_ s: SVG.Shape, in ctx: GraphicsContext, _ c: RGB, hi: RGB) {
        let night = RGB("0a1020"), cls = s.classes
        func fill(_ rgb: RGB) { ctx.fill(s.path, with: .color(rgb.color)) }
        if cls.contains("a") { fill(c.mix(0.90, hi)) }
        else if cls.contains("b") { fill(c.mix(s.front ? 0.46 : 0.66, hi)) }
        else if cls.contains("c") { fill(c.mix(s.front ? 0.60 : 0.82, hi)) }
        else if cls.contains("d") { fill(c.mix(0.62, night)) }
        else if cls.contains("h") { fill(c.mix(s.front ? 0.14 : 0.34, hi)) }
        else if cls.contains("g") { fill(RGB("ffe3a8")) }
        else if cls.contains("k3") { fill(c.mix(0.74, night)) }
        else {
            let light = cls.contains("w"), win = cls.contains("win")
            var width = light ? 0.7 : cls.contains("k2") ? 0.8 : win ? 1.2 : 0.45
            if cls.contains("x") { width = 1.1 }
            if cls.contains("t") { width = 1.3 }
            if cls.contains("t2") { width = 0.4 }
            let color = (light ? c.mix(0.40, hi) : c.mix(0.84, night)).color.opacity(win ? 0.62 : 1)
            ctx.stroke(s.path, with: .color(color), style: StrokeStyle(lineWidth: width, dash: win ? [1.5, 1.1] : []))
        }
    }
}

/// 只支援天際線用到的 SVG：path、rect、circle 和一層 g。
enum SVG {
    struct Shape { let path: Path; let classes: Set<String>; let front: Bool }
    private static var cache: [Int: [Shape]] = [:]

    @MainActor static func shapes(_ svg: String) -> [Shape] {
        if let hit = cache[svg.hashValue] { return hit }
        var out: [Shape] = [], front = false
        for tag in svg.matches(of: /<(\/?)([a-z]+)([^>]*)>/) {
            let name = String(tag.2)
            var at: [String: String] = [:]
            for m in tag.3.matches(of: /([\w-]+)="([^"]*)"/) { at[String(m.1)] = String(m.2) }
            func n(_ k: String) -> CGFloat { CGFloat(Double(at[k] ?? "") ?? 0) }
            let classes = Set((at["class"] ?? "").split(separator: " ").map(String.init))
            switch name {
            case "g": front = tag.1.isEmpty && classes.contains("fg")
            case "path": out.append(Shape(path: path(at["d"] ?? ""), classes: classes, front: front))
            case "circle": out.append(Shape(path: Path(ellipseIn: CGRect(x: n("cx") - n("r"), y: n("cy") - n("r"), width: n("r") * 2, height: n("r") * 2)), classes: classes, front: front))
            case "rect": out.append(Shape(path: Path(roundedRect: CGRect(x: n("x"), y: n("y"), width: n("width"), height: n("height")), cornerRadius: n("rx")), classes: classes, front: front))
            default: break
            }
        }
        cache[svg.hashValue] = out
        return out
    }

    static func path(_ d: String) -> Path {
        var p = Path(), at = CGPoint.zero, start = CGPoint.zero, ctrl: CGPoint?
        for part in d.matches(of: /([a-zA-Z])([^a-zA-Z]*)/) {
            let letter = part.1.first!, rel = letter.isLowercase, op = letter.lowercased()
            let v = part.2.matches(of: /-?(?:\d+\.?\d*|\.\d+)/).map { CGFloat(Double($0.0)!) }
            var i = 0, first = true
            func pt(_ k: Int) -> CGPoint { CGPoint(x: v[i + k] + (rel ? at.x : 0), y: v[i + k + 1] + (rel ? at.y : 0)) }
            if op == "z" { p.closeSubpath(); at = start; ctrl = nil; continue }
            let step = ["m": 2, "l": 2, "h": 1, "v": 1, "q": 4, "t": 2, "c": 6, "a": 7][op] ?? 0
            guard step > 0 else { continue }
            while i + step <= v.count {
                var next = at, newCtrl: CGPoint?
                switch op {
                case "m": next = pt(0); if first { p.move(to: next); start = next } else { p.addLine(to: next) }
                case "l": next = pt(0); p.addLine(to: next)
                case "h": next.x = v[i] + (rel ? at.x : 0); p.addLine(to: next)
                case "v": next.y = v[i] + (rel ? at.y : 0); p.addLine(to: next)
                case "q": let c = pt(0); next = pt(2); p.addQuadCurve(to: next, control: c); newCtrl = c
                case "t": let c = ctrl.map { CGPoint(x: 2 * at.x - $0.x, y: 2 * at.y - $0.y) } ?? at; next = pt(0); p.addQuadCurve(to: next, control: c); newCtrl = c
                case "c": next = pt(4); p.addCurve(to: next, control1: pt(0), control2: pt(2))
                default: next = pt(5); arc(&p, at, next, v[i], v[i + 1], large: v[i + 3] != 0, sweep: v[i + 4] != 0)
                }
                at = next; ctrl = newCtrl; first = false; i += step
            }
        }
        return p
    }

    /// SVG 橢圓弧（不旋轉）換算成圓心和角度。
    private static func arc(_ p: inout Path, _ a: CGPoint, _ b: CGPoint, _ rx0: CGFloat, _ ry0: CGFloat, large: Bool, sweep: Bool) {
        guard rx0 > 0, ry0 > 0, a != b else { p.addLine(to: b); return }
        let dx = (a.x - b.x) / 2, dy = (a.y - b.y) / 2
        let grow = max(1, sqrt(dx * dx / (rx0 * rx0) + dy * dy / (ry0 * ry0))), rx = rx0 * grow, ry = ry0 * grow
        let den = rx * rx * dy * dy + ry * ry * dx * dx
        let k = (large == sweep ? -1 : 1) * sqrt(max(0, (rx * rx * ry * ry - den) / den))
        let ox = k * rx * dy / ry, oy = -k * ry * dx / rx
        let c = CGPoint(x: ox + (a.x + b.x) / 2, y: oy + (a.y + b.y) / 2)
        let t0 = atan2((dy - oy) / ry, (dx - ox) / rx)
        var dt = atan2((-dy - oy) / ry, (-dx - ox) / rx) - t0
        if sweep, dt < 0 { dt += 2 * .pi } else if !sweep, dt > 0 { dt -= 2 * .pi }
        let steps = max(4, Int(abs(dt) * 12))
        for i in 1...steps { let t = t0 + dt * CGFloat(i) / CGFloat(steps); p.addLine(to: CGPoint(x: c.x + rx * cos(t), y: c.y + ry * sin(t))) }
    }
}
