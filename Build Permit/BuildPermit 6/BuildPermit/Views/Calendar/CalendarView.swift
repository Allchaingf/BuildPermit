import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @EnvironmentObject var tasksVM: TasksViewModel
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    @State private var showAddEvent = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Calendar")
                                .font(BPFont.display(24))
                                .foregroundColor(.textPrimary)
                            Text("Deadlines & Events")
                                .font(BPFont.caption(13))
                                .foregroundColor(.textMuted)
                        }
                        Spacer()
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                selectedDate = Date()
                                currentMonth = Date()
                            }
                        }) {
                            Text("Today")
                                .font(BPFont.caption(13))
                                .foregroundColor(.accentY)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentY.opacity(0.1))
                                .cornerRadius(10)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                    // Month navigator
                    HStack {
                        Button(action: { changeMonth(-1) }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.textSecondary)
                                .frame(width: 36, height: 36)
                                .background(Color.cardBg)
                                .cornerRadius(8)
                        }
                        .buttonStyle(PlainButtonStyle())

                        Spacer()
                        Text(currentMonth.formatted(.dateTime.month(.wide).year()))
                            .font(BPFont.heading(18))
                            .foregroundColor(.textPrimary)
                        Spacer()

                        Button(action: { changeMonth(1) }) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.textSecondary)
                                .frame(width: 36, height: 36)
                                .background(Color.cardBg)
                                .cornerRadius(8)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)

                    // Weekday headers
                    HStack(spacing: 0) {
                        ForEach(["Su","Mo","Tu","We","Th","Fr","Sa"], id: \.self) { day in
                            Text(day)
                                .font(BPFont.caption(12))
                                .foregroundColor(.textMuted)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)

                    // Calendar grid
                    CalendarGrid(
                        currentMonth: currentMonth,
                        selectedDate: $selectedDate,
                        eventDates: allEventDates()
                    )
                    .padding(.horizontal, 8)

                    Divider().background(Color.separator).padding(.vertical, 8)

                    // Events for selected date
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(selectedDate.formatted(date: .complete, time: .omitted))
                                .font(BPFont.heading(15))
                                .foregroundColor(.textPrimary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)

                        let events = documentsVM.events(for: selectedDate)
                        let tasks = tasksForDate(selectedDate)

                        if events.isEmpty && tasks.isEmpty {
                            Text("No events on this day")
                                .font(BPFont.body(14))
                                .foregroundColor(.textMuted)
                                .padding(.horizontal, 16)
                        } else {
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 8) {
                                    ForEach(events) { event in
                                        EventRow(event: event)
                                            .padding(.horizontal, 16)
                                    }
                                    ForEach(tasks) { task in
                                        TaskRowCard(task: task)
                                            .padding(.horizontal, 16)
                                    }
                                    Color.clear.frame(height: 90)
                                }
                            }
                        }
                    }

                    Spacer()
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: { showAddEvent = true }) {
                            Image(systemName: "plus")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.bgPrimary)
                                .frame(width: 56, height: 56)
                                .background(Color.accentY)
                                .clipShape(Circle())
                                .shadow(color: Color.accentY.opacity(0.4), radius: 12)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 120)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .sheet(isPresented: $showAddEvent) { AddEventView() }
    }

    func changeMonth(_ delta: Int) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            currentMonth = Calendar.current.date(byAdding: .month, value: delta, to: currentMonth) ?? currentMonth
        }
    }

    func allEventDates() -> Set<Date> {
        var dates = Set<Date>()
        for e in documentsVM.calendarEvents {
            dates.insert(Calendar.current.startOfDay(for: e.date))
        }
        for t in tasksVM.tasks {
            if let due = t.dueDate {
                dates.insert(Calendar.current.startOfDay(for: due))
            }
        }
        return dates
    }

    func tasksForDate(_ date: Date) -> [BPTask] {
        tasksVM.tasks.filter { t in
            guard let due = t.dueDate else { return false }
            return Calendar.current.isDate(due, inSameDayAs: date)
        }
    }
}

struct CalendarGrid: View {
    let currentMonth: Date
    @Binding var selectedDate: Date
    let eventDates: Set<Date>

