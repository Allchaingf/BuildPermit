import SwiftUI
import Combine

class DocumentsViewModel: ObservableObject {
    @Published var documents: [BPDocument] = []
    @Published var checklistItems: [BPChecklistItem] = []
    @Published var calendarEvents: [CalendarEvent] = []

    private let docsKey = "bp_documents"
    private let checklistKey = "bp_checklist"
    private let eventsKey = "bp_events"

    init() {
        load()
        if documents.isEmpty { seedData() }
    }

    // MARK: - Documents CRUD
    func addDocument(_ doc: BPDocument) {
        var d = doc
        d.createdAt = Date()
        d.updatedAt = Date()
        documents.insert(d, at: 0)
        if let expiry = d.expiryDate {
            let event = CalendarEvent(title: "Expires: \(d.title)", date: expiry, type: .deadline, documentId: d.id)
            calendarEvents.append(event)
            saveEvents()
        }
        save()
    }

    func updateDocument(_ doc: BPDocument) {
        if let idx = documents.firstIndex(where: { $0.id == doc.id }) {
            var d = doc
            d.updatedAt = Date()
            documents[idx] = d
            save()
        }
    }

    func deleteDocument(_ doc: BPDocument) {
        documents.removeAll { $0.id == doc.id }
        calendarEvents.removeAll { $0.documentId == doc.id }
        save()
        saveEvents()
    }

    func duplicateDocument(_ doc: BPDocument) {
        var newDoc = doc
        newDoc.id = UUID()
        newDoc.title = doc.title + " (Copy)"
        newDoc.createdAt = Date()
        newDoc.updatedAt = Date()
        documents.insert(newDoc, at: 0)
        save()
    }

    // MARK: - Filtering
    func documents(category: DocumentCategory?) -> [BPDocument] {
        guard let cat = category else { return documents }
        return documents.filter { $0.category == cat }
    }

    func documents(for projectId: UUID) -> [BPDocument] {
        documents.filter { $0.projectId == projectId }
    }

    var expiringSoon: [BPDocument] {
        documents.filter { $0.computedStatus == .expiringSoon }
    }

    var expired: [BPDocument] {
        documents.filter { $0.computedStatus == .expired }
    }

    var permits: [BPDocument] { documents.filter { $0.category == .permit } }
    var contracts: [BPDocument] { documents.filter { $0.category == .contract } }
    var warranties: [BPDocument] { documents.filter { $0.category == .warranty } }
    var receipts: [BPDocument] { documents.filter { $0.category == .receipt } }

    // MARK: - Checklist
    func addChecklistItem(_ item: BPChecklistItem) {
        checklistItems.append(item)
        saveChecklist()
    }

    func toggleChecklistItem(_ item: BPChecklistItem) {
        if let idx = checklistItems.firstIndex(where: { $0.id == item.id }) {
            checklistItems[idx].isChecked.toggle()
            saveChecklist()
        }
    }

    func deleteChecklistItem(_ item: BPChecklistItem) {
        checklistItems.removeAll { $0.id == item.id }
        saveChecklist()
    }

    var checklistProgress: Double {
        guard !checklistItems.isEmpty else { return 0 }
        let done = checklistItems.filter { $0.isChecked }.count
        return Double(done) / Double(checklistItems.count)
    }

    // MARK: - Calendar Events
    func addEvent(_ event: CalendarEvent) {
        calendarEvents.append(event)
        saveEvents()
    }

    func deleteEvent(_ event: CalendarEvent) {
        calendarEvents.removeAll { $0.id == event.id }
        saveEvents()
    }

    func events(for date: Date) -> [CalendarEvent] {
        let cal = Calendar.current
        return calendarEvents.filter { cal.isDate($0.date, inSameDayAs: date) }
    }

    // MARK: - Persistence
    func save() {
        if let data = try? JSONEncoder().encode(documents) {
            UserDefaults.standard.set(data, forKey: docsKey)
        }
    }

    func saveChecklist() {
        if let data = try? JSONEncoder().encode(checklistItems) {
            UserDefaults.standard.set(data, forKey: checklistKey)
        }
    }

    func saveEvents() {
        if let data = try? JSONEncoder().encode(calendarEvents) {
            UserDefaults.standard.set(data, forKey: eventsKey)
        }
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: docsKey),
           let decoded = try? JSONDecoder().decode([BPDocument].self, from: data) {
            documents = decoded
        }
        if let data = UserDefaults.standard.data(forKey: checklistKey),
           let decoded = try? JSONDecoder().decode([BPChecklistItem].self, from: data) {
            checklistItems = decoded
        }
        if let data = UserDefaults.standard.data(forKey: eventsKey),
           let decoded = try? JSONDecoder().decode([CalendarEvent].self, from: data) {
            calendarEvents = decoded
        }
    }

    func seedData() {
        let doc1 = BPDocument(title: "Building Permit #2024-A", category: .permit, status: .active,
            issueDate: Date().addingTimeInterval(-60*24*3600),
            expiryDate: Date().addingTimeInterval(20*24*3600), // expiring soon
            value: "$450", notes: "Main building permit for renovation")
        let doc2 = BPDocument(title: "General Contractor Agreement", category: .contract, status: .active,
            issueDate: Date().addingTimeInterval(-45*24*3600),
            expiryDate: Date().addingTimeInterval(120*24*3600),
            value: "$28,000", notes: "Full renovation contract")
        let doc3 = BPDocument(title: "Electrical Work Permit", category: .permit, status: .active,
            issueDate: Date().addingTimeInterval(-30*24*3600),
            expiryDate: Date().addingTimeInterval(60*24*3600),
            value: "$120")
        let doc4 = BPDocument(title: "Tile Warranty", category: .warranty, status: .active,
            issueDate: Date().addingTimeInterval(-15*24*3600),
            expiryDate: Date().addingTimeInterval(3*365*24*3600),
            value: "", notes: "10-year tile warranty")
        documents = [doc1, doc2, doc3, doc4]

        let checks = [
            BPChecklistItem(title: "Building Permit Obtained", isChecked: true, category: .permit),
            BPChecklistItem(title: "Electrical Permit Obtained", isChecked: true, category: .permit),
            BPChecklistItem(title: "Plumbing Permit", isChecked: false, category: .permit),
            BPChecklistItem(title: "Contractor Agreement Signed", isChecked: true, category: .contract),
            BPChecklistItem(title: "Insurance Certificate", isChecked: false, category: .insurance),
        ]
        checklistItems = checks
        save()
        saveChecklist()

        let now = Date()
        let cal = Calendar.current
        let event1 = CalendarEvent(title: "Permit Expires", date: Date().addingTimeInterval(20*24*3600), type: .deadline, documentId: doc1.id)
        let event2 = CalendarEvent(title: "Inspection Scheduled", date: cal.date(byAdding: .day, value: 7, to: now)!, type: .inspection)
        calendarEvents = [event1, event2]
        saveEvents()
    }
}
