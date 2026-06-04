import SwiftUI

// MARK: - Tasks View
struct TasksView: View {
    @EnvironmentObject var appState: AppState
    @State private var filter: TaskFilter = .all
    @State private var showAddTask = false
    @State private var selectedTask: AppTask?

    enum TaskFilter: String, CaseIterable {
        case all = "All"
        case today = "Today"
        case overdue = "Overdue"
        case done = "Done"
    }

    private var filteredTasks: [AppTask] {
        let cal = Calendar.current
        switch filter {
        case .all: return appState.tasks.filter { !$0.isCompleted }.sorted { $0.dueDate < $1.dueDate }
        case .today: return appState.tasks.filter { !$0.isCompleted && cal.isDateInToday($0.dueDate) }
        case .overdue: return appState.tasks.filter { !$0.isCompleted && $0.dueDate < Date() && !cal.isDateInToday($0.dueDate) }
        case .done: return appState.tasks.filter { $0.isCompleted }.sorted { ($0.completedAt ?? Date()) > ($1.completedAt ?? Date()) }
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Filter tabs
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(TaskFilter.allCases, id: \.self) { f in
                                let count = taskCount(for: f)
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { filter = f }
                                } label: {
                                    HStack(spacing: 6) {
                                        Text(f.rawValue)
                                            .font(.system(size: 13, weight: .semibold))
                                        if count > 0 {
                                            Text("\(count)")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(filter == f ? Color(hex: "0F172A") : .bpInactive)
                                                .padding(.horizontal, 6).padding(.vertical, 2)
                                                .background(filter == f ? Color(hex: "0F172A").opacity(0.2) : Color.bpBorder)
                                                .cornerRadius(6)
                                        }
                                    }
                                    .foregroundColor(filter == f ? Color(hex: "0F172A") : .bpTextSecondary)
                                    .padding(.horizontal, 16).padding(.vertical, 9)
                                    .background(filter == f ? Color.bpYellow : Color.bpCard)
                                    .cornerRadius(20)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)

                    if filteredTasks.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: filter == .done ? "checkmark.circle.fill" : "checklist")
                                .font(.system(size: 44))
                                .foregroundColor(filter == .done ? .bpGreen : .bpYellow)
                            Text(filter == .done ? "No completed tasks" : "No tasks here")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.bpTextPrimary)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 10) {
                                ForEach(filteredTasks) { task in
                                    TaskRow(task: task)
                                        .onTapGesture { selectedTask = task }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 120)
                        }
                    }
                }

                VStack {
                    Spacer()
                    Button {
                        showAddTask = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus").font(.system(size: 15, weight: .bold))
                            Text("Add Task").font(.system(size: 15, weight: .bold))
                        }
                        .foregroundColor(Color(hex: "0F172A"))
                        .padding(.horizontal, 24).padding(.vertical, 14)
                        .background(Color.bpYellow)
                        .cornerRadius(24)
                        .shadow(color: Color.bpYellow.opacity(0.35), radius: 10)
                    }
                    .padding(.bottom, 90)
                }
            }
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAddTask) { AddTaskView() }
            .sheet(item: $selectedTask) { task in TaskDetailView(task: task) }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func taskCount(for f: TaskFilter) -> Int {
        let cal = Calendar.current
        switch f {
        case .all: return appState.tasks.filter { !$0.isCompleted }.count
        case .today: return appState.tasks.filter { !$0.isCompleted && cal.isDateInToday($0.dueDate) }.count
        case .overdue: return appState.tasks.filter { !$0.isCompleted && $0.dueDate < Date() && !cal.isDateInToday($0.dueDate) }.count
        case .done: return appState.tasks.filter { $0.isCompleted }.count
        }
    }
}

