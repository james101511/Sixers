import SwiftUI

struct HomeView: View {
    let trip: Trip
    @Environment(TripStore.self) private var store

    var body: some View {
        TimelineView(.everyMinute) { _ in
            let now = Clock.now
            ScrollView {
                VStack(spacing: 0) {
                    hero(now)
                    VStack(spacing: 28) {
                        nextUp(now)
                        deadlines(now)
                        games(now)
                    }
                    .padding(.horizontal, 20).padding(.vertical, 28)
                }
            }
            .page()
            .toolbarBackground(.visible, for: .tabBar)
            .refreshable { await store.refresh() }
        }
    }

    // MARK: 球場主視覺

    private func hero(_ now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            let c = count(now)
            HStack(alignment: .lastTextBaseline, spacing: 10) {
                Text(c.0).font(.jersey(124)).contentTransition(.numericText())
                Text(c.1).font(.headline)
            }
            .accessibilityElement(children: .combine)
            Text(trip.title).font(.system(size: store.english ? 38 : 40, weight: .heavy)).lineSpacing(-2)
                .fixedSize(horizontal: false, vertical: true)
            Text("2/25 – 3/8, 2027").font(.jersey(24)).opacity(0.85).padding(.top, 8)
            Text(trip.intro).font(.callout).opacity(0.8).padding(.top, 8).fixedSize(horizontal: false, vertical: true)
            route.padding(.top, 28)
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 30)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.white)
        .background(alignment: .topTrailing) { court }
        .background { LinearGradient(colors: [Ink.court2, Ink.court], startPoint: .topTrailing, endPoint: .bottomLeading).padding(.top, -600) }
    }

    private var court: some View {
        ZStack {
            Path { p in
                p.move(to: .init(x: -260, y: 62)); p.addLine(to: .init(x: 400, y: 62))
                p.addEllipse(in: .init(x: -40, y: -40, width: 204, height: 204))
            }
            .stroke(.white.opacity(0.14), lineWidth: 2)
            TeamLogo(team: "七六人", size: 116)
        }
        .frame(width: 124, height: 124).padding(.top, 14).padding(.trailing, 22)
    }

    private var route: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(trip.route.enumerated()), id: \.offset) { _, step in
                if let city = step.city {
                    VStack(spacing: 3) {
                        VStack(spacing: -2) {
                            Text("\(step.nights ?? 0)").font(.jersey(30))
                            Text(store.s("晚", step.nights == 1 ? "night" : "nights")).font(.caption2.bold())
                        }
                        .frame(width: 62, height: 62)
                        .background(Ink.city(city), in: .circle)
                        .overlay(Circle().strokeBorder(.white.opacity(0.35)))
                        .padding(.bottom, 5)
                        Text(step.name ?? "").font(.subheadline.bold())
                        Text(step.label).font(.caption).opacity(0.75)
                    }
                    .fixedSize()
                    .accessibilityElement(children: .combine)
                } else {
                    VStack(spacing: 6) {
                        ModeIcon(mode: step.mode ?? "fly").font(.footnote)
                        Text(step.label).font(.caption2).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .opacity(0.8).padding(.top, 14).frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func count(_ now: Date) -> (String, String) {
        let start = Calendar.current.date(from: DateComponents(year: 2027, month: 2, day: 25))!
        let d = Clock.daysUntil(start, from: now)
        if d > 0 { return ("\(d)", store.s("天後出發", d == 1 ? "day to go" : "days to go")) }
        if d > -12 { return ("\(1 - d)", store.s("／12 天，旅途中", "of 12 days")) }
        return ("12", store.s("天，完賽", "days, done"))
    }

    // MARK: 下一件事

    @ViewBuilder private func nextUp(_ now: Date) -> some View {
        if let m = trip.moments.first(where: { $0.date > now }), let day = trip.days.first(where: { $0.n == m.day }) {
            VStack(spacing: 12) {
                Heading(text: store.s("接下來", "Next up"))
                Button { store.open(day: m.day) } label: {
                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(m.clock).font(.jersey(38)).foregroundStyle(Ink.text)
                            Text(m.index < 0 ? store.s("2/25 台北", "2/25 Taipei") : "\(day.date) \(day.weekday)").font(.caption).foregroundStyle(Ink.mute)
                        }
                        .fixedSize()
                        VStack(alignment: .leading, spacing: 5) {
                            Text(m.title).font(.headline).foregroundStyle(Ink.text)
                            Text(away(m.date, now)).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.accent)
                        }
                        .multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 5)
                        Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(Ink.mute).padding(.top, 9)
                    }
                    .padding(18).card()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func away(_ date: Date, _ now: Date) -> String {
        let minutes = max(1, Int(date.timeIntervalSince(now) / 60)), h = minutes / 60
        if minutes < 60 { return store.s("\(minutes) 分鐘後", "in \(minutes) min") }
        if h < 24 { return store.s("\(h) 小時 \(minutes % 60) 分後", "in \(h) h \(minutes % 60) min") }
        return store.s("\(h / 24) 天後", h < 48 ? "in 1 day" : "in \(h / 24) days")
    }

    // MARK: 快到期的待辦

    @ViewBuilder private func deadlines(_ now: Date) -> some View {
        let open = trip.todos.flatMap(\.items).filter { !store.done.contains($0.id) && $0.due != nil }
            .compactMap { t in Clock.date(t.due!, "23:59", Clock.taipei).map { (t, $0) } }
            .filter { $0.1 > now }.sorted { $0.1 < $1.1 }.prefix(3)
        if !open.isEmpty {
            VStack(spacing: 12) {
                Heading(text: store.s("快到的期限", "Coming deadlines"))
                VStack(spacing: 0) {
                    ForEach(Array(open.enumerated()), id: \.element.0.id) { i, pair in
                        if i > 0 { Divider().overlay(Ink.line) }
                        Button { store.tab = .todo } label: {
                            HStack(spacing: 14) {
                                Text(pair.0.due ?? "").font(.jersey(24)).foregroundStyle(Ink.red).frame(width: 46, alignment: .leading)
                                Text(pair.0.title).font(.body).foregroundStyle(Ink.text).multilineTextAlignment(.leading)
                                Spacer(minLength: 4)
                                Text(store.s("剩 \(Clock.daysUntil(pair.1, from: now)) 天", "\(Clock.daysUntil(pair.1, from: now)) days")).font(.footnote).foregroundStyle(Ink.mute)
                            }
                            .frame(minHeight: 52).contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18).padding(.vertical, 4).card()
            }
        }
    }

    // MARK: 三場比賽

    private func games(_ now: Date) -> some View {
        VStack(spacing: 12) {
            Heading(text: store.s("三場比賽", "Three games"))
            ForEach(trip.games) { g in
                Button { store.showPasses = false; store.tab = .tickets } label: {
                    HStack(spacing: 14) {
                        HStack(spacing: -10) { TeamLogo(team: g.awayKey, size: 44); TeamLogo(team: g.homeKey, size: 44) }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(g.away) @ \(g.home)").font(.headline)
                            Text("\(g.weekday)　\(store.s("區", "Sec")) \(g.section)　\(store.s("排", "Row")) \(g.row)").font(.footnote).opacity(0.8)
                        }
                        Spacer(minLength: 0)
                        Text(g.date).font(.jersey(32))
                    }
                    .foregroundStyle(.white).padding(16)
                    .background(GameFace(game: g), in: .rect(cornerRadius: 18))
                }
                .buttonStyle(.plain).accessibilityElement(children: .combine)
            }
        }
    }
}

/// 左客隊、右主隊的漸層。
struct GameFace: ShapeStyle {
    let game: Game
    func resolve(in environment: EnvironmentValues) -> LinearGradient {
        let night = RGB("141c2e")
        return LinearGradient(colors: [RGB(game.awayColor).mix(0.48, night).color, RGB(game.homeColor).mix(0.56, night).color], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
