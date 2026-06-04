import SwiftUI

struct DocumentHubView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedCategory: DocumentCategory? = nil
    @State private var showAddDocument = false
    @State private var showSetReminder = false
    @State private var selectedDocument: Document?
    @State private var searchText = ""

    private var filteredDocuments: [Document] {
        var docs = appState.documents
        if let cat = selectedCategory { docs = docs.filter { $0.category == cat } }
        if !searchText.isEmpty {
            docs = docs.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }
        return docs.sorted { $0.dateAdded > $1.dateAdded }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.bpInactive)
                        TextField("Search documents...", text: $searchText)
                            .font(.system(size: 14))
                            .foregroundColor(.bpTextPrimary)
                            .accentColor(.bpYellow)
                    }
                    .padding(12)
                    .background(Color.bpCard)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)

                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryPill(label: "All", icon: "doc.text.fill", isSelected: selectedCategory == nil, color: .bpBlue) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedCategory = nil
                                }
                            }
                            ForEach(DocumentCategory.allCases, id: \.self) { cat in
                                CategoryPill(label: cat.rawValue, icon: cat.icon, isSelected: selectedCategory == cat, color: cat.color) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedCategory = selectedCategory == cat ? nil : cat
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 12)

                    // Stats bar
                    HStack(spacing: 12) {
                        DocStatChip(count: appState.expiredDocuments().count, label: "Expired", color: .bpRed)
                        DocStatChip(count: appState.documentsExpiringSoon().count, label: "Expiring", color: .bpOrange)
                        DocStatChip(count: appState.documents.filter { $0.status == .active }.count, label: "Active", color: .bpGreen)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)

                    // Document list
                    if filteredDocuments.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "doc.badge.plus")
                                .font(.system(size: 44))
                                .foregroundColor(.bpYellow)
                            Text("No documents")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.bpTextPrimary)
                            Text("Add your first permit, contract or warranty.")
                                .font(.system(size: 14))
                                .foregroundColor(.bpInactive)
                                .multilineTextAlignment(.center)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(filteredDocuments) { doc in
                                    DocumentCard(document: doc)
                                        .onTapGesture { selectedDocument = doc }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 120)
                        }
                    }
                }
                .padding(.top, 8)

                // FAB buttons
                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        Button {
                            showSetReminder = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "bell.fill")
                                Text("Reminder")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.bpTextPrimary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.bpCard)
                            .cornerRadius(20)
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.bpBorder, lineWidth: 1))
                        }

                        Button {
                            showAddDocument = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                    .font(.system(size: 14, weight: .bold))
                                Text("Add Document")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .foregroundColor(Color(hex: "0F172A"))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(Color.bpYellow)
                            .cornerRadius(20)
                            .shadow(color: Color.bpYellow.opacity(0.3), radius: 8)
                        }
                    }
                    .padding(.bottom, 90)
                }
            }
            .navigationTitle("Document Hub")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAddDocument) {
                AddDocumentView()
            }
            .sheet(isPresented: $showSetReminder) {
                SetReminderView()
            }
            .sheet(item: $selectedDocument) { doc in
                DocumentDetailView(document: doc)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct CategoryPill: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(isSelected ? Color(hex: "0F172A") : color)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? color : color.opacity(0.12))
            .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DocStatChip: View {
    let count: Int
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
            Text("\(count) \(label)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.bpTextSecondary)
        }
    }
}

struct DocumentCard: View {
    @EnvironmentObject var appState: AppState
    let document: Document

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(document.category.color.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: document.category.icon)
                    .font(.system(size: 22))
                    .foregroundColor(document.category.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(document.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.bpTextPrimary)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(document.category.rawValue)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(document.category.color)

                    if let days = document.daysUntilExpiry {
                        Text("•")
                            .foregroundColor(.bpInactive)
                        if document.isExpired {
                            Text("EXPIRED")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.bpRed)
                        } else if document.isExpiringSoon {
                            Text("Expires in \(days)d")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.bpOrange)
                        } else {
                            Text("Expires in \(days)d")
                                .font(.system(size: 11))
                                .foregroundColor(.bpInactive)
                        }
                    }
                }

                Text(document.dateAdded.formatted(.dateTime.month(.abbreviated).day().year()))
                    .font(.system(size: 11))
                    .foregroundColor(.bpInactive)
            }

            Spacer()

            StatusBadge(status: document.status.rawValue, color: document.status.color)
        }
        .padding(14)
        .background(Color.bpCard)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(document.isExpired ? Color.bpRed.opacity(0.3) :
                        document.isExpiringSoon ? Color.bpOrange.opacity(0.3) : Color.bpBorder, lineWidth: 1)
        )
    }
}