struct TaskRow: View {
    @EnvironmentObject var appState: AppState
    let task: AppTask
    @State private var completingScale: CGFloat = 1.0

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    completingScale = 0.85
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        completingScale = 1.0
                    }
                    appState.completeTask(task.id)
                }
            } label: {
                ZStack {
                    Circle()
                        .stroke(task.isCompleted ? Color.bpGreen : Color.bpBorder, lineWidth: 2)
                        .frame(width: 26, height: 26)
                    if task.isCompleted {
                        Circle().fill(Color.bpGreen).frame(width: 26, height: 26)
                        Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundColor(.white)
                    }
                }
            }
            .scaleEffect(completingScale)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(task.isCompleted ? .bpInactive : .bpTextPrimary)
                    .strikethrough(task.isCompleted)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    if task.isOverdue {
                        Label("Overdue", systemImage: "clock.badge.exclamationmark")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.bpRed)
                    } else {
                        Text(task.dueDate.formatted(.dateTime.month(.abbreviated).day().hour().minute()))
                            .font(.system(size: 11))
                            .foregroundColor(.bpInactive)
                    }
                }
            }

            Spacer()

            Text(task.priority.rawValue)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(task.priority.color)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(task.priority.color.opacity(0.15))
                .cornerRadius(6)
        }
        .padding(14)
        .background(Color.bpCard)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(
            task.isOverdue ? Color.bpRed.opacity(0.3) : Color.bpBorder, lineWidth: 1
        ))
    }
}

struct TaskDetailView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let task: AppTask
    @State private var currentTask: AppTask
    @State private var showEdit = false
    @State private var showDeleteAlert = false

    init(task: AppTask) {
        self.task = task
        _currentTask = State(initialValue: task)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 16) {
                    VStack(spacing: 12) {
                        DetailRow(label: "Priority", value: currentTask.priority.rawValue, valueColor: currentTask.priority.color)
                        DetailRow(label: "Due Date", value: currentTask.dueDate.formatted(.dateTime.month().day().year().hour().minute()), valueColor: currentTask.isOverdue ? .bpRed : .bpTextPrimary)
                        DetailRow(label: "Status", value: currentTask.isCompleted ? "Completed" : currentTask.isOverdue ? "Overdue" : "Pending", valueColor: currentTask.isCompleted ? .bpGreen : currentTask.isOverdue ? .bpRed : .bpYellow)
                        if let comp = currentTask.completedAt {
                            DetailRow(label: "Completed", value: comp.formatted(.dateTime.month().day().year()))
                        }
                        if !currentTask.notes.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Notes").font(.system(size: 12, weight: .semibold)).foregroundColor(.bpInactive)
                                Text(currentTask.notes).font(.system(size: 14)).foregroundColor(.bpTextSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14).background(Color.bpBackground).cornerRadius(10)
                        }
                    }
                    .padding(16).background(Color.bpCard).cornerRadius(16)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))

                    if !currentTask.isCompleted {
                        Button {
                            appState.completeTask(currentTask.id)
                            dismiss()
                        } label: {
                            Label("Mark Done", systemImage: "checkmark.circle.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color(hex: "0F172A"))
                                .frame(maxWidth: .infinity).frame(height: 52)
                                .background(Color.bpGreen).cornerRadius(16)
                        }
                    }

                    Button {
                        showDeleteAlert = true
                    } label: {
                        Label("Delete Task", systemImage: "trash")
                            .font(.system(size: 15, weight: .semibold)).foregroundColor(.bpRed)
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(Color.bpRed.opacity(0.1)).cornerRadius(14)
                    }

                    Spacer()
                }
                .padding(16)
            }
            .navigationTitle(currentTask.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }.foregroundColor(.bpYellow)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") { showEdit = true }.foregroundColor(.bpYellow)
                }
            }
            .alert("Delete Task?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) { appState.deleteTask(currentTask.id); dismiss() }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showEdit) { AddTaskView(editTask: currentTask) }
        }
        .onReceive(appState.$tasks) { tasks in
            if let updated = tasks.first(where: { $0.id == task.id }) { currentTask = updated }
        }
    }
}

