import SwiftUI

// MARK: - Reports View
struct ReportsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showShareSheet = false
    @State private var shareText = ""
    @State private var animateCharts = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // Summary Cards
                        HStack(spacing: 12) {
                            ReportStatCard(title: "Projects", value: "\(appState.projects.count)", subtitle: "\(appState.projects.filter { $0.status == .active }.count) active", color: .bpYellow)
                            ReportStatCard(title: "Documents", value: "\(appState.documents.count)", subtitle: "\(appState.expiredDocuments().count) expired", color: .bpBlue)
                        }
                        HStack(spacing: 12) {
                            ReportStatCard(title: "Tasks", value: "\(appState.tasks.count)", subtitle: "\(appState.overdueTasks().count) overdue", color: .bpOrange)
                            ReportStatCard(title: "Done", value: "\(appState.tasks.filter { $0.isCompleted }.count)", subtitle: "completed tasks", color: .bpGreen)
                        }

                        // Document Status by Category
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Documents by Category", icon: "chart.bar.fill", color: .bpBlue)
                            ForEach(DocumentCategory.allCases, id: \.self) { cat in
                                let count = appState.documents.filter { $0.category == cat }.count
                                let total = max(appState.documents.count, 1)
                                DocumentBarRow(category: cat, count: count, total: total, animate: animateCharts)
                            }
                        }
                        .padding(16).background(Color.bpCard).cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))

                        // Task Priority breakdown
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Tasks by Priority", icon: "chart.pie.fill", color: .bpOrange)
                            ForEach(TaskPriority.allCases, id: \.self) { pri in
                                let count = appState.tasks.filter { $0.priority == pri && !$0.isCompleted }.count
                                let total = max(appState.tasks.filter { !$0.isCompleted }.count, 1)
                                PriorityBarRow(priority: pri, count: count, total: total, animate: animateCharts)
                            }
                        }
                        .padding(16).background(Color.bpCard).cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))

                        // Progress per project
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Project Progress", icon: "chart.bar.xaxis", color: .bpYellow)
                            if appState.projects.isEmpty {
                                Text("No projects").font(.system(size: 14)).foregroundColor(.bpInactive)
                            } else {
                                ForEach(appState.projects) { project in
                                    ProjectProgressRow(project: project, animate: animateCharts)
                                }
                            }
                        }
                        .padding(16).background(Color.bpCard).cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))

                        // Export buttons
                        VStack(spacing: 10) {
                            Button {
                                exportPDF()
                            } label: {
                                Label("Export PDF", systemImage: "doc.richtext.fill")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(Color(hex: "0F172A"))
                                    .frame(maxWidth: .infinity).frame(height: 52)
                                    .background(Color.bpYellow).cornerRadius(16)
                            }
                            Button {
                                shareReport()
                            } label: {
                                Label("Share Report", systemImage: "square.and.arrow.up")
                                    .font(.system(size: 15, weight: .semibold)).foregroundColor(.bpBlue)
                                    .frame(maxWidth: .infinity).frame(height: 48)
                                    .background(Color.bpBlue.opacity(0.12)).cornerRadius(14)
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.bpBlue.opacity(0.3), lineWidth: 1))
                            }
                        }
                    }
                    .padding(16).padding(.bottom, 30)
                }
            }
            .navigationTitle("Reports")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if dismiss != nil {
                        Button("Done") { dismiss() }.foregroundColor(.bpYellow)
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ActivityView(activityItems: [shareText])
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeOut(duration: 0.8)) { animateCharts = true }
            }
        }
    }

    private func generateReportText() -> String {
        var text = "BUILD PERMIT - PROJECT REPORT\n"
        text += "Generated: \(Date().formatted())\n\n"
        text += "SUMMARY\n"
        text += "Projects: \(appState.projects.count) (\(appState.projects.filter { $0.status == .active }.count) active)\n"
        text += "Documents: \(appState.documents.count) (\(appState.expiredDocuments().count) expired)\n"
        text += "Tasks: \(appState.tasks.count) (\(appState.overdueTasks().count) overdue)\n\n"
        text += "PROJECTS\n"
        for p in appState.projects {
            text += "• \(p.name) [\(p.status.rawValue)] \(Int(p.progressPercent * 100))%\n"
        }
        text += "\nDOCUMENTS\n"
        for d in appState.documents {
            text += "• \(d.title) [\(d.category.rawValue)] [\(d.status.rawValue)]\n"
        }
        return text
    }

    private func exportPDF() {
        shareText = generateReportText()
        showShareSheet = true
    }

    private func shareReport() {
        shareText = generateReportText()
        showShareSheet = true
    }
}

