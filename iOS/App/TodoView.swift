import SwiftUI

struct TodoView: View {
    let trip: Trip
    @Environment(TripStore.self) private var store

    var body: some View {
        let all = trip.todos.flatMap(\.items), n = all.filter { store.done.contains($0.id) }.count
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("\(n) / \(all.count)").font(.jersey(44)).contentTransition(.numericText())
                            Text(store.s("件完成", "done")).foregroundStyle(Ink.mute)
                        }
                        ProgressView(value: Double(n), total: Double(max(1, all.count))).tint(Ink.ok)
                    }
                    .padding(.vertical, 6).accessibilityElement(children: .combine)
                    Toggle(isOn: Binding(get: { store.reminders }, set: { on in Task { await store.setReminders(on) } })) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.s("期限提醒", "Deadline reminders"))
                            Text(store.s("前一天晚上 8 點和當天早上 9 點通知", "8 PM the day before and 9 AM on the day")).font(.footnote).foregroundStyle(Ink.mute)
                        }
                    }
                    .tint(Ink.ok)
                    if store.remindersDenied, let url = URL(string: UIApplication.openSettingsURLString) {
                        Link(store.s("通知被關掉了，到「設定」打開", "Notifications are off. Turn them on in Settings"), destination: url).font(.footnote)
                    }
                }
                ForEach(trip.todos, id: \.title) { group in
                    Section(group.title) { ForEach(group.items) { row($0) } }
                }
                Text(store.s("打勾只會存在這支手機。", "Ticks stay on this phone only.")).font(.footnote).foregroundStyle(Ink.mute).listRowBackground(Color.clear)
            }
            .listRowBackgroundCard()
            .navigationTitle(store.s("出發前清單", "Before you go"))
            .sensoryFeedback(.success, trigger: store.done.count)
        }
    }

    private func row(_ t: Todo) -> some View {
        let on = store.done.contains(t.id)
        return Button { withAnimation(.snappy) { store.toggle(t.id) } } label: {
            HStack(alignment: .top, spacing: 13) {
                Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(on ? Ink.ok : Ink.mute)
                VStack(alignment: .leading, spacing: 3) {
                    Text(t.title).font(.body.weight(.semibold)).strikethrough(on).foregroundStyle(on ? Ink.mute : Ink.text)
                    Text(t.text).font(.subheadline).foregroundStyle(Ink.mute)
                }
                Spacer(minLength: 0)
                if let due = t.due { Text(due).font(.jersey(22)).foregroundStyle(on ? Ink.mute : Ink.red) }
            }
            .padding(.vertical, 4).contentShape(.rect)
        }
        .buttonStyle(.plain).accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }
}

extension View {
    func listRowBackgroundCard() -> some View { scrollContentBackground(.hidden).background(Ink.bg.ignoresSafeArea()) }
}