struct AddTaskView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var editTask: AppTask?

    @State private var title = ""
    @State private var priority: TaskPriority = .medium
    @State private var dueDate = Date().addingTimeInterval(86400)
    @State private var notes = ""
    @State private var selectedProjectId: UUID? = nil
    @State private var showConfirmation = false

    init(editTask: AppTask? = nil) {
        self.editTask = editTask
        if let t = editTask {
            _title = State(initialValue: t.title)
            _priority = State(initialValue: t.priority)
            _dueDate = State(initialValue: t.dueDate)
            _notes = State(initialValue: t.notes)
            _selectedProjectId = State(initialValue: t.projectId)
        }
    }

    private var isValid: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        BPTextField(label: "Task Title", placeholder: "e.g. Renew fire safety cert", text: $title)
                        BPPicker(label: "Priority", selection: Binding(
                            get: { priority.rawValue },
                            set: { priority = TaskPriority(rawValue: $0) ?? .medium }
                        ), options: TaskPriority.allCases.map { $0.rawValue })
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Due Date").font(.system(size: 12, weight: .semibold)).foregroundColor(.bpInactive)
                            DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(CompactDatePickerStyle()).colorScheme(.dark)
                                .padding(14).background(Color.bpCard).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                        }
                        if !appState.projects.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Project (Optional)").font(.system(size: 12, weight: .semibold)).foregroundColor(.bpInactive)
                                Picker("", selection: Binding(
                                    get: { selectedProjectId?.uuidString ?? "none" },
                                    set: { selectedProjectId = $0 == "none" ? nil : UUID(uuidString: $0) }
                                )) {
                                    Text("None").tag("none")
                                    ForEach(appState.projects) { p in Text(p.name).tag(p.id.uuidString) }
                                }
                                .pickerStyle(MenuPickerStyle()).accentColor(.bpYellow)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14).background(Color.bpCard).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                            }
                        }
                        BPTextArea(label: "Notes", placeholder: "Additional details...", text: $notes)
                        Button {
                            saveTask()
                        } label: {
                            Text(editTask != nil ? "Update Task" : "Add Task")
                                .font(.system(size: 17, weight: .bold)).foregroundColor(Color(hex: "0F172A"))
                                .frame(maxWidth: .infinity).frame(height: 52)
                                .background(isValid ? Color.bpYellow : Color.bpBorder).cornerRadius(16)
                        }
                        .disabled(!isValid)
                    }
                    .padding(16).padding(.bottom, 30)
                }
            }
            .navigationTitle(editTask != nil ? "Edit Task" : "Add Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(.bpYellow)
                }
            }
        }
    }

    private func saveTask() {
        guard isValid else { return }
        if let existing = editTask {
            var t = existing
            t.title = title.trimmingCharacters(in: .whitespaces)
            t.priority = priority; t.dueDate = dueDate; t.notes = notes; t.projectId = selectedProjectId
            appState.updateTask(t)
        } else {
            let task = AppTask(id: UUID(), title: title.trimmingCharacters(in: .whitespaces), projectId: selectedProjectId, dueDate: dueDate, priority: priority, isCompleted: false, notes: notes, completedAt: nil)
            appState.addTask(task)
        }
        dismiss()
    }
}