// MARK: - Document Detail
struct DocumentDetailView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let document: Document
    @State private var currentDoc: Document
    @State private var showEdit = false
    @State private var showDeleteAlert = false
    @State private var showCreateTask = false

    init(document: Document) {
        self.document = document
        _currentDoc = State(initialValue: document)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        // Category header
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(currentDoc.category.color.opacity(0.15))
                                    .frame(width: 60, height: 60)
                                Image(systemName: currentDoc.category.icon)
                                    .font(.system(size: 28))
                                    .foregroundColor(currentDoc.category.color)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(currentDoc.category.rawValue)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(currentDoc.category.color)
                                    .tracking(1)
                                Text(currentDoc.title)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.bpTextPrimary)
                            }
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.bpCard)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))

                        // Details
                        VStack(spacing: 12) {
                            DetailRow(label: "Status", value: currentDoc.status.rawValue, valueColor: currentDoc.status.color)
                            DetailRow(label: "Date Added", value: currentDoc.dateAdded.formatted(.dateTime.month().day().year()))
                            if let exp = currentDoc.expiryDate {
                                DetailRow(
                                    label: "Expiry Date",
                                    value: exp.formatted(.dateTime.month().day().year()),
                                    valueColor: currentDoc.isExpired ? .bpRed : currentDoc.isExpiringSoon ? .bpOrange : .bpTextPrimary
                                )
                            }
                            if !currentDoc.notes.isEmpty {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Notes")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(.bpInactive)
                                    Text(currentDoc.notes)
                                        .font(.system(size: 14))
                                        .foregroundColor(.bpTextSecondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14)
                                .background(Color.bpBackground)
                                .cornerRadius(10)
                            }
                        }
                        .padding(16)
                        .background(Color.bpCard)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))

                        // Actions
                        VStack(spacing: 10) {
                            Button {
                                showCreateTask = true
                            } label: {
                                Label("Create Task from Document", systemImage: "checkmark.circle.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.bpYellow)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color.bpYellow.opacity(0.12))
                                    .cornerRadius(14)
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.bpYellow.opacity(0.3), lineWidth: 1))
                            }

                            Button {
                                duplicateDocument()
                            } label: {
                                Label("Duplicate Document", systemImage: "doc.on.doc")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.bpBlue)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color.bpBlue.opacity(0.12))
                                    .cornerRadius(14)
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.bpBlue.opacity(0.3), lineWidth: 1))
                            }

                            Button {
                                showDeleteAlert = true
                            } label: {
                                Label("Delete Document", systemImage: "trash")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.bpRed)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color.bpRed.opacity(0.1))
                                    .cornerRadius(14)
                            }
                        }
                        .padding(.bottom, 30)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.bpYellow)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") { showEdit = true }
                        .foregroundColor(.bpYellow)
                }
            }
            .alert("Delete Document?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    appState.deleteDocument(currentDoc.id)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showEdit) {
                AddDocumentView(editDocument: currentDoc) { updated in
                    currentDoc = updated
                }
            }
            .sheet(isPresented: $showCreateTask) {
                AddTaskFromDocView(documentTitle: currentDoc.title)
            }
        }
    }

    private func duplicateDocument() {
        var dupe = currentDoc
        dupe.id = UUID()
        dupe.title = currentDoc.title + " (Copy)"
        dupe.dateAdded = Date()
        appState.addDocument(dupe)
        dismiss()
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var valueColor: Color = .bpTextPrimary

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.bpInactive)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(valueColor)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add Document
struct AddDocumentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var editDocument: Document?
    var onSave: ((Document) -> Void)?

    @State private var title = ""
    @State private var category: DocumentCategory = .permit
    @State private var dateAdded = Date()
    @State private var hasExpiry = false
    @State private var expiryDate = Date().addingTimeInterval(30 * 86400)
    @State private var notes = ""
    @State private var status: DocumentStatus = .active
    @State private var selectedProjectId: UUID? = nil
    @State private var showConfirmation = false

    init(editDocument: Document? = nil, onSave: ((Document) -> Void)? = nil) {
        self.editDocument = editDocument
        self.onSave = onSave
        if let d = editDocument {
            _title = State(initialValue: d.title)
            _category = State(initialValue: d.category)
            _dateAdded = State(initialValue: d.dateAdded)
            _hasExpiry = State(initialValue: d.expiryDate != nil)
            _expiryDate = State(initialValue: d.expiryDate ?? Date().addingTimeInterval(30 * 86400))
            _notes = State(initialValue: d.notes)
            _status = State(initialValue: d.status)
            _selectedProjectId = State(initialValue: d.projectId)
        }
    }

    private var isValid: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        BPTextField(label: "Title", placeholder: "e.g. Building Permit #2024-01", text: $title)

                        BPPicker(label: "Category", selection: Binding(
                            get: { category.rawValue },
                            set: { category = DocumentCategory(rawValue: $0) ?? .permit }
                        ), options: DocumentCategory.allCases.map { $0.rawValue })

                        BPPicker(label: "Status", selection: Binding(
                            get: { status.rawValue },
                            set: { status = DocumentStatus(rawValue: $0) ?? .active }
                        ), options: DocumentStatus.allCases.map { $0.rawValue })

                        // Project picker
                        if !appState.projects.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Project (Optional)")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.bpInactive)
                                Picker("", selection: Binding(
                                    get: { selectedProjectId?.uuidString ?? "none" },
                                    set: { val in
                                        selectedProjectId = val == "none" ? nil : UUID(uuidString: val)
                                    }
                                )) {
                                    Text("None").tag("none")
                                    ForEach(appState.projects) { p in
                                        Text(p.name).tag(p.id.uuidString)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .accentColor(.bpYellow)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14)
                                .background(Color.bpCard)
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Date Added")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.bpInactive)
                            DatePicker("", selection: $dateAdded, displayedComponents: .date)
                                .datePickerStyle(CompactDatePickerStyle())
                                .colorScheme(.dark)
                                .padding(14)
                                .background(Color.bpCard)
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Toggle(isOn: $hasExpiry) {
                                Text("Has Expiry Date")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.bpTextPrimary)
                            }
                            .toggleStyle(SwitchToggleStyle(tint: .bpYellow))
                            .padding(14)
                            .background(Color.bpCard)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))

                            if hasExpiry {
                                DatePicker("Expiry Date", selection: $expiryDate, displayedComponents: .date)
                                    .datePickerStyle(CompactDatePickerStyle())
                                    .foregroundColor(.bpTextPrimary)
                                    .colorScheme(.dark)
                                    .padding(14)
                                    .background(Color.bpCard)
                                    .cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                            }
                        }

                        BPTextArea(label: "Notes", placeholder: "Contract details, reference numbers...", text: $notes)

                        Button {
                            saveDocument()
                        } label: {
                            Text(editDocument != nil ? "Update Document" : "Save Document")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Color(hex: "0F172A"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(isValid ? Color.bpYellow : Color.bpBorder)
                                .cornerRadius(16)
                        }
                        .disabled(!isValid)

                        if editDocument == nil {
                            Button {
                                saveDocumentAndAnother()
                            } label: {
                                Text("Save & Add Another")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.bpYellow)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color.bpYellow.opacity(0.1))
                                    .cornerRadius(14)
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.bpYellow.opacity(0.3), lineWidth: 1))
                            }
                            .disabled(!isValid)
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 30)
                }

                if showConfirmation {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.bpGreen)
                            Text("Document saved!").font(.system(size: 15, weight: .semibold)).foregroundColor(.bpTextPrimary)
                        }
                        .padding(.horizontal, 20).padding(.vertical, 12)
                        .background(Color.bpCard).cornerRadius(20)
                        .shadow(color: .black.opacity(0.3), radius: 10)
                        .padding(.bottom, 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle(editDocument != nil ? "Edit Document" : "Add Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.bpYellow)
                }
            }
        }
    }

    private func makeDocument() -> Document {
        Document(
            id: editDocument?.id ?? UUID(),
            title: title.trimmingCharacters(in: .whitespaces),
            projectId: selectedProjectId,
            category: category,
            dateAdded: dateAdded,
            expiryDate: hasExpiry ? expiryDate : nil,
            notes: notes,
            status: status
        )
    }

    private func saveDocument() {
        guard isValid else { return }
        let doc = makeDocument()
        if editDocument != nil {
            appState.updateDocument(doc)
            onSave?(doc)
        } else {
            appState.addDocument(doc)
        }
        withAnimation { showConfirmation = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
    }

    private func saveDocumentAndAnother() {
        guard isValid else { return }
        appState.addDocument(makeDocument())
        withAnimation { showConfirmation = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation { showConfirmation = false }
            title = ""
            notes = ""
        }
    }
}

