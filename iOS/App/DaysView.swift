import SwiftUI

struct DaysView: View {
    let trip: Trip
    @Environment(TripStore.self) private var store

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            chips
            TabView(selection: $store.day) {
                ForEach(trip.days) { DayPage(day: $0, svg: store.site?.book.skylines[$0.city] ?? "", current: current).tag($0.n) }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(.container, edges: .bottom)
        }
        .page()
        .toolbarBackground(.visible, for: .tabBar)
        .sensoryFeedback(.selection, trigger: store.day)
    }

    private var current: Moment? {
        let now = Clock.now
        guard trip.moments.contains(where: { $0.date > now }) else { return nil }
        return trip.moments.last { $0.date <= now }
    }

    private var chips: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(trip.days) { d in
                        let on = d.n == store.day
                        Button { withAnimation(.snappy) { store.day = d.n } } label: {
                            VStack(spacing: 1) {
                                Text(d.date).font(.jersey(22))
                                HStack(spacing: 3) {
                                    if d.game { Image(systemName: "basketball.fill").font(.system(size: 10)).foregroundStyle(on ? .white : Color(red: 0.75, green: 0.41, blue: 0.23)) }
                                    Text(d.weekday).font(.caption2.weight(.semibold)).opacity(0.85)
                                }
                            }
                            .foregroundStyle(on ? .white : Ink.text)
                            .frame(width: 58, height: 54)
                            .background(on ? Ink.city(d.city) : Ink.card, in: .rect(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(on ? .clear : Ink.line))
                        }
                        .buttonStyle(.plain).id(d.n)
                        .accessibilityLabel("\(d.date) \(d.weekday) \(d.cityName)").accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 10)
            }
            .scrollIndicators(.hidden)
            .onChange(of: store.day, initial: true) { _, n in withAnimation(.snappy) { proxy.scrollTo(n, anchor: .center) } }
        }
    }
}

struct DayPage: View {
    let day: Day
    let svg: String
    let current: Moment?
    @Environment(TripStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(day.items.enumerated()), id: \.offset) { i, item in row(item, now: current?.day == day.n && current?.index == i, last: i == day.items.count - 1) }
                    Divider().overlay(Ink.line).padding(.vertical, 6)
                    Label(day.stay, systemImage: "bed.double").font(.subheadline).foregroundStyle(Ink.mute).padding(.vertical, 8)
                }
                .padding(18)
            }
            .background(Ink.card).clipShape(.rect(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Ink.line))
            .padding(.horizontal, 16).padding(.top, 4).padding(.bottom, 110)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(day.date).font(.jersey(54))
                Text(day.weekday); Spacer(); Text(day.cityName)
            }
            .font(.subheadline.bold())
            Text(day.title).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
            Text(day.summary).font(.subheadline).opacity(0.85).padding(.top, 4).fixedSize(horizontal: false, vertical: true)
            Skyline(svg: svg, city: day.city).padding(.horizontal, -20).padding(.top, 14)
        }
        .foregroundStyle(.white).padding(.horizontal, 20).padding(.top, 14)
        .background(Ink.city(day.city).gradient)
    }

    private func row(_ item: Item, now: Bool, last: Bool) -> some View {
        let game = item.game ? store.trip?.games.first { $0.date == day.date } : nil
        return HStack(alignment: .top, spacing: 14) {
            Text(item.time.replacingOccurrences(of: " ", with: "\n")).font(.jersey(22)).foregroundStyle(item.friend ? Ink.mute : Ink.text).frame(width: 46, alignment: .leading)
            VStack(alignment: .leading, spacing: 5) {
                if now { Text(store.s("現在", "Now")).font(.caption.bold()).foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 3).background(Ink.city(day.city), in: .capsule) }
                if let game { HStack(spacing: -8) { TeamLogo(team: game.awayKey, size: 40); TeamLogo(team: game.homeKey, size: 40) } }
                Text(item.title).font(.headline).fixedSize(horizontal: false, vertical: true)
                Text(item.text).font(.subheadline).opacity(item.game ? 0.88 : 1).foregroundStyle(item.game ? .white : Ink.mute).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                if let url = Places.map(for: item.key) {
                    Link(destination: url) { Label(store.s("在地圖打開", "Open in Maps"), systemImage: "mappin.and.ellipse").font(.subheadline.weight(.semibold)).frame(minHeight: 36) }
                        .foregroundStyle(item.game ? .white : Ink.accent)
                }
            }
            .foregroundStyle(item.game ? .white : item.friend ? Ink.mute : Ink.text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(item.game ? 14 : 0)
            .background(item.game ? Ink.city(day.city) : .clear, in: .rect(cornerRadius: 14))
        }
        .padding(.bottom, last ? 8 : 20)
    }
}
