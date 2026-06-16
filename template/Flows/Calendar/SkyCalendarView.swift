import SwiftUI

struct SkyCalendarView: View {
    @EnvironmentObject private var environment: NimbusContext

    enum Mode: String, CaseIterable, Identifiable {
        case month = "Month", week = "Week", day = "Day", agenda = "Agenda"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .month
    @State private var selectedDate = Date.now
    @State private var monthAnchor = Date.now
    @State private var events: [CalendarEvent] = []
    @State private var dayEvents: [CalendarEvent] = []
    @State private var filterType: CalendarEventType?
    @State private var showEditor = false
    @State private var editingEvent: CalendarEvent?

    var body: some View {
        ScrollView {
            VStack(spacing: CloudSpacing.md) {
                Picker("View", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                filterRow

                switch mode {
                case .month: monthGrid
                case .week: weekStrip
                case .day: EmptyView()
                case .agenda: agendaList
                }

                if mode != .agenda { dayCard }
            }
            .padding(CloudSpacing.md)
        }
        .background(SoftPalette.background)
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { editingEvent = nil; showEditor = true } label: { Image(systemName: SoftGlyphs.add) }
                    .accessibilityLabel("Add Event")
            }
        }
        .sheet(isPresented: $showEditor, onDismiss: reload) {
            SkyEventEditor(event: editingEvent, defaultDate: selectedDate)
        }
        .onAppear(perform: reload)
        .onChange(of: selectedDate) { _, _ in reloadDay() }
        .onChange(of: monthAnchor) { _, _ in reload() }
        .onChange(of: filterType) { _, _ in reloadDay() }
    }

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: CloudSpacing.xs) {
                chip("All", isOn: filterType == nil) { filterType = nil }
                ForEach(CalendarEventType.allCases) { type in
                    chip(type.displayName, isOn: filterType == type) { filterType = type }
                }
            }
        }
    }

    private func chip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(AiryTypography.captionMedium)
                .padding(.horizontal, CloudSpacing.sm).padding(.vertical, CloudSpacing.xs)
                .background(isOn ? SoftPalette.primary : SoftPalette.surface)
                .foregroundStyle(isOn ? .black : SoftPalette.textSecondary)
                .clipShape(Capsule())
        }
    }

    private var monthGrid: some View {
        let days = monthDays()
        return VStack(spacing: CloudSpacing.sm) {
            HStack {
                Button { shiftMonth(-1) } label: { Image(systemName: "chevron.left") }
                Spacer()
                Text(monthAnchor.formatted(.dateTime.month(.wide).year())).font(AiryTypography.title3).foregroundStyle(SoftPalette.textPrimary)
                Spacer()
                Button { shiftMonth(1) } label: { Image(systemName: "chevron.right") }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: CloudSpacing.xs) {
                ForEach(["S","M","T","W","T","F","S"], id: \.self) { Text($0).font(.caption2).foregroundStyle(SoftPalette.textMuted) }
                ForEach(days, id: \.self) { date in
                    if let date {
                        dayCell(date)
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
    }

    private func dayCell(_ date: Date) -> some View {
        let has = events.contains { DateUtils.isSameDay($0.startDate, date) }
        let isSelected = DateUtils.isSameDay(date, selectedDate)
        return Button { selectedDate = date } label: {
            VStack(spacing: 2) {
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.subheadline)
                    .foregroundStyle(isSelected ? .black : SoftPalette.textPrimary)
                Circle().fill(has ? SoftPalette.primary : .clear).frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity).frame(height: 40)
            .background(isSelected ? SoftPalette.primary : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: PillRadius.sm))
        }
    }

    private var weekStrip: some View {
        let (start, _) = DateUtils.weekRange(for: selectedDate)
        return HStack {
            ForEach(0..<7, id: \.self) { offset in
                let date = Calendar.current.date(byAdding: .day, value: offset, to: start) ?? start
                dayCell(date)
            }
        }
    }

    private var dayCard: some View {
        PuffCard {
            VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                Text(DateUtils.string(selectedDate, DateUtils.dayMonth))
                    .font(AiryTypography.title3).foregroundStyle(SoftPalette.textPrimary)
                if dayEvents.isEmpty {
                    Text("No events for this day").font(AiryTypography.body).foregroundStyle(SoftPalette.textMuted)
                } else {
                    ForEach(dayEvents) { event in eventRow(event) }
                }
            }
        }
    }

    private var agendaList: some View {
        VStack(spacing: CloudSpacing.sm) {
            if events.isEmpty {
                MistyEmptyView(systemImage: SoftGlyphs.calendar, title: "No events", message: "Create your first event to plan your training month.")
            } else {
                ForEach(events.filter { filterType == nil || $0.eventType == filterType }) { event in
                    PuffCard { eventRow(event) }
                }
            }
        }
    }

    private func eventRow(_ event: CalendarEvent) -> some View {
        Menu {
            Button("Edit") { editingEvent = event; showEditor = true }
            Menu("Set Status") {
                ForEach(CalendarEventStatus.allCases) { st in
                    Button(st.displayName) { event.status = st; try? environment.calendarRepository.saveEvent(event); reloadDay() }
                }
            }
            Button("Delete", role: .destructive) { try? environment.calendarRepository.deleteEvent(event); reload() }
        } label: {
            HStack(spacing: CloudSpacing.sm) {
                Image(systemName: event.eventType.icon).foregroundStyle(SoftPalette.primary).frame(width: 24)
                VStack(alignment: .leading) {
                    Text(event.title).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
                    Text(event.eventType.displayName).font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
                }
                Spacer()
                PuffTag(text: event.status.displayName, color: statusColor(event.status))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func statusColor(_ status: CalendarEventStatus) -> Color {
        switch status {
        case .planned: SoftPalette.info
        case .completed: SoftPalette.success
        case .skipped: SoftPalette.warning
        case .moved: SoftPalette.secondary
        case .cancelled: SoftPalette.danger
        }
    }

    private func monthDays() -> [Date?] {
        let (start, end) = DateUtils.monthRange(for: monthAnchor)
        let firstWeekday = Calendar.current.component(.weekday, from: start) - 1
        var result: [Date?] = Array(repeating: nil, count: firstWeekday)
        var d = start
        while d < end {
            result.append(d)
            d = Calendar.current.date(byAdding: .day, value: 1, to: d) ?? end
        }
        return result
    }

    private func shiftMonth(_ value: Int) {
        monthAnchor = Calendar.current.date(byAdding: .month, value: value, to: monthAnchor) ?? monthAnchor
    }

    private func reload() {
        let (start, end) = DateUtils.monthRange(for: monthAnchor)
        let wide = (Calendar.current.date(byAdding: .month, value: -1, to: start) ?? start, Calendar.current.date(byAdding: .month, value: 1, to: end) ?? end)
        events = (try? environment.calendarRepository.fetchEvents(from: wide.0, to: wide.1)) ?? []
        reloadDay()
    }

    private func reloadDay() {
        let all = (try? environment.calendarRepository.fetchEvents(for: selectedDate)) ?? []
        dayEvents = filterType == nil ? all : all.filter { $0.eventType == filterType }
    }
}