// MARK: - Calendar View
struct CalendarView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedDate = Date()
    @State private var displayMonth = Date()
    @State private var showAddEvent = false

    private var eventsOnSelectedDate: [CalendarEvent] {
        let cal = Calendar.current
        return appState.calendarEvents.filter { cal.isDate($0.date, inSameDayAs: selectedDate) }
    }

    private var tasksOnSelectedDate: [AppTask] {
        let cal = Calendar.current
        return appState.tasks.filter { !$0.isCompleted && cal.isDate($0.dueDate, inSameDayAs: selectedDate) }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        CalendarGrid(
                            displayMonth: $displayMonth,
                            selectedDate: $selectedDate,
                            events: appState.calendarEvents,
                            tasks: appState.tasks
                        )
                        .padding(.horizontal, 16)

                        // Today button
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedDate = Date()
                                displayMonth = Date()
                            }
                        } label: {
                            Text("Today")
                                .font(.system(size: 14, weight: .semibold)).foregroundColor(.bpYellow)
                                .padding(.horizontal, 20).padding(.vertical, 10)
                                .background(Color.bpYellow.opacity(0.1)).cornerRadius(20)
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.bpYellow.opacity(0.3), lineWidth: 1))
                        }

                        // Events section
                        if !eventsOnSelectedDate.isEmpty || !tasksOnSelectedDate.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                SectionHeader(title: selectedDate.formatted(.dateTime.weekday(.wide).month().day()), icon: "calendar", color: .bpBlue)

                                ForEach(eventsOnSelectedDate) { event in
                                    EventRow(event: event)
                                }
                                ForEach(tasksOnSelectedDate) { task in
                                    TaskCalendarRow(task: task)
                                }
                            }
                            .padding(16)
                            .background(Color.bpCard)
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))
                            .padding(.horizontal, 16)
                        } else {
                            Text("No events on this date")
                                .font(.system(size: 14)).foregroundColor(.bpInactive)
                                .padding()
                        }
                    }
                    .padding(.top, 8).padding(.bottom, 100)
                }
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddEvent = true
                    } label: {
                        Image(systemName: "plus").foregroundColor(.bpYellow)
                    }
                }
            }
            .sheet(isPresented: $showAddEvent) { AddEventView() }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct CalendarGrid: View {
    @Binding var displayMonth: Date
    @Binding var selectedDate: Date
    let events: [CalendarEvent]
    let tasks: [AppTask]
    private let cal = Calendar.current

    private var daysInMonth: [Date?] {
        guard let range = cal.range(of: .day, in: .month, for: displayMonth),
              let firstDay = cal.date(from: cal.dateComponents([.year, .month], from: displayMonth))
        else { return [] }
        let weekday = cal.component(.weekday, from: firstDay) - 1
        var days: [Date?] = Array(repeating: nil, count: weekday)
        for day in range {
            days.append(cal.date(byAdding: .day, value: day - 1, to: firstDay))
        }
        return days
    }

    var body: some View {
        VStack(spacing: 12) {
            // Month navigation
            HStack {
                Button {
                    withAnimation { displayMonth = cal.date(byAdding: .month, value: -1, to: displayMonth) ?? displayMonth }
                } label: {
                    Image(systemName: "chevron.left").foregroundColor(.bpYellow).font(.system(size: 16, weight: .semibold))
                        .frame(width: 36, height: 36).background(Color.bpCard).cornerRadius(10)
                }
                Spacer()
                Text(displayMonth.formatted(.dateTime.month(.wide).year()))
                    .font(.system(size: 17, weight: .bold)).foregroundColor(.bpTextPrimary)
                Spacer()
                Button {
                    withAnimation { displayMonth = cal.date(byAdding: .month, value: 1, to: displayMonth) ?? displayMonth }
                } label: {
                    Image(systemName: "chevron.right").foregroundColor(.bpYellow).font(.system(size: 16, weight: .semibold))
                        .frame(width: 36, height: 36).background(Color.bpCard).cornerRadius(10)
                }
            }

            // Weekday headers
            HStack(spacing: 0) {
                ForEach(["S","M","T","W","T","F","S"], id: \.self) { d in
                    Text(d).font(.system(size: 12, weight: .semibold)).foregroundColor(.bpInactive)
                        .frame(maxWidth: .infinity)
                }
            }

            // Day grid
            let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(0..<daysInMonth.count, id: \.self) { idx in
                    if let date = daysInMonth[idx] {
                        DayCell(date: date, isSelected: cal.isDate(date, inSameDayAs: selectedDate),
                                isToday: cal.isDateInToday(date),
                                hasEvent: hasEvent(on: date))
                            .onTapGesture {
                                withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) { selectedDate = date }
                            }
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
        .padding(16).background(Color.bpCard).cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))
    }

    private func hasEvent(on date: Date) -> Bool {
        events.contains { cal.isDate($0.date, inSameDayAs: date) } ||
        tasks.contains { !$0.isCompleted && cal.isDate($0.dueDate, inSameDayAs: date) }
    }
}

struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasEvent: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text(date.formatted(.dateTime.day()))
                .font(.system(size: 14, weight: isToday ? .bold : .regular))
                .foregroundColor(isSelected ? Color(hex: "0F172A") : isToday ? .bpYellow : .bpTextPrimary)
                .frame(width: 36, height: 36)
                .background(isSelected ? Color.bpYellow : Color.clear)
                .cornerRadius(10)
            if hasEvent {
                Circle().fill(isSelected ? Color(hex: "0F172A") : Color.bpOrange).frame(width: 4, height: 4)
            } else {
                Circle().fill(Color.clear).frame(width: 4, height: 4)
            }
        }
    }
}

