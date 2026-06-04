import SwiftUI

// MARK: - Project
struct Project: Identifiable, Codable {
    var id: UUID
    var name: String
    var objectType: String
    var address: String
    var startDate: Date
    var status: ProjectStatus
    var notes: String
    var rooms: [Room]

    var updatedAt: Date = Date()

    var progressPercent: Double {
        guard !rooms.isEmpty else { return 0 }
        let done = rooms.filter { $0.status == .done }.count
        return Double(done) / Double(rooms.count)
    }
}

enum ProjectStatus: String, Codable, CaseIterable {
    case active = "Active"
    case paused = "Paused"
    case completed = "Completed"
    case archived = "Archived"

    var color: Color {
        switch self {
        case .active: return .bpGreen
        case .paused: return .bpYellow
        case .completed: return .bpBlue
        case .archived: return .bpInactive
        }
    }
}

// MARK: - Room
struct Room: Identifiable, Codable {
    var id: UUID
    var name: String
    var floor: Int
    var area: Double
    var status: RoomStatus
    var notes: String
    var photoData: Data?
}

enum RoomStatus: String, Codable, CaseIterable {
    case planned = "Planned"
    case inProgress = "In Progress"
    case done = "Done"

    var color: Color {
        switch self {
        case .planned: return .bpBlue
        case .inProgress: return .bpOrange
        case .done: return .bpGreen
        }
    }
}

// MARK: - Document
struct Document: Identifiable, Codable {
    var id: UUID
    var title: String
    var projectId: UUID?
    var category: DocumentCategory
    var dateAdded: Date
    var expiryDate: Date?
    var notes: String
    var status: DocumentStatus
    var fileData: Data?

    var daysUntilExpiry: Int? {
        guard let exp = expiryDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: exp).day
    }

    var isExpiringSoon: Bool {
        guard let days = daysUntilExpiry else { return false }
        return days >= 0 && days <= 7
    }

    var isExpired: Bool {
        guard let exp = expiryDate else { return false }
        return exp < Date()
    }
}

enum DocumentCategory: String, Codable, CaseIterable {
    case permit = "Permit"
    case contract = "Contract"
    case warranty = "Warranty"
    case receipt = "Receipt"
    case other = "Other"

    var icon: String {
        switch self {
        case .permit: return "doc.badge.checkmark"
        case .contract: return "signature"
        case .warranty: return "shield.checkered"
        case .receipt: return "receipt"
        case .other: return "doc.text"
        }
    }

    var color: Color {
        switch self {
        case .permit: return .bpYellow
        case .contract: return .bpBlue
        case .warranty: return .bpGreen
        case .receipt: return .bpOrange
        case .other: return .bpInactive
        }
    }
}

enum DocumentStatus: String, Codable, CaseIterable {
    case active = "Active"
    case expired = "Expired"
    case pending = "Pending"
    case archived = "Archived"

    var color: Color {
        switch self {
        case .active: return .bpGreen
        case .expired: return .bpRed
        case .pending: return .bpYellow
        case .archived: return .bpInactive
        }
    }
}

// MARK: - Task
struct AppTask: Identifiable, Codable {
    var id: UUID
    var title: String
    var projectId: UUID?
    var dueDate: Date
    var priority: TaskPriority
    var isCompleted: Bool
    var notes: String
    var completedAt: Date?

    var isOverdue: Bool { !isCompleted && dueDate < Date() }
}

enum TaskPriority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var color: Color {
        switch self {
        case .low: return .bpGreen
        case .medium: return .bpYellow
        case .high: return .bpRed
        }
    }
}

// MARK: - Photo Record
struct PhotoRecord: Identifiable, Codable {
    var id: UUID
    var projectId: UUID?
    var roomId: UUID?
    var category: PhotoCategory
    var date: Date
    var notes: String
    var imageData: Data?
}

enum PhotoCategory: String, Codable, CaseIterable {
    case before = "Before"
    case problem = "Problem"
    case progress = "Progress"
    case after = "After"

    var color: Color {
        switch self {
        case .before: return .bpBlue
        case .problem: return .bpRed
        case .progress: return .bpOrange
        case .after: return .bpGreen
        }
    }

    var icon: String {
        switch self {
        case .before: return "clock.arrow.circlepath"
        case .problem: return "exclamationmark.triangle"
        case .progress: return "arrow.triangle.2.circlepath"
        case .after: return "checkmark.seal"
        }
    }
}

// MARK: - Calendar Event
struct CalendarEvent: Identifiable, Codable {
    var id: UUID
    var title: String
    var date: Date
    var type: EventType
    var projectId: UUID?
    var notes: String
}

enum EventType: String, Codable, CaseIterable {
    case deadline = "Deadline"
    case check = "Check"
    case task = "Task"

    var icon: String {
        switch self {
        case .deadline: return "calendar.badge.exclamationmark"
        case .check: return "checkmark.circle"
        case .task: return "list.bullet"
        }
    }

    var color: Color {
        switch self {
        case .deadline: return .bpRed
        case .check: return .bpBlue
        case .task: return .bpYellow
        }
    }
}

// MARK: - Notification
struct AppNotification: Identifiable, Codable {
    var id: UUID
    var title: String
    var type: NotificationType
    var date: Date
    var isRead: Bool
    var relatedId: UUID?
}

enum NotificationType: String, Codable {
    case deadline = "Deadline"
    case warning = "Warning"
    case weeklyCheck = "Weekly Check"

    var icon: String {
        switch self {
        case .deadline: return "calendar.badge.exclamationmark"
        case .warning: return "exclamationmark.triangle.fill"
        case .weeklyCheck: return "checkmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .deadline: return .bpRed
        case .warning: return .bpYellow
        case .weeklyCheck: return .bpBlue
        }
    }
}

// MARK: - History
struct HistoryRecord: Identifiable, Codable {
    var id: UUID
    var action: String
    var itemType: String
    var itemName: String
    var date: Date
}

// MARK: - Colors Extension
extension Color {
    static let bpBackground = Color(hex: "0F172A")
    static let bpDeep = Color(hex: "111827")
    static let bpSoft = Color(hex: "1A1F2E")
    static let bpCard = Color(hex: "1E293B")
    static let bpCardHover = Color(hex: "263244")
    static let bpBorder = Color(hex: "334155")
    static let bpYellow = Color(hex: "FACC15")
    static let bpYellowActive = Color(hex: "EAB308")
    static let bpYellowLight = Color(hex: "FDE047")
    static let bpOrange = Color(hex: "F97316")
    static let bpOrangeLight = Color(hex: "FB923C")
    static let bpBlue = Color(hex: "3B82F6")
    static let bpBlueSoft = Color(hex: "60A5FA")
    static let bpGreen = Color(hex: "22C55E")
    static let bpRed = Color(hex: "EF4444")
    static let bpTextPrimary = Color(hex: "F8FAFC")
    static let bpTextSecondary = Color(hex: "CBD5E1")
    static let bpInactive = Color(hex: "64748B")

    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
