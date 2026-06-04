import SwiftUI

struct TasksView: View {
    @EnvironmentObject var tasksVM: TasksViewModel
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @State private var filter: TaskFilter = .all
    @State private var showAddTask = false
    @State private var selectedTask: BPTask? = nil

    enum TaskFilter: String, CaseIterable {
        case all = "All"
        case today = "Today"
        case overdue = "Overdue"
        case done = "Done"
    }

    var filteredTasks: [BPTask] {
        switch filter {
        case .all: return tasksVM.tasks
        case .today: return tasksVM.todayTasks
        case .overdue: return tasksVM.overdueTasks
        case .done: return tasksVM.doneTasks
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Tasks")
                                    .font(BPFont.display(24))
                                    .foregroundColor(.textPrimary)
                                Text("\(tasksVM.pendingTasks.count) pending · \(tasksVM.overdueTasks.count) overdue")
                                    .font(BPFont.caption(13))
                                    .foregroundColor(tasksVM.overdueTasks.isEmpty ? .textMuted : .statusErr)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 16)

                        // Filters
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(TaskFilter.allCases, id: \.self) { f in
                                    TaskFilterChip(label: f.rawValue, badge: badgeCount(f), isSelected: filter == f) {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            filter = f
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 8)

                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 10) {
                            ForEach(filteredTasks) { task in
                                TaskRowCard(task: task)
                                    .padding(.horizontal, 16)
                                    .onTapGesture { selectedTask = task }
                            }
                            if filteredTasks.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "checkmark.circle")
                                        .font(.system(size: 44))
                                        .foregroundColor(.textMuted)
                                    Text(filter == .done ? "No completed tasks" : "No tasks here")
                                        .font(BPFont.heading(18))
                                        .foregroundColor(.textSecondary)
                                }
                                .padding(.top, 50)
                            }
                            Color.clear.frame(height: 90)
                        }
                        .padding(.top, 4)
                    }
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: { showAddTask = true }) {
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
        .sheet(isPresented: $showAddTask) { AddTaskView() }
        .sheet(item: $selectedTask) { task in TaskDetailView(task: task) }
    }

    func badgeCount(_ f: TaskFilter) -> Int {
        switch f {
        case .all: return tasksVM.tasks.count
        case .today: return tasksVM.todayTasks.count
        case .overdue: return tasksVM.overdueTasks.count
        case .done: return tasksVM.doneTasks.count
        }
    }
}

struct TaskFilterChip: View {
    let label: String
    let badge: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(label)
                    .font(BPFont.caption(13))
                if badge > 0 {
                    Text("\(badge)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(isSelected ? .bgPrimary : .textMuted)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color.bgPrimary.opacity(0.3) : Color.separator)
                        .cornerRadius(8)
                }
            }
            .foregroundColor(isSelected ? .bgPrimary : .textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentY : Color.cardBg)
            .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

struct TaskRowCard: View {
    @EnvironmentObject var tasksVM: TasksViewModel
    let task: BPTask
    @State private var pressed = false

    var body: some View {
        HStack(spacing: 14) {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    if task.status == .done {
                        tasksVM.markTodo(task)
                    } else {
                        tasksVM.markDone(task)
                    }
                }
            }) {
                Image(systemName: task.status == .done ? "checkmark.circle.fill" : (task.isOverdue ? "exclamationmark.circle.fill" : "circle"))
                    .font(.system(size: 22))
                    .foregroundColor(task.status == .done ? .statusOk : (task.isOverdue ? .statusErr : .textMuted))
            }
            .buttonStyle(PlainButtonStyle())

            VStack(alignment: .leading, spacing: 5) {
                Text(task.title)
                    .font(BPFont.heading(15))
                    .foregroundColor(task.status == .done ? .textMuted : .textPrimary)
                    .strikethrough(task.status == .done)
                HStack(spacing: 8) {
                    if let due = task.dueDate {
                        Label(due.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                            .font(BPFont.caption(11))
                            .foregroundColor(task.isOverdue ? .statusErr : .textMuted)
                    }
                    if !task.notes.isEmpty {
                        Image(systemName: "text.alignleft")
                            .font(.system(size: 10))
                            .foregroundColor(.textMuted)
                    }
                }
            }

            Spacer()

            StatusBadgeStr(label: task.priority.rawValue, color: task.priority.color)
        }
        .padding(14)
        .background(Color.cardBg)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(task.isOverdue ? Color.statusErr.opacity(0.4) : Color.separator, lineWidth: 0.5)
        )
        .scaleEffect(pressed ? 0.97 : 1.0)
        .pressEvents(onPress: { pressed = true }, onRelease: { pressed = false })
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: pressed)
    }
}

// MARK: - Add Task
struct AddTaskView: View {
    @EnvironmentObject var tasksVM: TasksViewModel
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @Environment(\.presentationMode) var presentationMode

