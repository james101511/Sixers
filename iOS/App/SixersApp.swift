import SwiftUI

@main
struct SixersApp: App {
    @State private var store = TripStore()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            Group {
                if let trip = store.trip { Root(trip: trip) }
                else { ContentUnavailableView("讀不到行程", systemImage: "exclamationmark.triangle", description: Text("請連上網路後重新打開。")) }
            }
            .environment(store)
            .preferredColorScheme(store.scheme)
            .environment(\.locale, Locale(identifier: store.english ? "en" : "zh-Hant"))
            .onChange(of: phase, initial: true) { _, now in if now == .active { Task { await store.refresh() } } }
        }
    }
}

struct Root: View {
    let trip: Trip
    @Environment(TripStore.self) private var store
    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.tab) {
            Tab(store.s("總覽", "Overview"), systemImage: "sportscourt", value: AppTab.home) { HomeView(trip: trip) }
            Tab(store.s("行程", "Itinerary"), systemImage: "calendar.day.timeline.left", value: AppTab.days) { DaysView(trip: trip) }
            Tab(store.s("票券", "Tickets"), systemImage: "ticket", value: AppTab.tickets) { TicketsView(trip: trip) }
            Tab(store.s("清單", "Checklist"), systemImage: "checklist", value: AppTab.todo) { TodoView(trip: trip) }
            Tab(store.s("更多", "More"), systemImage: "ellipsis.circle", value: AppTab.more) { MoreView(trip: trip) }
        }
        .tint(Ink.accent)
    }
}
