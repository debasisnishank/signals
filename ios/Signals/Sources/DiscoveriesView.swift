import SwiftUI

struct DiscoveriesView: View {
    @EnvironmentObject private var store: SignalsStore
    @State private var selectedMonth = ""
    @State private var selectedDay = ""
    @State private var filter: SignalCategory = .all
    @State private var query = ""

    private var months: [String] {
        Array(Set(store.archiveDays.map(\.month))).sorted(by: >)
    }

    private var visibleDays: [ArchiveDay] {
        store.archiveDays.filter { selectedMonth.isEmpty || $0.month == selectedMonth }
    }

    private var activeDay: ArchiveDay? {
        let days = visibleDays
        return days.first(where: { $0.date == selectedDay }) ?? days.first
    }

    private var entries: [ArchiveEntry] {
        guard let day = activeDay else { return [] }
        return day.entries.filter { entry in
            let categoryMatches = filter == .all || (filter == .picks ? entry.pickWhy != nil : entry.category == filter)
            let searchMatches = query.isEmpty || entry.title.localizedCaseInsensitiveContains(query) || (entry.detail?.localizedCaseInsensitiveContains(query) ?? false)
            return categoryMatches && searchMatches
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading && store.archiveDays.isEmpty {
                    ProgressView("Loading discoveries…")
                } else if store.archiveDays.isEmpty {
                    ContentUnavailableView("No discoveries", systemImage: "calendar.badge.exclamationmark")
                } else {
                    List {
                        Section {
                            monthPicker
                            dayPicker
                            filterPicker
                        }
                        Section(dayTitle) {
                            if entries.isEmpty {
                                ContentUnavailableView("No matches", systemImage: "line.3.horizontal.decrease.circle", description: Text("Try another filter or day."))
                            }
                            ForEach(entries) { entry in
                                DiscoveryRow(entry: entry)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .refreshable { await store.refresh() }
                }
            }
            .navigationTitle("Discoveries")
            .searchable(text: $query, prompt: "Search this day")
            .onAppear { selectInitialDate() }
            .onChange(of: store.archiveDays.count) { _, _ in selectInitialDate() }
        }
    }

    private var monthPicker: some View {
        Picker("Month", selection: $selectedMonth) {
            ForEach(months, id: \.self) { month in Text(monthLabel(month)).tag(month) }
        }
        .pickerStyle(.menu)
        .onChange(of: selectedMonth) { _, _ in selectedDay = visibleDays.first?.date ?? "" }
    }

    private var dayPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(visibleDays) { day in
                    Button {
                        selectedDay = day.date
                    } label: {
                        VStack(spacing: 2) {
                            Text(dayLabel(day.date)).font(.caption.weight(.semibold))
                            Text("\(day.entries.count)").font(.caption2)
                        }
                        .frame(minWidth: 52)
                        .padding(.vertical, 7)
                        .background(selectedDay == day.date ? Color.teal : Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
                        .foregroundStyle(selectedDay == day.date ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var filterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(availableFilters) { category in
                    Button(category.label) { filter = category }
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 11).padding(.vertical, 7)
                        .background(filter == category ? Color.teal : Color(uiColor: .secondarySystemGroupedBackground), in: Capsule())
                        .foregroundStyle(filter == category ? .white : .primary)
                }
            }
        }
    }

    private var availableFilters: [SignalCategory] {
        guard let day = activeDay else { return [.all] }
        return SignalCategory.allCases.filter { category in
            category == .all || (category == .picks ? day.entries.contains { $0.pickWhy != nil } : day.entries.contains { $0.category == category })
        }
    }

    private var dayTitle: String { activeDay.map { fullDate($0.date) } ?? "Discoveries" }

    private func selectInitialDate() {
        if selectedMonth.isEmpty { selectedMonth = months.first ?? "" }
        if selectedDay.isEmpty || !visibleDays.contains(where: { $0.date == selectedDay }) { selectedDay = visibleDays.first?.date ?? "" }
    }

    private func monthLabel(_ value: String) -> String { parse(value + "-15")?.formatted(.dateTime.month(.wide).year()) ?? value }
    private func dayLabel(_ value: String) -> String { parse(value)?.formatted(.dateTime.weekday(.abbreviated).day()) ?? value }
    private func fullDate(_ value: String) -> String { parse(value)?.formatted(.dateTime.weekday(.wide).month(.wide).day()) ?? value }
    private func parse(_ value: String) -> Date? { ISO8601DateFormatter().date(from: value + "T12:00:00Z") }
}

private struct DiscoveryRow: View {
    let entry: ArchiveEntry

    var body: some View {
        Link(destination: entry.url) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top) {
                    Text(entry.title).font(.headline).foregroundStyle(.primary)
                    Spacer(minLength: 8)
                    if entry.pickWhy != nil { Image(systemName: "star.fill").font(.caption).foregroundStyle(.orange) }
                }
                if let detail = entry.detail { Text(detail).font(.subheadline).foregroundStyle(.secondary) }
                if let why = entry.pickWhy {
                    Text(why).font(.subheadline).foregroundStyle(.secondary).padding(.leading, 8).overlay(alignment: .leading) { Rectangle().fill(.teal).frame(width: 2) }
                }
                Text("\(entry.category.label) · \(entry.metadata)").font(.caption.weight(.medium)).foregroundStyle(.teal)
            }
            .padding(.vertical, 5)
        }
    }
}
