import SwiftUI
import Combine

class TasksViewModel: ObservableObject {
    @Published var tasks: [BPTask] = []
    private let tasksKey = "bp_tasks"

    init() {
        load()
        if tasks.isEmpty { seedData() }
    }

    func addTask(_ task: BPTask) {
        var t = task
        t.createdAt = Date()
        tasks.insert(t, at: 0)
        save()
    }

    func updateTask(_ task: BPTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx] = task
            save()
        }
    }

    func deleteTask(_ task: BPTask) {
        tasks.removeAll { $0.id == task.id }
        save()
    }

    func markDone(_ task: BPTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx].status = .done
            tasks[idx].completedAt = Date()
            save()
        }
    }

    func markTodo(_ task: BPTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx].status = .todo
            tasks[idx].completedAt = nil
            save()
        }
    }

    var todayTasks: [BPTask] {
        let cal = Calendar.current
        return tasks.filter { t in
            guard let due = t.dueDate else { return false }
            return cal.isDateInToday(due) && t.status != .done
        }
    }

    var overdueTasks: [BPTask] {
        tasks.filter { $0.isOverdue }
    }

    var doneTasks: [BPTask] {
        tasks.filter { $0.status == .done }
    }

    var pendingTasks: [BPTask] {
        tasks.filter { $0.status != .done }
    }

    func save() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: tasksKey)
        }
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: tasksKey),
           let decoded = try? JSONDecoder().decode([BPTask].self, from: data) {
            tasks = decoded
        }
    }

    func seedData() {
        let t1 = BPTask(title: "Renew building permit", notes: "Permit expires in 20 days", priority: .high, status: .todo, dueDate: Date().addingTimeInterval(18*24*3600))
        let t2 = BPTask(title: "Sign plumbing contract", priority: .medium, status: .todo, dueDate: Date().addingTimeInterval(3*24*3600))
        let t3 = BPTask(title: "Schedule electrical inspection", priority: .medium, status: .todo, dueDate: Calendar.current.startOfDay(for: Date()))
        let t4 = BPTask(title: "Collect contractor receipts", priority: .low, status: .done, dueDate: Date().addingTimeInterval(-5*24*3600))
        tasks = [t1, t2, t3, t4]
        save()
    }
}
