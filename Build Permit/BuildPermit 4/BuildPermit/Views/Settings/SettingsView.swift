import SwiftUI

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @EnvironmentObject var tasksVM: TasksViewModel
    @EnvironmentObject var notificationsVM: NotificationsViewModel

    @State private var showHistory = false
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
                Color.bgPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Navigation shortcuts
                        BPCard {
                            VStack(spacing: 0) {
                                SectionHeader(title: "Navigation", icon: "arrow.right.circle.fill", color: .accentB)
                                    .padding(.bottom, 12)
                                NavRow(icon: "calendar", label: "Calendar", color: .accentB) { showCalendar = true }
                                Divider().background(Color.separator).padding(.leading, 52)
                                NavRow(icon: "photo.stack", label: "Photos", color: .statusOk) { showPhotos = true }
                                Divider().background(Color.separator).padding(.leading, 52)
                                NavRow(icon: "chart.bar.doc.horizontal", label: "Reports", color: .accentO) { showReports = true }
                                Divider().background(Color.separator).padding(.leading, 52)
                                NavRow(icon: "clock.arrow.circlepath", label: "History", color: .textMuted) { showHistory = true }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Preferences
                        BPCard {
                            VStack(alignment: .leading, spacing: 16) {
                                SectionHeader(title: "Preferences", icon: "gearshape.2.fill", color: .accentY)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Theme").font(BPFont.caption(13)).foregroundColor(.textMuted)
                                    HStack(spacing: 8) {
                                        ForEach(["dark", "light", "system"], id: \.self) { mode in
                                            Button {
                                                withAnimation { appState.themeMode = mode }
                                            } label: {
                                                HStack(spacing: 6) {
                                                    Image(systemName: mode == "dark" ? "moon.fill" : mode == "light" ? "sun.max.fill" : "gear")
                                                        .font(.system(size: 12))
                                                    Text(mode.capitalized).font(BPFont.heading(13))
                                                }
                                                .foregroundColor(appState.themeMode == mode ? .bgPrimary : .textSecondary)
                                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                                                .background(appState.themeMode == mode ? Color.accentY : Color.bgPrimary)
                                                .cornerRadius(10)
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                        }
                                    }
                                }

                                Divider().background(Color.separator)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Currency").font(BPFont.caption(13)).foregroundColor(.textMuted)
                                    Picker("", selection: $appState.currency) {
                                        Text("USD ($)").tag("USD")
                                        Text("EUR (€)").tag("EUR")
                                        Text("GBP (£)").tag("GBP")
                                        Text("RUB (₽)").tag("RUB")
                                    }
                                    .pickerStyle(SegmentedPickerStyle()).colorScheme(.dark)
                                }

                                Divider().background(Color.separator)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Units").font(BPFont.caption(13)).foregroundColor(.textMuted)
                                    Picker("", selection: $appState.units) {
                                        Text("Metric (m²)").tag("metric")
                                        Text("Imperial (ft²)").tag("imperial")
                                    }
                                    .pickerStyle(SegmentedPickerStyle()).colorScheme(.dark)
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Notifications
                        BPCard {
                            VStack(alignment: .leading, spacing: 16) {
                                SectionHeader(title: "Notifications", icon: "bell.fill", color: .accentY)
                                Toggle("Deadline Alerts", isOn: $notificationsVM.deadlineNotifs)
                                    .font(BPFont.body(15)).foregroundColor(.textPrimary).tint(.accentY)
                                Toggle("Expiry Warnings", isOn: $notificationsVM.warningNotifs)
                                    .font(BPFont.body(15)).foregroundColor(.textPrimary).tint(.accentY)
                                Toggle("Weekly Check", isOn: $notificationsVM.weeklyCheck)
                                    .font(BPFont.body(15)).foregroundColor(.textPrimary).tint(.accentY)
                            }
                        }
                        .padding(.horizontal, 16)

                        // Data
                        BPCard {
                            VStack(spacing: 0) {
                                SectionHeader(title: "Data", icon: "externaldrive.fill", color: .statusOk)
                                    .padding(.bottom, 12)
                                NavRow(icon: "square.and.arrow.up", label: "Export Data", color: .statusOk) { exportAppData() }
                                Divider().background(Color.separator).padding(.leading, 52)
                                NavRow(icon: "arrow.triangle.2.circlepath", label: "Reset Onboarding", color: .accentB) {
                                    appState.hasCompletedOnboarding = false
                                }
                                Divider().background(Color.separator).padding(.leading, 52)
                                NavRow(icon: "trash", label: "Clear All Data", color: .statusErr) { showClearAlert = true }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Save
                        BPPrimaryButton(title: "Save Settings") { saveSettings() }
                            .padding(.horizontal, 16)

                        Text("Build Permit v1.0.0")
                            .font(BPFont.caption(12)).foregroundColor(.textMuted)
                            .padding(.bottom, 110)
                    }
                    .padding(.top, 8)
                }

                if showSaved {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusOk)
                            Text("Settings saved!").font(BPFont.heading(15)).foregroundColor(.textPrimary)
                        }
                        .padding(.horizontal, 20).padding(.vertical, 12)
                        .background(Color.cardBg).cornerRadius(20)
                        .padding(.bottom, 90)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Settings").navigationBarTitleDisplayMode(.large)
            .alert("Clear All Data?", isPresented: $showClearAlert) {
                Button("Clear", role: .destructive) { clearAllData() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove all projects, documents, and tasks. Cannot be undone.")
            }
            .sheet(isPresented: $showHistory) { HistoryView() }
            .sheet(isPresented: $showCalendar) { CalendarView() }
            .sheet(isPresented: $showPhotos) { PhotosView() }
            .sheet(isPresented: $showReports) { ReportsView() }
            .sheet(isPresented: $showExport) { ActivityView(activityItems: [exportData]) }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func saveSettings() {
        withAnimation(.spring()) { showSaved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { withAnimation { showSaved = false } }
    }

    private func exportAppData() {
        var text = "BUILD PERMIT - DATA EXPORT\n\(Date().formatted())\n\n"
        text += "PROJECTS (\(projectsVM.projects.count))\n"
        for p in projectsVM.projects { text += "• \(p.name) [\(p.objectType.rawValue)] [\(p.status.rawValue)]\n" }
        text += "\nDOCUMENTS (\(documentsVM.documents.count))\n"
        for d in documentsVM.documents { text += "• \(d.title) [\(d.category.rawValue)] [\(d.status.rawValue)]\n" }
        text += "\nTASKS (\(tasksVM.tasks.count))\n"
        for t in tasksVM.tasks { text += "• \(t.title) [\(t.priority.rawValue)] \(t.status == .done ? "[Done]" : "")\n" }
        exportData = text
        showExport = true
    }

    private func clearAllData() {
        withAnimation {
            projectsVM.projects = []
            projectsVM.rooms = []
            projectsVM.save()
            documentsVM.documents = []
            documentsVM.calendarEvents = []
            documentsVM.save()
            documentsVM.saveEvents()
            tasksVM.tasks = []
            tasksVM.save()
        }
    }
}

// MARK: - Reports View
struct ReportsView: View {
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @EnvironmentObject var tasksVM: TasksViewModel
    @Environment(\.dismiss) var dismiss

    @State private var showShareSheet = false
    @State private var shareText = ""
    @State private var animateCharts = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Summary cards
                        HStack(spacing: 12) {
                            ReportStatCard(title: "Projects", value: "\(projectsVM.projects.count)",
                                subtitle: "\(projectsVM.activeProjects.count) active", color: .accentY)
                            ReportStatCard(title: "Documents", value: "\(documentsVM.documents.count)",
                                subtitle: "\(documentsVM.expired.count) expired", color: .accentB)
                        }
                        .padding(.horizontal, 16)
                        HStack(spacing: 12) {
                            ReportStatCard(title: "Tasks", value: "\(tasksVM.tasks.count)",
                                subtitle: "\(tasksVM.overdueTasks.count) overdue", color: .accentO)
                            ReportStatCard(title: "Done", value: "\(tasksVM.doneTasks.count)",
                                subtitle: "completed", color: .statusOk)
                        }
                        .padding(.horizontal, 16)

                        // Docs by category
                        BPCard {
                            VStack(alignment: .leading, spacing: 16) {
                                SectionHeader(title: "Documents by Category", icon: "chart.bar.fill", color: .accentB)
                                ForEach(DocumentCategory.allCases, id: \.self) { cat in
                                    let count = documentsVM.documents.filter { $0.category == cat }.count
                                    let total = max(documentsVM.documents.count, 1)
                                    ChartBarRow(label: cat.rawValue, icon: cat.icon, color: cat.color,
                                        count: count, total: total, animate: animateCharts)
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Tasks by priority
                        BPCard {
                            VStack(alignment: .leading, spacing: 16) {
                                SectionHeader(title: "Tasks by Priority", icon: "chart.pie.fill", color: .accentO)
                                ForEach(TaskPriority.allCases, id: \.self) { pri in
                                    let count = tasksVM.pendingTasks.filter { $0.priority == pri }.count
                                    let total = max(tasksVM.pendingTasks.count, 1)
                                    ChartBarRow(label: pri.rawValue, icon: "circle.fill", color: pri.color,
                                        count: count, total: total, animate: animateCharts)
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Project progress
                        BPCard {
                            VStack(alignment: .leading, spacing: 16) {
                                SectionHeader(title: "Project Progress", icon: "chart.bar.xaxis", color: .accentY)
                                if projectsVM.projects.isEmpty {
                                    Text("No projects").font(BPFont.body(14)).foregroundColor(.textMuted)
                                } else {
                                    ForEach(projectsVM.projects) { project in
                                        ProjectProgressRow(project: project, animate: animateCharts)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Export
                        VStack(spacing: 10) {
                            BPPrimaryButton(title: "Share Report", icon: "square.and.arrow.up") { shareReport() }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 30)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Reports").navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }.foregroundColor(.accentY)
                }
            }
            .sheet(isPresented: $showShareSheet) { ActivityView(activityItems: [shareText]) }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeOut(duration: 0.8)) { animateCharts = true }
            }
        }
    }

    private func shareReport() {
        var text = "BUILD PERMIT REPORT\n\(Date().formatted())\n\n"
        text += "Projects: \(projectsVM.projects.count) (\(projectsVM.activeProjects.count) active)\n"
        text += "Documents: \(documentsVM.documents.count) (\(documentsVM.expired.count) expired)\n"
        text += "Tasks: \(tasksVM.tasks.count) (\(tasksVM.overdueTasks.count) overdue)\n"
        shareText = text
        showShareSheet = true
    }
}

struct ReportStatCard: View {
    let title: String; let value: String; let subtitle: String; let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(BPFont.caption(12)).foregroundColor(.textMuted)
            Text(value).font(BPFont.display(32)).foregroundColor(.textPrimary)
            Text(subtitle).font(BPFont.caption(11)).foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16).background(Color.cardBg).cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.3), lineWidth: 1))
    }
}

struct ChartBarRow: View {
    let label: String; let icon: String; let color: Color
    let count: Int; let total: Int; let animate: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 12)).foregroundColor(color).frame(width: 18)
            Text(label).font(BPFont.body(12)).foregroundColor(.textSecondary).frame(width: 72, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.separator).frame(height: 8)
                    RoundedRectangle(cornerRadius: 4).fill(color)
                        .frame(width: animate ? geo.size.width * CGFloat(count) / CGFloat(total) : 0, height: 8)
                        .animation(.easeOut(duration: 0.8), value: animate)
                }
            }
            .frame(height: 8)
            Text("\(count)").font(BPFont.heading(12)).foregroundColor(.textPrimary).frame(width: 24)
        }
    }
}