struct EventRow: View {
    let event: CalendarEvent

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4).fill(event.type.color).frame(width: 4, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(event.title).font(.system(size: 14, weight: .semibold)).foregroundColor(.bpTextPrimary)
                HStack(spacing: 6) {
                    Image(systemName: event.type.icon).font(.system(size: 11)).foregroundColor(event.type.color)
                    Text(event.type.rawValue).font(.system(size: 11)).foregroundColor(event.type.color)
                    Text("•").foregroundColor(.bpInactive)
                    Text(event.date.formatted(.dateTime.hour().minute())).font(.system(size: 11)).foregroundColor(.bpInactive)
                }
            }
            Spacer()
        }
    }
}

struct TaskCalendarRow: View {
    let task: AppTask

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4).fill(task.priority.color).frame(width: 4, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(task.title).font(.system(size: 14, weight: .medium)).foregroundColor(.bpTextPrimary).lineLimit(1)
                HStack(spacing: 6) {
                    Image(systemName: "checklist").font(.system(size: 11)).foregroundColor(.bpInactive)
                    Text("Task").font(.system(size: 11)).foregroundColor(.bpInactive)
                    Text(task.dueDate.formatted(.dateTime.hour().minute())).font(.system(size: 11)).foregroundColor(.bpInactive)
                }
            }
            Spacer()
            Text(task.priority.rawValue).font(.system(size: 10, weight: .bold)).foregroundColor(task.priority.color)
                .padding(.horizontal, 8).padding(.vertical, 4).background(task.priority.color.opacity(0.15)).cornerRadius(6)
        }
    }
}

struct AddEventView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var date = Date().addingTimeInterval(86400)
    @State private var type: EventType = .check
    @State private var notes = ""

    private var isValid: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 16) {
                    BPTextField(label: "Event Title", placeholder: "e.g. Contractor Site Visit", text: $title)
                    BPPicker(label: "Type", selection: Binding(
                        get: { type.rawValue },
                        set: { type = EventType(rawValue: $0) ?? .check }
                    ), options: EventType.allCases.map { $0.rawValue })
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Date & Time").font(.system(size: 12, weight: .semibold)).foregroundColor(.bpInactive)
                        DatePicker("", selection: $date, displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(CompactDatePickerStyle()).colorScheme(.dark)
                            .padding(14).background(Color.bpCard).cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                    }
                    BPTextArea(label: "Notes", placeholder: "Details...", text: $notes)
                    Spacer()
                    Button {
                        let event = CalendarEvent(id: UUID(), title: title.trimmingCharacters(in: .whitespaces), date: date, type: type, projectId: nil, notes: notes)
                        appState.addEvent(event)
                        dismiss()
                    } label: {
                        Text("Add Event")
                            .font(.system(size: 17, weight: .bold)).foregroundColor(Color(hex: "0F172A"))
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(isValid ? Color.bpYellow : Color.bpBorder).cornerRadius(16)
                    }
                    .disabled(!isValid)
                }
                .padding(16)
            }
            .navigationTitle("Add Event").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(.bpYellow)
                }
            }
        }
    }
}