    @State private var title = ""
    @State private var notes = ""
    @State private var priority: TaskPriority = .medium
    @State private var hasDueDate = false
    @State private var dueDate = Date().addingTimeInterval(24*3600)
    @State private var showConfirmation = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        BPTextField(label: "Task Title", text: $title, placeholder: "e.g. Renew building permit")
                        BPTextEditor(label: "Notes", text: $notes)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Priority")
                                .font(BPFont.caption(12))
                                .foregroundColor(.textMuted)
                            HStack(spacing: 10) {
                                ForEach(TaskPriority.allCases, id: \.self) { p in
                                    Button(action: { priority = p }) {
                                        Text(p.rawValue)
                                            .font(BPFont.caption(13))
                                            .foregroundColor(priority == p ? .bgPrimary : p.color)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(priority == p ? p.color : p.color.opacity(0.1))
                                            .cornerRadius(10)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }

                        BPCard {
                            VStack(spacing: 10) {
                                Toggle(isOn: $hasDueDate.animation()) {
                                    Text("Set Due Date")
                                        .font(BPFont.body(14))
                                        .foregroundColor(.textPrimary)
                                }
                                .tint(.accentY)
                                if hasDueDate {
                                    DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
                                        .font(BPFont.body(14))
                                        .foregroundColor(.textPrimary)
                                        .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                            }
                        }

                        BPPrimaryButton(title: "Save Task", icon: "checkmark") {
                            guard !title.isEmpty else { return }
                            let task = BPTask(title: title, notes: notes, priority: priority, status: .todo, dueDate: hasDueDate ? dueDate : nil)
                            tasksVM.addTask(task)
                            projectsVM.logHistory("Created", entityType: "Task", name: title)
                            withAnimation { showConfirmation = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                presentationMode.wrappedValue.dismiss()
                            }
                        }
                        Color.clear.frame(height: 20)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Add Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.textMuted)
                }
            }
        }
        .overlay(
            Group {
                if showConfirmation {
                    ConfirmationToast(message: "Task added!")
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: showConfirmation),
            alignment: .top
        )
    }
}

// MARK: - Task Detail
struct TaskDetailView: View {
    @EnvironmentObject var tasksVM: TasksViewModel
    @Environment(\.presentationMode) var presentationMode
    let task: BPTask
    @State private var showEdit = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                VStack(spacing: 16) {
                    BPCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(task.title)
                                    .font(BPFont.heading(18))
                                    .foregroundColor(.textPrimary)
                                Spacer()
                                StatusBadgeStr(label: task.priority.rawValue, color: task.priority.color)
                            }
                            if !task.notes.isEmpty {
                                Text(task.notes)
                                    .font(BPFont.body(14))
                                    .foregroundColor(.textSecondary)
                            }
                            if let due = task.dueDate {
                                HStack {
                                    Image(systemName: "calendar")
                                        .foregroundColor(task.isOverdue ? .statusErr : .accentB)
                                    Text(due.formatted(date: .complete, time: .omitted))
                                        .font(BPFont.body(14))
                                        .foregroundColor(task.isOverdue ? .statusErr : .textSecondary)
                                }
                            }
                            StatusBadgeStr(label: task.status.rawValue, color: task.isOverdue ? .statusErr : .accentB)
                        }
                    }

                    if task.status != .done {
                        BPPrimaryButton(title: "Mark as Done", icon: "checkmark.circle.fill") {
                            tasksVM.markDone(task)
                            presentationMode.wrappedValue.dismiss()
                        }
                    } else {
                        BPSecondaryButton(title: "Mark as To Do", icon: "arrow.counterclockwise") {
                            tasksVM.markTodo(task)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }

                    BPSecondaryButton(title: "Edit Task", icon: "pencil") {
                        showEdit = true
                    }

                    BPDangerButton(title: "Delete Task") {
                        tasksVM.deleteTask(task)
                        presentationMode.wrappedValue.dismiss()
                    }

                    Spacer()
                }
                .padding(16)
            }
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.accentY)
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            EditTaskView(task: task)
        }
    }
}

struct EditTaskView: View {
    @EnvironmentObject var tasksVM: TasksViewModel
    @Environment(\.presentationMode) var presentationMode
    let task: BPTask

    @State private var title: String
    @State private var notes: String
    @State private var priority: TaskPriority
    @State private var hasDueDate: Bool
    @State private var dueDate: Date

    init(task: BPTask) {
        self.task = task
        _title = State(initialValue: task.title)
        _notes = State(initialValue: task.notes)
        _priority = State(initialValue: task.priority)
        _hasDueDate = State(initialValue: task.dueDate != nil)
        _dueDate = State(initialValue: task.dueDate ?? Date().addingTimeInterval(24*3600))
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                VStack(spacing: 20) {
                    BPTextField(label: "Title", text: $title)
                    BPTextEditor(label: "Notes", text: $notes)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Priority")
                            .font(BPFont.caption(12))
                            .foregroundColor(.textMuted)
                        HStack(spacing: 10) {
                            ForEach(TaskPriority.allCases, id: \.self) { p in
                                Button(action: { priority = p }) {
                                    Text(p.rawValue)
                                        .font(BPFont.caption(13))
                                        .foregroundColor(priority == p ? .bgPrimary : p.color)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(priority == p ? p.color : p.color.opacity(0.1))
                                        .cornerRadius(10)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    BPCard {
                        VStack(spacing: 10) {
                            Toggle(isOn: $hasDueDate.animation()) {
                                Text("Due Date")
                                    .font(BPFont.body(14))
                                    .foregroundColor(.textPrimary)
                            }
                            .tint(.accentY)
                            if hasDueDate {
                                DatePicker("Date", selection: $dueDate, displayedComponents: .date)
                                    .font(BPFont.body(14))
                                    .foregroundColor(.textPrimary)
                            }
                        }
                    }

                    BPPrimaryButton(title: "Save Changes") {
                        var updated = task
                        updated.title = title
                        updated.notes = notes
                        updated.priority = priority
                        updated.dueDate = hasDueDate ? dueDate : nil
                        tasksVM.updateTask(updated)
                        presentationMode.wrappedValue.dismiss()
                    }
                    Spacer()
                }
                .padding(16)
            }
            .navigationTitle("Edit Task")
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