struct ReportStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.system(size: 12, weight: .semibold)).foregroundColor(.bpInactive)
            Text(value).font(.system(size: 32, weight: .bold)).foregroundColor(.bpTextPrimary)
            Text(subtitle).font(.system(size: 11)).foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16).background(Color.bpCard).cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.3), lineWidth: 1))
    }
}

struct DocumentBarRow: View {
    let category: DocumentCategory
    let count: Int
    let total: Int
    let animate: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: category.icon).font(.system(size: 14)).foregroundColor(category.color).frame(width: 20)
            Text(category.rawValue).font(.system(size: 13)).foregroundColor(.bpTextSecondary).frame(width: 70, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.bpBorder).frame(height: 8)
                    RoundedRectangle(cornerRadius: 4).fill(category.color)
                        .frame(width: animate && total > 0 ? geo.size.width * CGFloat(count) / CGFloat(total) : 0, height: 8)
                }
            }
            .frame(height: 8)
            Text("\(count)").font(.system(size: 13, weight: .bold)).foregroundColor(.bpTextPrimary).frame(width: 24)
        }
    }
}

struct PriorityBarRow: View {
    let priority: TaskPriority
    let count: Int
    let total: Int
    let animate: Bool

    var body: some View {
        HStack(spacing: 10) {
            Circle().fill(priority.color).frame(width: 8, height: 8)
            Text(priority.rawValue).font(.system(size: 13)).foregroundColor(.bpTextSecondary).frame(width: 60, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.bpBorder).frame(height: 8)
                    RoundedRectangle(cornerRadius: 4).fill(priority.color)
                        .frame(width: animate && total > 0 ? geo.size.width * CGFloat(count) / CGFloat(total) : 0, height: 8)
                }
            }
            .frame(height: 8)
            Text("\(count)").font(.system(size: 13, weight: .bold)).foregroundColor(.bpTextPrimary).frame(width: 24)
        }
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - History View
struct HistoryView: View {
    @EnvironmentObject var appState: AppState
    @State private var filterType = "All"
    @State private var showDetail: HistoryRecord?

    private let types = ["All", "Project", "Document", "Task"]

    private var filtered: [HistoryRecord] {
        if filterType == "All" { return appState.historyRecords }
        return appState.historyRecords.filter { $0.itemType == filterType }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(types, id: \.self) { t in
                                Button {
                                    withAnimation { filterType = t }
                                } label: {
                                    Text(t)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(filterType == t ? Color(hex: "0F172A") : .bpTextSecondary)
                                        .padding(.horizontal, 16).padding(.vertical, 9)
                                        .background(filterType == t ? Color.bpYellow : Color.bpCard)
                                        .cornerRadius(20)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)

                    if filtered.isEmpty {
                        Spacer()
                        Text("No history records").font(.system(size: 15)).foregroundColor(.bpInactive)
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 1) {
                                ForEach(filtered) { record in
                                    HistoryRow(record: record)
                                }
                            }
                            .padding(.horizontal, 16).padding(.bottom, 100)
                        }
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct HistoryRow: View {
    let record: HistoryRecord

    private var icon: String {
        switch record.itemType {
        case "Project": return "folder.fill"
        case "Document": return "doc.fill"
        case "Task": return "checklist"
        default: return "clock"
        }
    }

    private var color: Color {
        switch record.action {
        case "created": return .bpGreen
        case "updated": return .bpBlue
        case "completed": return .bpYellow
        default: return .bpInactive
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 36, height: 36)
                Image(systemName: icon).font(.system(size: 15)).foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(record.action.capitalized).font(.system(size: 12, weight: .semibold)).foregroundColor(color)
                    Text(record.itemType).font(.system(size: 12)).foregroundColor(.bpInactive)
                }
                Text(record.itemName).font(.system(size: 13, weight: .medium)).foregroundColor(.bpTextPrimary).lineLimit(1)
            }
            Spacer()
            Text(record.date.formatted(.relative(presentation: .named)))
                .font(.system(size: 11)).foregroundColor(.bpInactive)
        }
        .padding(12).background(Color.bpCard)
        .overlay(Rectangle().frame(height: 1).foregroundColor(Color.bpBorder).opacity(0.5), alignment: .bottom)
    }
}

