import SwiftUI

struct TicketsView: View {
    let trip: Trip
    @Environment(TripStore.self) private var store

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Picker("", selection: $store.showPasses) {
                        Text(store.s("球票", "Games")).tag(false)
                        Text(store.s("機票與火車", "Flights & train")).tag(true)
                    }
                    .pickerStyle(.segmented)
                    if store.showPasses { ForEach(trip.passes) { PassCard(pass: $0) } }
                    else { ForEach(trip.games) { TicketCard(game: $0) } }
                }
                .padding(.horizontal, 16).padding(.bottom, 28)
            }
            .page()
            .navigationTitle(store.s("票券", "Tickets"))
        }
    }
}

struct TicketCard: View {
    let game: Game
    @Environment(TripStore.self) private var store

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 18) {
                HStack { Text(game.date); Spacer(); Text(game.weekday) }.font(.jersey(24)).opacity(0.9)
                HStack(alignment: .bottom) {
                    team(game.awayKey, game.away, store.s("客隊", "Away"), .leading)
                    Spacer()
                    team(game.homeKey, game.home, store.s("主隊", "Home"), .trailing)
                }
            }
            .foregroundStyle(.white).padding(20).background(GameFace(game: game))
            Tear()
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(game.tip).font(.headline)
                    Text(game.venue).font(.subheadline).foregroundStyle(Ink.mute)
                }
                HStack(alignment: .top, spacing: 0) {
                    spot(store.s("區", "Section"), game.section)
                    spot(store.s("排", "Row"), game.row)
                    if let seat = game.seat { spot(store.s("座位", "Seats"), seat) }
                    spot(store.s("每人", "Each"), game.price)
                }
                HStack(spacing: 8) {
                    tag(store.s("已購票", "Booked"), Ink.ok)
                    tag(game.tag, Ink.mute)
                }
                SeatMap(svg: game.svg, style: store.site?.style ?? "", label: game.caption)
                Text(game.caption).font(.footnote).foregroundStyle(Ink.mute).lineSpacing(3)
            }
            .foregroundStyle(Ink.text).padding(.horizontal, 20).padding(.top, 6).padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Ink.card).clipShape(.rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Ink.line))
    }

    private func team(_ key: String, _ name: String, _ side: String, _ align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 4) {
            TeamLogo(team: key, size: 58)
            Text(side).font(.caption).opacity(0.75).padding(.top, 4)
            Text(name).font(.title.bold()).lineLimit(1).minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .combine)
    }
    private func spot(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(.caption).foregroundStyle(Ink.mute)
            Text(value).font(.jersey(32)).lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading).accessibilityElement(children: .combine)
    }
    private func tag(_ text: String, _ color: Color) -> some View {
        Text(text).font(.caption.bold()).foregroundStyle(color).padding(.horizontal, 10).padding(.vertical, 5).background(color.opacity(0.13), in: .capsule)
    }
}

struct PassCard: View {
    let pass: Pass
    var body: some View {
        VStack(spacing: 0) {
            HStack { Text(pass.kind); Spacer(); Text(pass.carrier) }
                .font(.subheadline.bold()).foregroundStyle(.white).padding(.horizontal, 20).padding(.vertical, 13)
                .background(RGB(pass.color).color)
            HStack(alignment: .center) {
                end(pass.from, .leading)
                VStack(spacing: 5) {
                    HStack(spacing: 6) { dash; ModeIcon(mode: pass.mode).foregroundStyle(pass.mode == "train" ? Ink.train : Ink.fly); dash }
                    Text(pass.duration).font(.footnote.weight(.semibold)).foregroundStyle(Ink.mute)
                }
                end(pass.to, .trailing)
            }
            .padding(.horizontal, 20).padding(.top, 16)
            Tear()
            HStack { when(pass.from, .leading); Spacer(); when(pass.to, .trailing) }.padding(.horizontal, 20).padding(.top, 2)
            if !pass.note.isEmpty {
                Text(pass.note).font(.footnote).foregroundStyle(Ink.mute).lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 20).padding(.top, 12)
            }
        }
        .padding(.bottom, 18).foregroundStyle(Ink.text)
        .background(Ink.card).clipShape(.rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Ink.line))
    }
    private var dash: some View { Rectangle().fill(Ink.line).frame(height: 2).frame(minWidth: 12) }
    private func end(_ s: Stop, _ a: HorizontalAlignment) -> some View {
        VStack(alignment: a, spacing: 0) {
            Text(s.code).font(.jersey(50))
            Text(s.place).font(.footnote).foregroundStyle(Ink.mute)
        }
        .fixedSize().accessibilityElement(children: .combine)
    }
    private func when(_ s: Stop, _ a: HorizontalAlignment) -> some View {
        VStack(alignment: a, spacing: 0) {
            Text(s.time).font(.jersey(32))
            Text("\(s.date) \(s.weekday)").font(.footnote).foregroundStyle(Ink.mute)
        }
        .accessibilityElement(children: .combine)
    }
}