// MARK: - History View
struct HistoryView: View {
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @State private var filterType = "All"

    private let types = ["All", "Project", "Room", "Document", "Task"]

    private var filtered: [HistoryEntry] {
        if filterType == "All" { return projectsVM.history }
        return projectsVM.history.filter { $0.entityType == filterType }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                VStack(spacing: 0) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(types, id: \.self) { t in
                                Button {
                                    withAnimation { filterType = t }
                                } label: {
                                    Text(t).font(BPFont.heading(13))
                                        .foregroundColor(filterType == t ? .bgPrimary : .textSecondary)
                                        .padding(.horizontal, 16).padding(.vertical, 9)
                                        .background(filterType == t ? Color.accentY : Color.cardBg)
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
                        Text("No history records").font(BPFont.body(15)).foregroundColor(.textMuted)
                        Spacer()
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 1) {
                                ForEach(filtered) { entry in HistoryEntryRow(entry: entry) }
                            }
                            .padding(.horizontal, 16).padding(.bottom, 30)
                        }
                    }
                }
            }
            .navigationTitle("History").navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct HistoryEntryRow: View {
    let entry: HistoryEntry

    private var icon: String {
        switch entry.entityType {
        case "Project": return "folder.fill"
        case "Room": return "square.split.2x1"
        case "Document": return "doc.fill"
        case "Task": return "checklist"
        default: return "clock"
        }
    }

    private var color: Color {
        switch entry.action {
        case "Created": return .statusOk
        case "Updated": return .accentB
        case "Archived": return .accentO
        case "Deleted": return .statusErr
        default: return .textMuted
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
                    Text(entry.action).font(BPFont.heading(12)).foregroundColor(color)
                    Text(entry.entityType).font(BPFont.body(12)).foregroundColor(.textMuted)
                }
                Text(entry.entityName).font(BPFont.heading(13)).foregroundColor(.textPrimary).lineLimit(1)
            }
            Spacer()
            Text(entry.date.formatted(.relative(presentation: .named)))
                .font(BPFont.caption(11)).foregroundColor(.textMuted)
        }
        .padding(12).background(Color.cardBg)
        .overlay(Rectangle().frame(height: 1).foregroundColor(Color.separator).opacity(0.5), alignment: .bottom)
    }
}
