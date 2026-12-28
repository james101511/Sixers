import SwiftUI
import MapKit

enum MorePage: String, CaseIterable, Hashable { case map, stays, transit, weather, costs, notes }

struct MoreView: View {
    let trip: Trip
    @Environment(TripStore.self) private var store
    @State private var path: [MorePage] = {
        #if DEBUG
        if let p = UserDefaults.standard.string(forKey: "openPage").flatMap(MorePage.init) { return [p] }
        #endif
        return []
    }()

    var body: some View {
        @Bindable var store = store
        NavigationStack(path: $path) {
            List {
                Section {
                    ForEach(MorePage.allCases, id: \.self) { p in
                        NavigationLink(value: p) { Label { Text(name(p).0) } icon: { Image(systemName: name(p).1).frame(height: 24) }.padding(.vertical, 4) }
                    }
                }
                Section(store.s("設定", "Settings")) {
                    Picker(store.s("語言", "Language"), selection: $store.english) { Text("中文").tag(false); Text("English").tag(true) }
                    Picker(store.s("外觀", "Appearance"), selection: $store.appearance) {
                        Text(store.s("自動", "Auto")).tag(0); Text(store.s("淺色", "Light")).tag(1); Text(store.s("深色", "Dark")).tag(2)
                    }
                }
                Section {
                    Button { Task { await store.refresh() } } label: {
                        HStack { Text(store.s("更新行程資料", "Update trip data")); Spacer(); if store.sync == .loading { ProgressView() } }
                    }
                    .disabled(store.sync == .loading)
                } footer: { Text(status) }
            }
            .listRowBackgroundCard()
            .navigationTitle(store.s("更多", "More"))
            .navigationDestination(for: MorePage.self) { p in
                Group {
                    switch p {
                    case .map: RouteMap(trip: trip)
                    case .stays: StaysView(trip: trip)
                    case .transit: InfoView(sections: trip.transport)
                    case .weather: WeatherView(trip: trip)
                    case .costs: CostView(trip: trip)
                    case .notes: InfoView(sections: trip.notes)
                    }
                }
                .navigationTitle(name(p).0).navigationBarTitleDisplayMode(.inline)
            }
        }
    }

    private func name(_ p: MorePage) -> (String, String) {
        switch p {
        case .map: (store.s("路線地圖", "Route map"), "map")
        case .stays: (store.s("住宿", "Stays"), "bed.double")
        case .transit: (store.s("交通與地鐵", "Getting around"), "tram")
        case .weather: (store.s("天氣與穿著", "Weather"), "thermometer.snowflake")
        case .costs: (store.s("花費", "Costs"), "dollarsign.circle")
        case .notes: (store.s("注意事項", "Good to know"), "info.circle")
        }
    }

    private var status: String {
        let when = store.updated.map { $0.formatted(.dateTime.month().day().hour().minute().locale(Locale(identifier: store.english ? "en" : "zh-Hant"))) }
        if store.sync == .failed { return store.s("現在連不上網站，先用手機裡存的版本。", "Can't reach the site. Showing the copy saved on this phone.") }
        return when.map { store.s("跟網站同步，上次更新：\($0)", "Synced with the website. Last update: \($0)") } ?? store.s("使用 app 內附的版本。", "Using the copy that came with the app.")
    }
}

