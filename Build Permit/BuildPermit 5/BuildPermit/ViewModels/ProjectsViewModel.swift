import SwiftUI
import Combine

class ProjectsViewModel: ObservableObject {
    @Published var projects: [BPProject] = []
    @Published var rooms: [BPRoom] = []
    @Published var history: [HistoryEntry] = []

    private let projectsKey = "bp_projects"
    private let roomsKey = "bp_rooms"
    private let historyKey = "bp_history"

    init() {
        load()
        if projects.isEmpty { seedData() }
    }

    // MARK: - Projects CRUD
    func addProject(_ project: BPProject) {
        var p = project
        p.updatedAt = Date()
        projects.insert(p, at: 0)
        logHistory("Created", entityType: "Project", name: p.name)
        save()
    }

    func updateProject(_ project: BPProject) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            var p = project
            p.updatedAt = Date()
            projects[idx] = p
            logHistory("Updated", entityType: "Project", name: p.name)
            save()
        }
    }

    func deleteProject(_ project: BPProject) {
        projects.removeAll { $0.id == project.id }
        rooms.removeAll { $0.projectId == project.id }
        logHistory("Deleted", entityType: "Project", name: project.name)
        save()
    }

    func archiveProject(_ project: BPProject) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            projects[idx].status = .archived
            logHistory("Archived", entityType: "Project", name: project.name)
            save()
        }
    }

    // MARK: - Rooms CRUD
    func addRoom(_ room: BPRoom) {
        rooms.insert(room, at: 0)
        logHistory("Created", entityType: "Room", name: room.name)
        save()
    }

    func updateRoom(_ room: BPRoom) {
        if let idx = rooms.firstIndex(where: { $0.id == room.id }) {
            rooms[idx] = room
            save()
        }
    }

    func deleteRoom(_ room: BPRoom) {
        rooms.removeAll { $0.id == room.id }
        save()
    }

    func rooms(for projectId: UUID) -> [BPRoom] {
        rooms.filter { $0.projectId == projectId }
    }

    var activeProjects: [BPProject] {
        projects.filter { $0.status == .active }
    }

    // MARK: - History
    func logHistory(_ action: String, entityType: String, name: String) {
        let entry = HistoryEntry(action: action, entityType: entityType, entityName: name)
        history.insert(entry, at: 0)
        if history.count > 200 { history = Array(history.prefix(200)) }
        saveHistory()
    }

    // MARK: - Persistence
    func save() {
        if let data = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(data, forKey: projectsKey)
        }
        if let data = try? JSONEncoder().encode(rooms) {
            UserDefaults.standard.set(data, forKey: roomsKey)
        }
    }

    func saveHistory() {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: projectsKey),
           let decoded = try? JSONDecoder().decode([BPProject].self, from: data) {
            projects = decoded
        }
        if let data = UserDefaults.standard.data(forKey: roomsKey),
           let decoded = try? JSONDecoder().decode([BPRoom].self, from: data) {
            rooms = decoded
        }
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
            history = decoded
        }
    }

    func seedData() {
        let p1 = BPProject(name: "Apartment Renovation", objectType: .apartment, address: "Main St 12, Apt 4B", startDate: Date().addingTimeInterval(-30*24*3600), notes: "Full renovation of 3-room apartment", status: .active, progress: 0.45, documentCount: 5, taskCount: 3)
        let p2 = BPProject(name: "Office Refit", objectType: .office, address: "Business Park, Unit 7", startDate: Date().addingTimeInterval(-10*24*3600), notes: "Office interior refit", status: .active, progress: 0.2, documentCount: 2, taskCount: 1)
        projects = [p1, p2]

        let r1 = BPRoom(projectId: p1.id, name: "Living Room", floor: "1", area: 32.5, notes: "Main living area", status: .active, recordCount: 4)
        let r2 = BPRoom(projectId: p1.id, name: "Kitchen", floor: "1", area: 18.0, notes: "", status: .active, recordCount: 2)
        rooms = [r1, r2]
        save()
    }
}