// MARK: - Photos View
struct PhotosView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedCategory: PhotoCategory? = nil
    @State private var showAddPhoto = false
    @State private var compareMode = false
    @State private var compareA: PhotoRecord?
    @State private var compareB: PhotoRecord?

    private var filteredPhotos: [PhotoRecord] {
        if let cat = selectedCategory { return appState.photos.filter { $0.category == cat } }
        return appState.photos
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    // Category pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryPill(label: "All", icon: "photo.on.rectangle.angled", isSelected: selectedCategory == nil, color: .bpBlue) {
                                withAnimation { selectedCategory = nil }
                            }
                            ForEach(PhotoCategory.allCases, id: \.self) { cat in
                                CategoryPill(label: cat.rawValue, icon: cat.icon, isSelected: selectedCategory == cat, color: cat.color) {
                                    withAnimation { selectedCategory = selectedCategory == cat ? nil : cat }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)

                    if filteredPhotos.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "camera.badge.plus").font(.system(size: 44)).foregroundColor(.bpYellow)
                            Text("No photos yet").font(.system(size: 16, weight: .semibold)).foregroundColor(.bpTextPrimary)
                            Text("Document your renovation with before/after photos.").font(.system(size: 14)).foregroundColor(.bpInactive).multilineTextAlignment(.center).padding(.horizontal, 32)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                ForEach(filteredPhotos) { photo in
                                    PhotoThumbnail(photo: photo)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 120)
                        }
                    }
                }

                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        Button {
                            withAnimation { compareMode.toggle() }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "square.split.2x1")
                                Text("Compare")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(compareMode ? Color(hex: "0F172A") : .bpTextPrimary)
                            .padding(.horizontal, 16).padding(.vertical, 12)
                            .background(compareMode ? Color.bpYellow : Color.bpCard)
                            .cornerRadius(20)
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.bpBorder, lineWidth: 1))
                        }
                        Button {
                            showAddPhoto = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "camera.fill").font(.system(size: 14, weight: .bold))
                                Text("Add Photo").font(.system(size: 14, weight: .bold))
                            }
                            .foregroundColor(Color(hex: "0F172A"))
                            .padding(.horizontal, 18).padding(.vertical, 12)
                            .background(Color.bpYellow).cornerRadius(20)
                            .shadow(color: Color.bpYellow.opacity(0.3), radius: 8)
                        }
                    }
                    .padding(.bottom, 90)
                }
            }
            .navigationTitle("Photos")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAddPhoto) { AddPhotoView() }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct PhotoThumbnail: View {
    @EnvironmentObject var appState: AppState
    let photo: PhotoRecord
    @State private var showDeleteAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack {
                if let data = photo.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable().aspectRatio(contentMode: .fill)
                        .frame(height: 130).clipped()
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(photo.category.color.opacity(0.15))
                        .frame(height: 130)
                    Image(systemName: photo.category.icon)
                        .font(.system(size: 32)).foregroundColor(photo.category.color)
                }
            }
            .cornerRadius(12)

            HStack {
                Text(photo.category.rawValue).font(.system(size: 11, weight: .semibold)).foregroundColor(photo.category.color)
                Spacer()
                Button { showDeleteAlert = true } label: {
                    Image(systemName: "trash").font(.system(size: 11)).foregroundColor(.bpInactive)
                }
            }
            .padding(.horizontal, 4)
            Text(photo.date.formatted(.dateTime.month(.abbreviated).day())).font(.system(size: 10)).foregroundColor(.bpInactive).padding(.horizontal, 4)
        }
        .alert("Delete Photo?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) { appState.deletePhoto(photo.id) }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct AddPhotoView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var category: PhotoCategory = .progress
    @State private var notes = ""
    @State private var selectedProjectId: UUID? = nil

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 16) {
                    // Photo placeholder
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.bpCard)
                            .frame(height: 200)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))
                        VStack(spacing: 10) {
                            Image(systemName: "camera.fill").font(.system(size: 36)).foregroundColor(.bpYellow)
                            Text("Photo added without image").font(.system(size: 13)).foregroundColor(.bpInactive)
                            Text("(File picker requires camera entitlement)").font(.system(size: 11)).foregroundColor(.bpInactive)
                        }
                    }

                    BPPicker(label: "Category", selection: Binding(
                        get: { category.rawValue },
                        set: { category = PhotoCategory(rawValue: $0) ?? .progress }
                    ), options: PhotoCategory.allCases.map { $0.rawValue })

                    BPTextArea(label: "Notes", placeholder: "Describe what this photo shows...", text: $notes)

                    Spacer()

                    Button {
                        let photo = PhotoRecord(id: UUID(), projectId: selectedProjectId, roomId: nil, category: category, date: Date(), notes: notes, imageData: nil)
                        appState.addPhoto(photo)
                        dismiss()
                    } label: {
                        Text("Save Photo Record")
                            .font(.system(size: 17, weight: .bold)).foregroundColor(Color(hex: "0F172A"))
                            .frame(maxWidth: .infinity).frame(height: 52).background(Color.bpYellow).cornerRadius(16)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Add Photo").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(.bpYellow)
                }
            }
        }
    }
}