// MARK: - Notifications View
struct NotificationsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showSetReminder = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                if appState.notifications.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "bell.slash").font(.system(size: 44)).foregroundColor(.bpInactive)
                        Text("No notifications").font(.system(size: 16, weight: .semibold)).foregroundColor(.bpTextPrimary)
                        Text("Set reminders to stay on top of deadlines.").font(.system(size: 14)).foregroundColor(.bpInactive).multilineTextAlignment(.center).padding(.horizontal, 32)
                        Button {
                            showSetReminder = true
                        } label: {
                            Text("Set Reminder")
                                .font(.system(size: 15, weight: .bold)).foregroundColor(Color(hex: "0F172A"))
                                .padding(.horizontal, 24).padding(.vertical, 12).background(Color.bpYellow).cornerRadius(20)
                        }
                        .padding(.top, 8)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(appState.notifications) { notif in
                                NotifRow(notification: notif)
                            }
                        }
                        .padding(16).padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSetReminder = true
                    } label: {
                        Image(systemName: "plus").foregroundColor(.bpYellow)
                    }
                }
            }
            .sheet(isPresented: $showSetReminder) { SetReminderView() }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct NotifRow: View {
    @EnvironmentObject var appState: AppState
    let notification: AppNotification

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(notification.type.color.opacity(0.15)).frame(width: 40, height: 40)
                Image(systemName: notification.type.icon).font(.system(size: 18)).foregroundColor(notification.type.color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(notification.title).font(.system(size: 14, weight: .semibold)).foregroundColor(.bpTextPrimary)
                HStack(spacing: 6) {
                    Text(notification.type.rawValue).font(.system(size: 11)).foregroundColor(notification.type.color)
                    Text("•").foregroundColor(.bpInactive)
                    Text(notification.date.formatted(.dateTime.month().day().hour().minute())).font(.system(size: 11)).foregroundColor(.bpInactive)
                }
            }
            Spacer()
            if !notification.isRead {
                Circle().fill(Color.bpYellow).frame(width: 8, height: 8)
            }
        }
        .padding(14).background(Color.bpCard).cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(notification.isRead ? Color.bpBorder : Color.bpYellow.opacity(0.3), lineWidth: 1))
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @AppStorage("themeMode") private var themeMode = "dark"
    @AppStorage("currency") private var currency = "USD"
    @AppStorage("units") private var units = "metric"
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var showHistory = false
    @State private var showNotifications = false
    @State private var showCalendar = false
    @State private var showPhotos = false
    @State private var showReports = false
    @State private var showClearAlert = false
    @State private var showSaved = false
    @State private var exportData = ""
    @State private var showExport = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // Navigation shortcuts
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Navigation", icon: "arrow.right.circle.fill", color: .bpBlue)
                            VStack(spacing: 0) {
                                NavRow(icon: "calendar", label: "Calendar", color: .bpBlue) { showCalendar = true }
                                Divider().background(Color.bpBorder).padding(.leading, 52)
                                NavRow(icon: "photo.stack", label: "Photos", color: .bpGreen) { showPhotos = true }
                                Divider().background(Color.bpBorder).padding(.leading, 52)
                                NavRow(icon: "chart.bar.doc.horizontal", label: "Reports", color: .bpOrange) { showReports = true }
                                Divider().background(Color.bpBorder).padding(.leading, 52)
                                NavRow(icon: "clock.arrow.circlepath", label: "History", color: .bpInactive) { showHistory = true }
                                Divider().background(Color.bpBorder).padding(.leading, 52)
                                NavRow(icon: "bell.fill", label: "Notifications", color: .bpYellow) { showNotifications = true }
                            }
                            .background(Color.bpCard)
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.bpBorder, lineWidth: 1))
                        }
                        .padding(.horizontal, 16)

                        // Preferences
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Preferences", icon: "gearshape.2.fill", color: .bpYellow)
                            VStack(spacing: 16) {
                                // Theme
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Theme").font(.system(size: 13, weight: .semibold)).foregroundColor(.bpInactive)
                                    HStack(spacing: 8) {
                                        ForEach(["dark", "light", "system"], id: \.self) { mode in
                                            Button {
                                                withAnimation { themeMode = mode }
                                            } label: {
                                                HStack(spacing: 6) {
                                                    Image(systemName: mode == "dark" ? "moon.fill" : mode == "light" ? "sun.max.fill" : "gear")
                                                        .font(.system(size: 12))
                                                    Text(mode.capitalized).font(.system(size: 13, weight: .medium))
                                                }
                                                .foregroundColor(themeMode == mode ? Color(hex: "0F172A") : .bpTextSecondary)
                                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                                                .background(themeMode == mode ? Color.bpYellow : Color.bpBackground)
                                                .cornerRadius(10)
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                        }
                                    }
                                }

                                Divider().background(Color.bpBorder)

                                // Currency
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Currency").font(.system(size: 13, weight: .semibold)).foregroundColor(.bpInactive)
                                    Picker("", selection: $currency) {
                                        Text("USD ($)").tag("USD")
                                        Text("EUR (€)").tag("EUR")
                                        Text("GBP (£)").tag("GBP")
                                        Text("RUB (₽)").tag("RUB")
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                    .colorScheme(.dark)
                                }

                                Divider().background(Color.bpBorder)

                                // Units
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Units").font(.system(size: 13, weight: .semibold)).foregroundColor(.bpInactive)
                                    Picker("", selection: $units) {
                                        Text("Metric (m²)").tag("metric")
                                        Text("Imperial (ft²)").tag("imperial")
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                    .colorScheme(.dark)
                                }
                            }
                            .padding(16).background(Color.bpCard).cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.bpBorder, lineWidth: 1))
                        }
                        .padding(.horizontal, 16)

                        // Data
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Data", icon: "externaldrive.fill", color: .bpGreen)
                            VStack(spacing: 0) {
                                NavRow(icon: "square.and.arrow.up", label: "Export Data", color: .bpGreen) { exportAppData() }
                                Divider().background(Color.bpBorder).padding(.leading, 52)
                                NavRow(icon: "arrow.triangle.2.circlepath", label: "Reset Onboarding", color: .bpBlue) { hasCompletedOnboarding = false }
                                Divider().background(Color.bpBorder).padding(.leading, 52)
                                NavRow(icon: "trash", label: "Clear All Data", color: .bpRed) { showClearAlert = true }
                            }
                            .background(Color.bpCard).cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.bpBorder, lineWidth: 1))
                        }
                        .padding(.horizontal, 16)

                        // Save button
                        Button {
                            saveSettings()
                        } label: {
                            Text("Save")
                                .font(.system(size: 17, weight: .bold)).foregroundColor(Color(hex: "0F172A"))
                                .frame(maxWidth: .infinity).frame(height: 52)
                                .background(Color.bpYellow).cornerRadius(16)
                                .shadow(color: Color.bpYellow.opacity(0.3), radius: 10)
                        }
                        .padding(.horizontal, 16)

                        if showSaved {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(.bpGreen)
                                Text("Settings saved!").font(.system(size: 14, weight: .semibold)).foregroundColor(.bpTextPrimary)
                            }
                        }

                        // Version
                        Text("Build Permit v1.0.0")
                            .font(.system(size: 12)).foregroundColor(.bpInactive)
                            .padding(.bottom, 110)
                    }
                    .padding(.top, 8)
                }

                if showSaved {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.bpGreen)
                            Text("Settings saved!").font(.system(size: 15, weight: .semibold)).foregroundColor(.bpTextPrimary)
                        }
                        .padding(.horizontal, 20).padding(.vertical, 12)
                        .background(Color.bpCard).cornerRadius(20).shadow(color: .black.opacity(0.3), radius: 10)
                        .padding(.bottom, 90)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Clear All Data?", isPresented: $showClearAlert) {
                Button("Clear", role: .destructive) { clearAllData() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove all projects, documents, and tasks. This action cannot be undone.")
            }
            .sheet(isPresented: $showHistory) { HistoryView() }
            .sheet(isPresented: $showNotifications) { NotificationsView() }
            .sheet(isPresented: $showCalendar) { CalendarView() }
            .sheet(isPresented: $showPhotos) { PhotosView() }
            .sheet(isPresented: $showReports) { ReportsView() }
            .sheet(isPresented: $showExport) { ActivityView(activityItems: [exportData]) }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func saveSettings() {
        // AppStorage values are saved automatically. Trigger visual confirmation.
        withAnimation(.spring()) { showSaved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation { showSaved = false }
        }
    }

    private func exportAppData() {
        var text = "BUILD PERMIT - DATA EXPORT\n\(Date().formatted())\n\n"
        text += "PROJECTS (\(appState.projects.count))\n"
        for p in appState.projects { text += "• \(p.name) [\(p.objectType)] [\(p.status.rawValue)]\n" }
        text += "\nDOCUMENTS (\(appState.documents.count))\n"
        for d in appState.documents { text += "• \(d.title) [\(d.category.rawValue)] [\(d.status.rawValue)]\n" }
        text += "\nTASKS (\(appState.tasks.count))\n"
        for t in appState.tasks { text += "• \(t.title) [\(t.priority.rawValue)] \(t.isCompleted ? "[Done]" : "")\n" }
        exportData = text
        showExport = true
    }

    private func clearAllData() {
        withAnimation {
            appState.projects = []
            appState.documents = []
            appState.tasks = []
            appState.photos = []
            appState.calendarEvents = []
            appState.notifications = []
            appState.historyRecords = []
            appState.saveProjects()
            appState.saveDocuments()
            appState.saveTasks()
            appState.savePhotos()
            appState.saveEvents()
            appState.saveNotifications()
            appState.saveHistory()
        }
    }
}

struct NavRow: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8).fill(color.opacity(0.15)).frame(width: 32, height: 32)
                    Image(systemName: icon).font(.system(size: 14)).foregroundColor(color)
                }
                Text(label).font(.system(size: 15, weight: .medium)).foregroundColor(.bpTextPrimary)
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundColor(.bpInactive)
            }
            .padding(.horizontal, 16).padding(.vertical, 13)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