struct RouteMap: View {
    let trip: Trip
    @Environment(TripStore.self) private var store
    private static let spots: [String: CLLocationCoordinate2D] = ["chi": .init(latitude: 41.88, longitude: -87.63), "phi": .init(latitude: 39.95, longitude: -75.17), "was": .init(latitude: 38.9, longitude: -77.04)]

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Map(initialPosition: .region(MKCoordinateRegion(center: .init(latitude: 40.4, longitude: -81.2), span: .init(latitudeDelta: 11, longitudeDelta: 24)))) {
                    MapPolyline(coordinates: arc("chi", "phi")).stroke(Ink.fly, style: StrokeStyle(lineWidth: 2.5, dash: [5, 5]))
                    MapPolyline(coordinates: [Self.spots["phi"]!, Self.spots["was"]!]).stroke(Ink.train, lineWidth: 3)
                    ForEach(trip.stays, id: \.city) { s in
                        Annotation("", coordinate: Self.spots[s.city]!) {
                            Circle().fill(Ink.city(s.city)).stroke(.white, lineWidth: 3).frame(width: 20, height: 20)
                                .overlay(alignment: s.city == "phi" ? .bottom : .top) { label(s).fixedSize().offset(y: s.city == "phi" ? -26 : 26) }
                        }
                    }
                }
                .mapStyle(.standard(emphasis: .muted, pointsOfInterest: .excludingAll))
                .frame(height: 330).clipShape(.rect(cornerRadius: 18))
                ForEach(trip.legs, id: \.title) { l in
                    HStack(alignment: .top, spacing: 14) {
                        ModeIcon(mode: l.mode).font(.title3).foregroundStyle(l.mode == "train" ? Ink.train : Ink.fly).frame(width: 28)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(l.title).font(.headline)
                            Text(l.time).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.accent)
                            Text(l.text).font(.subheadline).foregroundStyle(Ink.mute)
                        }
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(Ink.text).padding(16).card()
                }
            }
            .padding(20)
        }
        .page()
    }

    private func label(_ s: Stay) -> some View {
        Text("\(s.name) \(String(s.dates.prefix { $0 != "｜" && $0 != "|" }).trimmingCharacters(in: .whitespaces))")
            .font(.caption.bold()).foregroundStyle(Ink.text).padding(.horizontal, 7).padding(.vertical, 3)
            .background(Ink.card.opacity(0.92), in: .capsule)
    }

    private func arc(_ a: String, _ b: String) -> [CLLocationCoordinate2D] {
        let p = Self.spots[a]!, q = Self.spots[b]!
        return (0...40).map { i in
            let t = Double(i) / 40
            return .init(latitude: p.latitude + (q.latitude - p.latitude) * t + sin(t * .pi) * 1.1, longitude: p.longitude + (q.longitude - p.longitude) * t)
        }
    }
}

struct StaysView: View {
    let trip: Trip
    @Environment(TripStore.self) private var store
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                ForEach(trip.stays, id: \.city) { s in
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(s.name).font(.title2.bold())
                            Text(s.dates).font(.subheadline.weight(.semibold)).opacity(0.9)
                            Skyline(svg: store.site?.book.skylines[s.city] ?? "", city: s.city).padding(.horizontal, -18)
                        }
                        .foregroundStyle(.white).padding(.horizontal, 18).padding(.top, 16).background(Ink.city(s.city).gradient)
                        Text(s.text).font(.body).foregroundStyle(Ink.text).lineSpacing(4).padding(18)
                    }
                    .background(Ink.card).clipShape(.rect(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Ink.line))
                }
            }
            .padding(20)
        }
        .page()
    }
}