    var days: [Date?] {
        let cal = Calendar.current
        let start = cal.date(from: cal.dateComponents([.year, .month], from: currentMonth))!
        let weekday = cal.component(.weekday, from: start)
        let numDays = cal.range(of: .day, in: .month, for: currentMonth)!.count
        var result: [Date?] = Array(repeating: nil, count: weekday - 1)
        for d in 1...numDays {
            result.append(cal.date(byAdding: .day, value: d - 1, to: start))
        }
        return result
    }

    var body: some View {
        let cols = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
        LazyVGrid(columns: cols, spacing: 4) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                if let date = date {
                    CalendarDayCell(date: date, selectedDate: $selectedDate, hasEvent: eventDates.contains(Calendar.current.startOfDay(for: date)))
                } else {
                    Color.clear.frame(height: 36)
                }
            }
        }
    }
}

struct CalendarDayCell: View {
    let date: Date
    @Binding var selectedDate: Date
    let hasEvent: Bool
    @State private var pressed = false

    var isSelected: Bool { Calendar.current.isDate(date, inSameDayAs: selectedDate) }
    var isToday: Bool { Calendar.current.isDateInToday(date) }
    var dayNum: String { "\(Calendar.current.component(.day, from: date))" }

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedDate = date
            }
        }) {
            ZStack {
                if isSelected {
                    Circle()
                        .fill(Color.accentY)
                        .frame(width: 34, height: 34)
                } else if isToday {
                    Circle()
                        .stroke(Color.accentY, lineWidth: 1.5)
                        .frame(width: 34, height: 34)
                }

                VStack(spacing: 2) {
                    Text(dayNum)
                        .font(.system(size: 14, weight: isSelected || isToday ? .bold : .regular, design: .rounded))
                        .foregroundColor(isSelected ? .bgPrimary : isToday ? .accentY : .textPrimary)

                    if hasEvent {
                        Circle()
                            .fill(isSelected ? Color.bgPrimary : Color.accentO)
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(height: 40)
            .scaleEffect(pressed ? 0.9 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .pressEvents(onPress: { pressed = true }, onRelease: { pressed = false })
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: pressed)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

struct EventRow: View {
    let event: CalendarEvent

    var color: Color {
        switch event.type {
        case .deadline: return .statusErr
        case .task: return .accentB
        case .inspection: return .accentO
        case .reminder: return .statusWarn
        }
    }

    var icon: String {
        switch event.type {
        case .deadline: return "clock.badge.exclamationmark"
        case .task: return "checklist"
        case .inspection: return "magnifyingglass"
        case .reminder: return "bell.fill"
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(color)
                .frame(width: 3)
                .cornerRadius(2)
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
            Text(event.title)
                .font(BPFont.body(14))
                .foregroundColor(.textPrimary)
            Spacer()
            Text(event.date.formatted(date: .omitted, time: .shortened))
                .font(BPFont.caption(12))
                .foregroundColor(.textMuted)
        }
        .padding(12)
        .background(Color.cardBg)
        .cornerRadius(12)
    }
}

struct AddEventView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var title = ""
    @State private var date = Date()
    @State private var type: CalendarEvent.EventType = .reminder

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                VStack(spacing: 20) {
                    BPTextField(label: "Event Title", text: $title, placeholder: "e.g. Permit Renewal")

                    DatePicker("Date & Time", selection: $date)
                        .font(BPFont.body(14))
                        .foregroundColor(.textPrimary)
                        .padding(12)
                        .background(Color.cardBg)
                        .cornerRadius(10)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Event Type")
                            .font(BPFont.caption(12))
                            .foregroundColor(.textMuted)
                        HStack(spacing: 8) {
                            ForEach([CalendarEvent.EventType.reminder, .deadline, .inspection, .task], id: \.self) { t in
                                Button(action: { type = t }) {
                                    Text(t.rawValue.capitalized)
                                        .font(BPFont.caption(12))
                                        .foregroundColor(type == t ? .bgPrimary : .textSecondary)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 8)
                                        .background(type == t ? Color.accentY : Color.cardBg)
                                        .cornerRadius(10)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    BPPrimaryButton(title: "Add Event", icon: "plus") {
                        guard !title.isEmpty else { return }
                        let event = CalendarEvent(title: title, date: date, type: type)
                        documentsVM.addEvent(event)
                        presentationMode.wrappedValue.dismiss()
                    }
                    Spacer()
                }
                .padding(16)
            }
            .navigationTitle("Add Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.textMuted)
                }
            }
        }
    }
}
