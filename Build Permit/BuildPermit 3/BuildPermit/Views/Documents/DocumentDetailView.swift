import SwiftUI

struct AddDocumentView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @EnvironmentObject var notificationsVM: NotificationsViewModel
    @Environment(\.presentationMode) var presentationMode

    @State private var title = ""
    @State private var category: DocumentCategory = .permit
    @State private var value = ""
    @State private var notes = ""
    @State private var issueDate = Date()
    @State private var hasExpiry = false
    @State private var expiryDate = Date().addingTimeInterval(365*24*3600)
    @State private var reminderEnabled = false
    @State private var selectedProjectId: UUID? = nil
    @State private var showConfirmation = false
    @State private var titleError = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Title
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Title")
                                .font(BPFont.caption(12))
                                .foregroundColor(titleError ? .statusErr : .textMuted)
                            TextField("e.g. Building Permit #2024", text: $title)
                                .font(BPFont.body(15))
                                .foregroundColor(.textPrimary)
                                .padding(12)
                                .background(Color.bgSoft)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(titleError ? Color.statusErr : Color.separator, lineWidth: titleError ? 1.5 : 0.5)
                                )
                        }

                        // Category picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category")
                                .font(BPFont.caption(12))
                                .foregroundColor(.textMuted)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(DocumentCategory.allCases, id: \.self) { cat in
                                        Button(action: { category = cat }) {
                                            HStack(spacing: 6) {
                                                Image(systemName: cat.icon)
                                                    .font(.system(size: 12))
                                                Text(cat.rawValue)
                                                    .font(BPFont.caption(13))
                                            }
                                            .foregroundColor(category == cat ? .bgPrimary : cat.color)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(category == cat ? cat.color : cat.color.opacity(0.1))
                                            .cornerRadius(20)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }

                        // Dates
                        BPCard {
                            VStack(spacing: 12) {
                                DatePicker("Issue Date", selection: $issueDate, displayedComponents: .date)
                                    .font(BPFont.body(14))
                                    .foregroundColor(.textPrimary)

                                Divider().background(Color.separator)

                                Toggle(isOn: $hasExpiry.animation()) {
                                    Text("Has Expiry Date")
                                        .font(BPFont.body(14))
                                        .foregroundColor(.textPrimary)
                                }
                                .tint(.accentY)

                                if hasExpiry {
                                    DatePicker("Expiry Date", selection: $expiryDate, in: Date()..., displayedComponents: .date)
                                        .font(BPFont.body(14))
                                        .foregroundColor(.textPrimary)
                                        .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                            }
                        }

                        BPTextField(label: "Value / Amount", text: $value, placeholder: "e.g. $5,000")
                        BPTextEditor(label: "Notes", text: $notes)

                        // Project link
                        if !projectsVM.projects.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Link to Project")
                                    .font(BPFont.caption(12))
                                    .foregroundColor(.textMuted)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        Button(action: { selectedProjectId = nil }) {
                                            Text("None")
                                                .font(BPFont.caption(13))
                                                .foregroundColor(selectedProjectId == nil ? .bgPrimary : .textSecondary)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 7)
                                                .background(selectedProjectId == nil ? Color.accentB : Color.cardBg)
                                                .cornerRadius(20)
                                        }
                                        .buttonStyle(PlainButtonStyle())

                                        ForEach(projectsVM.projects) { p in
                                            Button(action: { selectedProjectId = p.id }) {
                                                Text(p.name)
                                                    .font(BPFont.caption(13))
                                                    .foregroundColor(selectedProjectId == p.id ? .bgPrimary : .textSecondary)
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 7)
                                                    .background(selectedProjectId == p.id ? Color.accentB : Color.cardBg)
                                                    .cornerRadius(20)
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                        }
                                    }
                                }
                            }
                        }

                        // Reminder toggle
                        if hasExpiry {
                            BPCard {
                                Toggle(isOn: $reminderEnabled.animation()) {
                                    HStack(spacing: 10) {
                                        Image(systemName: "bell.fill")
                                            .foregroundColor(.accentO)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Set Reminder")
                                                .font(BPFont.body(14))
                                                .foregroundColor(.textPrimary)
                                            Text("Notify 7 days before expiry")
                                                .font(BPFont.caption(11))
                                                .foregroundColor(.textMuted)
                                        }
                                    }
                                }
                                .tint(.accentO)
                            }
                        }

                        BPPrimaryButton(title: "Save Document", icon: "checkmark") {
                            saveDocument()
                        }

                        Color.clear.frame(height: 20)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Add Document")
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
                    ConfirmationToast(message: "Document saved!")
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: showConfirmation),
            alignment: .top
        )
    }

    func saveDocument() {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            withAnimation { titleError = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { titleError = false }
            return
        }
        var doc = BPDocument(
            projectId: selectedProjectId,
            title: title.trimmingCharacters(in: .whitespaces),
            category: category,
            status: .active,
            issueDate: issueDate,
            expiryDate: hasExpiry ? expiryDate : nil,
            value: value,
            notes: notes,
            reminderEnabled: reminderEnabled
        )
        documentsVM.addDocument(doc)
        if reminderEnabled {
            notificationsVM.scheduleDocumentReminder(doc: doc)
        }
        projectsVM.logHistory("Created", entityType: "Document", name: doc.title)

        withAnimation { showConfirmation = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Document Detail
struct DocumentDetailView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @EnvironmentObject var tasksVM: TasksViewModel
    @EnvironmentObject var notificationsVM: NotificationsViewModel
    @Environment(\.presentationMode) var presentationMode

    let doc: BPDocument
    @State private var showEdit = false
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Hero card
                        BPCard {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(doc.category.color.opacity(0.15))
                                            .frame(width: 52, height: 52)
                                        Image(systemName: doc.category.icon)
                                            .font(.system(size: 22, weight: .bold))
                                            .foregroundColor(doc.category.color)
                                    }
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(doc.title)
                                            .font(BPFont.heading(18))
                                            .foregroundColor(.textPrimary)
                                        Text(doc.category.rawValue)
                                            .font(BPFont.caption(13))
                                            .foregroundColor(.textMuted)
                                    }
                                    Spacer()
                                    StatusBadge(status: doc.computedStatus)
                                }

                                if !doc.value.isEmpty {
                                    HStack {
                                        Text("Value")
                                            .font(BPFont.caption(12))
                                            .foregroundColor(.textMuted)
                                        Spacer()
                                        Text(doc.value)
                                            .font(BPFont.mono(16))
                                            .foregroundColor(.accentY)
                                    }
                                }
                            }
                        }

                        // Dates
                        BPCard {
                            VStack(spacing: 12) {
                                DetailRow(label: "Issue Date", value: doc.issueDate.formatted(date: .abbreviated, time: .omitted))
                                if let expiry = doc.expiryDate {
                                    Divider().background(Color.separator)
                                    DetailRow(label: "Expiry Date", value: expiry.formatted(date: .abbreviated, time: .omitted), valueColor: doc.computedStatus == .expired ? .statusErr : doc.computedStatus == .expiringSoon ? .statusWarn : .textPrimary)
                                    if doc.isExpiringSoon {
                                        let days = Calendar.current.dateComponents([.day], from: Date(), to: expiry).day ?? 0
                                        HStack {
                                            Image(systemName: "clock.badge.exclamationmark")
                                                .foregroundColor(.statusWarn)
                                            Text("Expires in \(days) days")
                                                .font(BPFont.caption(13))
                                                .foregroundColor(.statusWarn)
                                        }
                                    }
                                }
                            }
                        }

                        if !doc.notes.isEmpty {
                            BPCard {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Notes")
                                        .font(BPFont.caption(12))
                                        .foregroundColor(.textMuted)
                                    Text(doc.notes)
                                        .font(BPFont.body(15))
                                        .foregroundColor(.textPrimary)
                                }
                            }
                        }

                        // Actions
                        BPSecondaryButton(title: "Edit Document", icon: "pencil") {
                            showEdit = true
                        }
                        BPSecondaryButton(title: "Duplicate", icon: "doc.on.doc") {
                            documentsVM.duplicateDocument(doc)
                            presentationMode.wrappedValue.dismiss()
                        }
                        BPSecondaryButton(title: "Create Task from Document", icon: "plus.circle") {
                            let task = BPTask(title: "Review: \(doc.title)", priority: .medium, status: .todo, dueDate: doc.expiryDate)
                            tasksVM.addTask(task)
                            presentationMode.wrappedValue.dismiss()
                        }
                        BPDangerButton(title: "Delete Document") {
                            showDeleteConfirm = true
                        }

                        Color.clear.frame(height: 20)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Document Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.accentY)
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            EditDocumentView(doc: doc)
        }
        .confirmationDialog("Delete this document?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                documentsVM.deleteDocument(doc)
                presentationMode.wrappedValue.dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var valueColor: Color = .textPrimary

    var body: some View {
        HStack {
            Text(label)
                .font(BPFont.caption(13))
                .foregroundColor(.textMuted)
            Spacer()
            Text(value)
                .font(BPFont.body(14))
                .foregroundColor(valueColor)
        }
    }
}