struct InfoView: View {
    let sections: [InfoSection]
    var body: some View {
        List {
            ForEach(sections, id: \.title) { s in
                Section(s.title) {
                    ForEach(s.fares, id: \.city) { f in
                        HStack(alignment: .top, spacing: 14) {
                            Text(f.price).font(.jersey(28)).foregroundStyle(.white).padding(.horizontal, 10).padding(.vertical, 5)
                                .background(Ink.city(f.city), in: .rect(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 3) { Text(f.name).font(.headline); Text(f.note).font(.subheadline).foregroundStyle(Ink.mute) }
                        }
                        .padding(.vertical, 4)
                    }
                    ForEach(Array(s.items.enumerated()), id: \.offset) { _, i in
                        VStack(alignment: .leading, spacing: 4) {
                            if !i.lead.isEmpty { Text(i.lead).font(.headline) }
                            Text(i.text).font(.subheadline).foregroundStyle(Ink.mute).lineSpacing(3)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .listRowBackgroundCard()
    }
}

struct WeatherView: View {
    let trip: Trip
    @Environment(TripStore.self) private var store
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ForEach(trip.weather, id: \.city) { w in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(w.name).font(.headline)
                        if let lo = w.low, let hi = w.high { Text("\(lo)° / \(hi)°".replacingOccurrences(of: "-", with: "−")).font(.jersey(56)) }
                        Text(w.text).font(.subheadline).opacity(0.88)
                    }
                    .foregroundStyle(.white).padding(18).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Ink.city(w.city).gradient, in: .rect(cornerRadius: 18))
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(store.s("穿著建議", "What to pack")).font(.headline)
                    Text(trip.wear).foregroundStyle(Ink.mute)
                }
                .foregroundStyle(Ink.text).padding(18).frame(maxWidth: .infinity, alignment: .leading).card()
                Text(store.s("這是往年大概的溫度，不是即時預報。", "Typical temperatures for the season, not a live forecast.")).font(.footnote).foregroundStyle(Ink.mute)
            }
            .padding(20)
        }
        .page()
    }
}

struct CostView: View {
    let trip: Trip
    @Environment(TripStore.self) private var store
    private var currencies: [String] { trip.costs.map(\.currency).uniqued() }
    private var categories: [String] { trip.costs.map(\.category).uniqued() }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.s("每人合計", "Total per person")).font(.subheadline).opacity(0.8)
                    ForEach(currencies, id: \.self) { c in Text(money(c, sum(c, nil))).font(.jersey(46)) }
                }
                .foregroundStyle(.white).padding(.vertical, 8).accessibilityElement(children: .combine)
            }
            .listRowBackground(Ink.court)
            ForEach(categories, id: \.self) { cat in
                Section {
                    ForEach(trip.costs.filter { $0.category == cat }, id: \.title) { row($0) }
                } header: {
                    HStack { Text(cat); Spacer(); Text(currencies.filter { sum($0, cat) > 0 }.map { money($0, sum($0, cat)) }.joined(separator: " + ")) }
                }
            }
            Text(store.s("金額為每人，台幣為實際刷卡金額，含國外交易手續費；美金項目扣款後再換算成台幣。", "Amounts are per person. NT$ figures are the actual card charges including foreign transaction fees; US$ items are converted once charged."))
                .font(.footnote).foregroundStyle(Ink.mute).listRowBackground(Color.clear)
        }
        .listRowBackgroundCard()
    }

    private func row(_ c: Cost) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text(c.title).font(.headline)
                Spacer(minLength: 8)
                Text(money(c.currency, c.amount)).font(.jersey(24)).fixedSize()
            }
            Text(c.detail).font(.subheadline).foregroundStyle(Ink.mute)
            HStack {
                Text(c.status).font(.caption.bold()).foregroundStyle(c.state == "paid" ? Ink.ok : c.state == "due" ? Ink.warn : Ink.mute)
                Spacer()
                if let link = c.link, let url = URL(string: link) { Link(store.s("Airbnb 房源", "Airbnb listing"), destination: url).font(.footnote.weight(.semibold)) }
            }
        }
        .padding(.vertical, 4)
    }
    private func sum(_ currency: String, _ category: String?) -> Double {
        trip.costs.filter { $0.currency == currency && (category == nil || $0.category == category) }.reduce(0) { $0 + $1.amount }
    }
    private func money(_ c: String, _ v: Double) -> String {
        c + v.formatted(.number.precision(.fractionLength(c == "NT$" ? 0 : 2)).locale(Locale(identifier: "en_US")))
    }
}

extension Array where Element: Hashable {
    func uniqued() -> [Element] { var seen = Set<Element>(); return filter { seen.insert($0).inserted } }
}
