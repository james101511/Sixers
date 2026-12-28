import SwiftUI
import WebKit

/// 球場座位圖沿用網站的 SVG 和樣式。頁面不能執行 JavaScript，也不能點。
struct SeatMap: View {
    let svg, style, label: String
    @Environment(\.colorScheme) private var scheme
    @State private var width: CGFloat = 0

    var body: some View {
        Page(html: html).frame(height: height).allowsHitTesting(false)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .accessibilityElement().accessibilityLabel(label).accessibilityAddTraits(.isImage)
    }

    private var height: CGFloat {
        var total: CGFloat = 4, count = 0
        for m in svg.matches(of: /viewBox="[-\d.]+ [-\d.]+ ([\d.]+) ([\d.]+)"/) {
            guard let w = Double(m.1), let h = Double(m.2) else { continue }
            total += width * CGFloat(h / w) + (count > 0 ? 20 : 0)
            count += 1
        }
        return total
    }
    private var html: String {
        """
        <!doctype html><html data-theme="\(scheme == .dark ? "dark" : "light")"><head><meta name="viewport" content="width=device-width,initial-scale=1"><style>\(style)</style>
        <style>html,body{background:transparent!important;overflow:hidden}body{padding:0 8px!important}.seat{margin:0!important}</style></head><body><div class="seat">\(svg)</div></body></html>
        """
    }

    private struct Page: UIViewRepresentable {
        let html: String
        final class Memory { var html = "" }
        func makeCoordinator() -> Memory { Memory() }
        func makeUIView(context: Context) -> WKWebView {
            let config = WKWebViewConfiguration()
            config.defaultWebpagePreferences.allowsContentJavaScript = false
            let view = WKWebView(frame: .zero, configuration: config)
            view.isOpaque = false
            view.backgroundColor = .clear
            view.scrollView.isScrollEnabled = false
            view.scrollView.contentInsetAdjustmentBehavior = .never
            return view
        }
        func updateUIView(_ view: WKWebView, context: Context) {
            guard context.coordinator.html != html else { return }
            context.coordinator.html = html
            view.loadHTMLString(html, baseURL: nil)
        }
    }
}