// MARK: - Set Reminder
struct SetReminderView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var reminderDate = Date().addingTimeInterval(86400)
    @State private var reminderTitle = ""
    @State private var selectedType: NotificationType = .deadline
    @State private var showResult = false
    @State private var resultMessage = ""

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 16) {
                    BPTextField(label: "Reminder Title", placeholder: "e.g. Permit renewal deadline", text: $reminderTitle)

                    BPPicker(label: "Type", selection: Binding(
                        get: { selectedType.rawValue },
                        set: { selectedType = NotificationType(rawValue: $0) ?? .deadline }
                    ), options: [NotificationType.deadline.rawValue, NotificationType.warning.rawValue, NotificationType.weeklyCheck.rawValue])

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Date & Time")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.bpInactive)
                        DatePicker("", selection: $reminderDate, in: Date()...)
                            .datePickerStyle(GraphicalDatePickerStyle())
                            .colorScheme(.dark)
                            .accentColor(.bpYellow)
                            .padding(14)
                            .background(Color.bpCard)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                    }

                    Spacer()

                    Button {
                        scheduleReminder()
                    } label: {
                        Text("Save Notifications")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color(hex: "0F172A"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(reminderTitle.isEmpty ? Color.bpBorder : Color.bpYellow)
                            .cornerRadius(16)
                    }
                    .disabled(reminderTitle.isEmpty)

                    if showResult {
                        Text(resultMessage)
                            .font(.system(size: 13))
                            .foregroundColor(.bpGreen)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Set Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.bpYellow)
                }
            }
        }
    }

    private func scheduleReminder() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                if granted {
                    let content = UNMutableNotificationContent()
                    content.title = "Build Permit"
                    content.body = reminderTitle
                    content.sound = .default

                    let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
                    let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                    let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

                    center.add(request) { error in
                        DispatchQueue.main.async {
                            if error == nil {
                                let notif = AppNotification(id: UUID(), title: reminderTitle, type: selectedType, date: reminderDate, isRead: false)
                                appState.notifications.append(notif)
                                appState.saveNotifications()
                                resultMessage = "✓ Reminder scheduled for \(reminderDate.formatted(.dateTime.month().day().hour().minute()))"
                            } else {
                                resultMessage = "Reminder saved locally (no system permission)"
                            }
                            withAnimation { showResult = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { dismiss() }
                        }
                    }
                } else {
                    let notif = AppNotification(id: UUID(), title: reminderTitle, type: selectedType, date: reminderDate, isRead: false)
                    appState.notifications.append(notif)
                    appState.saveNotifications()
                    resultMessage = "Reminder saved (enable notifications for alerts)"
                    withAnimation { showResult = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { dismiss() }
                }
            }
        }
    }
}

