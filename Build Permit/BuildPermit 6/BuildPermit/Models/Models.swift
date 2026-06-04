import SwiftUI
import Foundation

// MARK: - Enums

enum DocumentCategory: String, CaseIterable, Codable {
    case permit = "Permit"
    case contract = "Contract"
    case warranty = "Warranty"
    case receipt = "Receipt"
    case insurance = "Insurance"
    case inspection = "Inspection"
    case other = "Other"

    var icon: String {
        switch self {
        case .permit: return "checkmark.seal.fill"
        case .contract: return "doc.text.fill"
        case .warranty: return "shield.fill"
        case .receipt: return "receipt.fill"
        case .insurance: return "umbrella.fill"
        case .inspection: return "magnifyingglass"
        case .other: return "folder.fill"
        }
    }

    var color: Color {
        switch self {
        case .permit: return .accentY
        case .contract: return .accentB
        case .warranty: return .statusOk
        case .receipt: return .accentO
        case .insurance: return .accentBSoft
        case .inspection: return .accentOSoft
        case .other: return .textMuted
        }
    }
}

enum DocumentStatus: String, CaseIterable, Codable {
    case active = "Active"
    case expiringSoon = "Expiring Soon"
    case expired = "Expired"
    case pending = "Pending"
    case completed = "Completed"

    var label: String { rawValue }

    var color: Color {
        switch self {
        case .active: return .statusOk
        case .expiringSoon: return .statusWarn
        case .expired: return .statusErr
        case .pending: return .accentB
        case .completed: return .textMuted
        }
    }
}

enum ProjectStatus: String, CaseIterable, Codable {
    case active = "Active"
    case paused = "Paused"
    case completed = "Completed"
    case archived = "Archived"

    var color: Color {
        switch self {
        case .active: return .statusOk
        case .paused: return .statusWarn
        case .completed: return .accentB
        case .archived: return .textMuted
        }
    }
}

enum ObjectType: String, CaseIterable, Codable {
    case apartment = "Apartment"
    case house = "House"
    case office = "Office"
    case commercial = "Commercial"
    case land = "Land"
    case other = "Other"
}

enum TaskPriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var color: Color {
        switch self {
        case .low: return .statusOk
        case .medium: return .statusWarn
        case .high: return .statusErr
        }
    }
}

enum TaskStatus: String, CaseIterable, Codable {
    case todo = "To Do"
    case inProgress = "In Progress"
    case done = "Done"
    case overdue = "Overdue"
}

// MARK: - Models

struct BPProject: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var objectType: ObjectType
    var address: String
    var startDate: Date
    var notes: String
    var status: ProjectStatus = .active
    var updatedAt: Date = Date()
    var progress: Double = 0.0
    var documentCount: Int = 0
    var taskCount: Int = 0
}

struct BPRoom: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID
    var name: String
    var floor: String
    var area: Double
    var notes: String
    var status: ProjectStatus = .active
    var recordCount: Int = 0
}

struct BPDocument: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID?
    var roomId: UUID?
    var title: String
    var category: DocumentCategory
    var status: DocumentStatus = .active
    var issueDate: Date = Date()
    var expiryDate: Date?
    var value: String = ""
    var notes: String = ""
    var reminderEnabled: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var hasPhoto: Bool = false

    var isExpiringSoon: Bool {
        guard let expiry = expiryDate else { return false }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: expiry).day ?? 0
        return days > 0 && days <= 30
    }

    var isExpired: Bool {
        guard let expiry = expiryDate else { return false }
        return expiry < Date()
    }

    var computedStatus: DocumentStatus {
        if isExpired { return .expired }
        if isExpiringSoon { return .expiringSoon }
        return status
    }
}

struct BPTask: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID?
    var title: String
    var notes: String = ""
    var priority: TaskPriority = .medium
    var status: TaskStatus = .todo
    var dueDate: Date?
    var createdAt: Date = Date()
    var completedAt: Date?

    var isOverdue: Bool {
        guard let due = dueDate, status != .done else { return false }
        return due < Date()
    }
}

struct BPChecklistItem: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var isChecked: Bool = false
    var category: DocumentCategory
}

struct CalendarEvent: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var date: Date
    var type: EventType
    var projectId: UUID?
    var documentId: UUID?
    var taskId: UUID?

    enum EventType: String, Codable {
        case deadline, task, inspection, reminder
    }
}

struct HistoryEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var action: String
    var entityType: String
    var entityName: String
    var date: Date = Date()
}
