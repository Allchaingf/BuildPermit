import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var projects: [Project] = []
    @Published var documents: [Document] = []
    @Published var tasks: [AppTask] = []
    @Published var photos: [PhotoRecord] = []
    @Published var calendarEvents: [CalendarEvent] = []
    @Published var notifications: [AppNotification] = []
    @Published var historyRecords: [HistoryRecord] = []

    @AppStorage("themeMode") var themeMode = "dark"
    @AppStorage("currency") var currency = "USD"
    @AppStorage("units") var units = "metric"

    init() {
        loadAll()
        if projects.isEmpty { seedDemoData() }
    }

    // MARK: - Persistence
    private let projectsKey = "bp_projects"
    private let documentsKey = "bp_documents"
    private let tasksKey = "bp_tasks"
    private let photosKey = "bp_photos"
    private let eventsKey = "bp_events"
    private let notificationsKey = "bp_notifications"
    private let historyKey = "bp_history"

    func loadAll() {
        if let data = UserDefaults.standard.data(forKey: projectsKey),
           let decoded = try? JSONDecoder().decode([Project].self, from: data) {
            projects = decoded
        }
        if let data = UserDefaults.standard.data(forKey: documentsKey),
           let decoded = try? JSONDecoder().decode([Document].self, from: data) {
            documents = decoded
        }
        if let data = UserDefaults.standard.data(forKey: tasksKey),
           let decoded = try? JSONDecoder().decode([AppTask].self, from: data) {
            tasks = decoded
        }
        if let data = UserDefaults.standard.data(forKey: photosKey),
           let decoded = try? JSONDecoder().decode([PhotoRecord].self, from: data) {
            photos = decoded
        }
        if let data = UserDefaults.standard.data(forKey: eventsKey),
           let decoded = try? JSONDecoder().decode([CalendarEvent].self, from: data) {
            calendarEvents = decoded
        }
        if let data = UserDefaults.standard.data(forKey: notificationsKey),
           let decoded = try? JSONDecoder().decode([AppNotification].self, from: data) {
            notifications = decoded
        }
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([HistoryRecord].self, from: data) {
            historyRecords = decoded
        }
    }

    func saveProjects() {
        if let encoded = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(encoded, forKey: projectsKey)
        }
    }

    func saveDocuments() {
        if let encoded = try? JSONEncoder().encode(documents) {
            UserDefaults.standard.set(encoded, forKey: documentsKey)
        }
    }

    func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: tasksKey)
        }
    }

    func savePhotos() {
        if let encoded = try? JSONEncoder().encode(photos) {
            UserDefaults.standard.set(encoded, forKey: photosKey)
        }
    }

    func saveEvents() {
        if let encoded = try? JSONEncoder().encode(calendarEvents) {
            UserDefaults.standard.set(encoded, forKey: eventsKey)
        }
    }

    func saveNotifications() {
        if let encoded = try? JSONEncoder().encode(notifications) {
            UserDefaults.standard.set(encoded, forKey: notificationsKey)
        }
    }

    func saveHistory() {
        if let encoded = try? JSONEncoder().encode(historyRecords) {
            UserDefaults.standard.set(encoded, forKey: historyKey)
        }
    }

    // MARK: - Project Actions
    func addProject(_ project: Project) {
        projects.append(project)
        saveProjects()
        addHistory(action: "created", itemType: "Project", itemName: project.name)
    }

    func updateProject(_ project: Project) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            projects[idx] = project
            saveProjects()
            addHistory(action: "updated", itemType: "Project", itemName: project.name)
        }
    }

    func archiveProject(_ id: UUID) {
        if let idx = projects.firstIndex(where: { $0.id == id }) {
            projects[idx].status = .archived
            saveProjects()
        }
    }

    func deleteProject(_ id: UUID) {
        projects.removeAll { $0.id == id }
        saveProjects()
    }

    // MARK: - Document Actions
    func addDocument(_ doc: Document) {
        documents.append(doc)
        saveDocuments()
        addHistory(action: "created", itemType: "Document", itemName: doc.title)
    }

    func updateDocument(_ doc: Document) {
        if let idx = documents.firstIndex(where: { $0.id == doc.id }) {
            documents[idx] = doc
            saveDocuments()
        }
    }

    func deleteDocument(_ id: UUID) {
        documents.removeAll { $0.id == id }
        saveDocuments()
    }

    func documentsExpiringSoon() -> [Document] {
        let soon = Date().addingTimeInterval(7 * 24 * 3600)
        return documents.filter {
            if let exp = $0.expiryDate { return exp < soon && exp > Date() }
            return false
        }
    }

    func expiredDocuments() -> [Document] {
        return documents.filter {
            if let exp = $0.expiryDate { return exp < Date() }
            return false
        }
    }

    // MARK: - Task Actions
    func addTask(_ task: AppTask) {
        tasks.append(task)
        saveTasks()
        addHistory(action: "created", itemType: "Task", itemName: task.title)
    }

    func updateTask(_ task: AppTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx] = task
            saveTasks()
        }
    }

    func completeTask(_ id: UUID) {
        if let idx = tasks.firstIndex(where: { $0.id == id }) {
            tasks[idx].isCompleted = true
            tasks[idx].completedAt = Date()
            saveTasks()
            addHistory(action: "completed", itemType: "Task", itemName: tasks[idx].title)
        }
    }

    func deleteTask(_ id: UUID) {
        tasks.removeAll { $0.id == id }
        saveTasks()
    }

    func overdueTasks() -> [AppTask] {
        tasks.filter { !$0.isCompleted && $0.dueDate < Date() }
    }

    func todayTasks() -> [AppTask] {
        let cal = Calendar.current
        return tasks.filter {
            !$0.isCompleted && cal.isDateInToday($0.dueDate)
        }
    }

    // MARK: - Photo Actions
    func addPhoto(_ photo: PhotoRecord) {
        photos.append(photo)
        savePhotos()
    }

    func deletePhoto(_ id: UUID) {
        photos.removeAll { $0.id == id }
        savePhotos()
    }

    // MARK: - Event Actions
    func addEvent(_ event: CalendarEvent) {
        calendarEvents.append(event)
        saveEvents()
    }

    func deleteEvent(_ id: UUID) {
        calendarEvents.removeAll { $0.id == id }
        saveEvents()
    }

    // MARK: - History
    func addHistory(action: String, itemType: String, itemName: String) {
        let record = HistoryRecord(id: UUID(), action: action, itemType: itemType, itemName: itemName, date: Date())
        historyRecords.insert(record, at: 0)
        if historyRecords.count > 200 { historyRecords = Array(historyRecords.prefix(200)) }
        saveHistory()
    }

    // MARK: - Demo Data
    private func seedDemoData() {
        let p1 = Project(id: UUID(), name: "Apartment Renovation", objectType: "Residential", address: "123 Main St, Apt 4B", startDate: Date().addingTimeInterval(-30 * 86400), status: .active, notes: "Full renovation including kitchen and bathrooms", rooms: [
            Room(id: UUID(), name: "Kitchen", floor: 1, area: 18.5, status: .inProgress, notes: "Complete remodel"),
            Room(id: UUID(), name: "Living Room", floor: 1, area: 32.0, status: .planned, notes: "Flooring replacement"),
            Room(id: UUID(), name: "Bathroom", floor: 1, area: 8.0, status: .done, notes: "Completed tiling")
        ])
        let p2 = Project(id: UUID(), name: "Office Fit-Out", objectType: "Commercial", address: "45 Business Ave", startDate: Date().addingTimeInterval(-10 * 86400), status: .active, notes: "Open plan office design", rooms: [
            Room(id: UUID(), name: "Main Hall", floor: 1, area: 120.0, status: .planned, notes: "")
        ])
        projects = [p1, p2]
        saveProjects()

        let d1 = Document(id: UUID(), title: "Building Permit #2024-01", projectId: p1.id, category: .permit, dateAdded: Date().addingTimeInterval(-20 * 86400), expiryDate: Date().addingTimeInterval(5 * 86400), notes: "Main structural permit", status: .active)
        let d2 = Document(id: UUID(), title: "Contractor Agreement - AlphaBuild", projectId: p1.id, category: .contract, dateAdded: Date().addingTimeInterval(-25 * 86400), expiryDate: Date().addingTimeInterval(60 * 86400), notes: "Main contractor contract", status: .active)
        let d3 = Document(id: UUID(), title: "Appliance Warranty - Bosch", projectId: p1.id, category: .warranty, dateAdded: Date().addingTimeInterval(-5 * 86400), expiryDate: Date().addingTimeInterval(365 * 86400), notes: "Refrigerator warranty", status: .active)
        let d4 = Document(id: UUID(), title: "Material Receipt - Tiles", projectId: p1.id, category: .receipt, dateAdded: Date().addingTimeInterval(-15 * 86400), expiryDate: nil, notes: "€1,200 tile purchase", status: .active)
        let d5 = Document(id: UUID(), title: "Fire Safety Cert", projectId: p2.id, category: .permit, dateAdded: Date().addingTimeInterval(-8 * 86400), expiryDate: Date().addingTimeInterval(-2 * 86400), notes: "EXPIRED - renew immediately", status: .expired)
        documents = [d1, d2, d3, d4, d5]
        saveDocuments()

        let t1 = AppTask(id: UUID(), title: "Renew fire safety cert", projectId: p2.id, dueDate: Date().addingTimeInterval(1 * 86400), priority: .high, isCompleted: false, notes: "Contact city office", completedAt: nil)
        let t2 = AppTask(id: UUID(), title: "Submit permit extension", projectId: p1.id, dueDate: Date().addingTimeInterval(3 * 86400), priority: .high, isCompleted: false, notes: "", completedAt: nil)
        let t3 = AppTask(id: UUID(), title: "Photo document plumbing work", projectId: p1.id, dueDate: Date(), priority: .medium, isCompleted: false, notes: "", completedAt: nil)
        let t4 = AppTask(id: UUID(), title: "Review contractor invoice", projectId: p1.id, dueDate: Date().addingTimeInterval(-1 * 86400), priority: .medium, isCompleted: false, notes: "", completedAt: nil)
        tasks = [t1, t2, t3, t4]
        saveTasks()

        let e1 = CalendarEvent(id: UUID(), title: "Permit Expiry", date: Date().addingTimeInterval(5 * 86400), type: .deadline, projectId: p1.id, notes: "Building permit expires")
        let e2 = CalendarEvent(id: UUID(), title: "Contractor Site Visit", date: Date().addingTimeInterval(2 * 86400), type: .check, projectId: p1.id, notes: "AlphaBuild weekly check")
        calendarEvents = [e1, e2]
        saveEvents()

        addHistory(action: "created", itemType: "Project", itemName: p1.name)
        addHistory(action: "created", itemType: "Project", itemName: p2.name)
    }
}