// MARK: - Edit Document
struct EditDocumentView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @Environment(\.presentationMode) var presentationMode
    let doc: BPDocument

    @State private var title: String
    @State private var value: String
    @State private var notes: String
    @State private var hasExpiry: Bool
    @State private var expiryDate: Date
    @State private var status: DocumentStatus
    @State private var showConfirmation = false

    init(doc: BPDocument) {
        self.doc = doc
        _title = State(initialValue: doc.title)
        _value = State(initialValue: doc.value)
        _notes = State(initialValue: doc.notes)
        _hasExpiry = State(initialValue: doc.expiryDate != nil)
        _expiryDate = State(initialValue: doc.expiryDate ?? Date().addingTimeInterval(365*24*3600))
        _status = State(initialValue: doc.status)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        BPTextField(label: "Title", text: $title)
                        BPTextField(label: "Value", text: $value)
                        BPTextEditor(label: "Notes", text: $notes)

                        BPCard {
                            VStack(spacing: 12) {
                                Toggle(isOn: $hasExpiry.animation()) {
                                    Text("Has Expiry Date")
                                        .font(BPFont.body(14))
                                        .foregroundColor(.textPrimary)
                                }
                                .tint(.accentY)
                                if hasExpiry {
                                    DatePicker("Expiry Date", selection: $expiryDate, displayedComponents: .date)
                                        .font(BPFont.body(14))
                                        .foregroundColor(.textPrimary)
                                        .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                            }
                        }

                        // Status picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Status")
                                .font(BPFont.caption(12))
                                .foregroundColor(.textMuted)
                            Picker("Status", selection: $status) {
                                ForEach(DocumentStatus.allCases, id: \.self) { s in
                                    Text(s.rawValue).tag(s)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        BPPrimaryButton(title: "Save Changes", icon: "checkmark") {
                            var updated = doc
                            updated.title = title
                            updated.value = value
                            updated.notes = notes
                            updated.expiryDate = hasExpiry ? expiryDate : nil
                            updated.status = status
                            documentsVM.updateDocument(updated)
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
            .navigationTitle("Edit Document")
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
                    ConfirmationToast(message: "Changes saved!")
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: showConfirmation),
            alignment: .top
        )
    }
}

// MARK: - Confirmation Toast
struct ConfirmationToast: View {
    let message: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.statusOk)
            Text(message)
                .font(BPFont.heading(14))
                .foregroundColor(.textPrimary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.cardBg)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.4), radius: 12)
        .padding(.top, 60)
    }
}