struct AddTaskFromDocView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let documentTitle: String
    @State private var taskTitle: String
    @State private var dueDate = Date().addingTimeInterval(86400)
    @State private var priority: TaskPriority = .high

    init(documentTitle: String) {
        self.documentTitle = documentTitle
        _taskTitle = State(initialValue: "Review: \(documentTitle)")
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 16) {
                    BPTextField(label: "Task Title", placeholder: "", text: $taskTitle)

                    BPPicker(label: "Priority", selection: Binding(
                        get: { priority.rawValue },
                        set: { priority = TaskPriority(rawValue: $0) ?? .high }
                    ), options: TaskPriority.allCases.map { $0.rawValue })

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Due Date")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.bpInactive)
                        DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(CompactDatePickerStyle())
                            .colorScheme(.dark)
                            .padding(14)
                            .background(Color.bpCard)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                    }

                    Spacer()

                    Button {
                        let task = AppTask(id: UUID(), title: taskTitle, projectId: nil, dueDate: dueDate, priority: priority, isCompleted: false, notes: "From document: \(documentTitle)", completedAt: nil)
                        appState.addTask(task)
                        dismiss()
                    } label: {
                        Text("Create Task")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color(hex: "0F172A"))
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(Color.bpYellow).cornerRadius(16)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Create Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(.bpYellow)
                }
            }
        }
    }
}
