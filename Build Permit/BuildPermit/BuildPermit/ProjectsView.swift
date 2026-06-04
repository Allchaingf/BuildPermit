import SwiftUI

// MARK: - Projects List
struct ProjectsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showAdd = false
    @State private var selectedProject: Project?
    @State private var showDetail = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        if appState.projects.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "folder.badge.plus")
                                    .font(.system(size: 52))
                                    .foregroundColor(.bpYellow)
                                Text("No projects yet")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.bpTextPrimary)
                                Text("Create your first project to organize documents and permits.")
                                    .font(.system(size: 14))
                                    .foregroundColor(.bpInactive)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 32)
                            }
                            .padding(.top, 60)
                        } else {
                            ForEach(appState.projects) { project in
                                ProjectCard(project: project)
                                    .onTapGesture {
                                        selectedProject = project
                                        showDetail = true
                                    }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            showAdd = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus")
                                    .font(.system(size: 16, weight: .bold))
                                Text("Create Project")
                                    .font(.system(size: 15, weight: .bold))
                            }
                            .foregroundColor(Color(hex: "0F172A"))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                            .background(Color.bpYellow)
                            .cornerRadius(24)
                            .shadow(color: Color.bpYellow.opacity(0.35), radius: 10)
                        }
                        Spacer()
                    }
                    .padding(.bottom, 90)
                }
            }
            .navigationTitle("Projects")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAdd) {
                AddProjectView()
            }
            .sheet(item: $selectedProject) { project in
                ProjectDetailView(project: project)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct ProjectCard: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    @State private var showArchiveAlert = false

    var docCount: Int { appState.documents.filter { $0.projectId == project.id }.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.name)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.bpTextPrimary)
                    Text(project.objectType)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.bpInactive)
                }
                Spacer()
                StatusBadge(status: project.status.rawValue, color: project.status.color)
            }

            HStack(spacing: 6) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.bpInactive)
                Text(project.address)
                    .font(.system(size: 13))
                    .foregroundColor(.bpTextSecondary)
                    .lineLimit(1)
            }

            HStack(spacing: 16) {
                Label("\(project.rooms.count) rooms", systemImage: "square.grid.2x2")
                    .font(.system(size: 12))
                    .foregroundColor(.bpTextSecondary)
                Label("\(docCount) docs", systemImage: "doc.text")
                    .font(.system(size: 12))
                    .foregroundColor(.bpTextSecondary)
                Spacer()
                Text("Updated \(project.updatedAt.formatted(.relative(presentation: .named)))")
                    .font(.system(size: 11))
                    .foregroundColor(.bpInactive)
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.bpBorder)
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(LinearGradient(colors: [.bpYellow, .bpOrange], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * project.progressPercent, height: 4)
                }
            }
            .frame(height: 4)

            // Archive button
            if project.status != .archived {
                Button {
                    showArchiveAlert = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "archivebox")
                            .font(.system(size: 12))
                        Text("Archive")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.bpInactive)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.bpBackground)
                    .cornerRadius(8)
                }
                .alert("Archive Project?", isPresented: $showArchiveAlert) {
                    Button("Archive", role: .destructive) {
                        withAnimation { appState.archiveProject(project.id) }
                    }
                    Button("Cancel", role: .cancel) {}
                }
            }
        }
        .padding(16)
        .background(Color.bpCard)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))
    }
}

// MARK: - Project Detail
struct ProjectDetailView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let project: Project
    @State private var currentProject: Project
    @State private var showEditProject = false
    @State private var showAddRoom = false
    @State private var selectedRoom: Room?

    init(project: Project) {
        self.project = project
        _currentProject = State(initialValue: project)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        // Info
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(currentProject.objectType)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.bpYellow)
                                    .tracking(1)
                                Spacer()
                                StatusBadge(status: currentProject.status.rawValue, color: currentProject.status.color)
                            }
                            Text(currentProject.address)
                                .font(.system(size: 14))
                                .foregroundColor(.bpTextSecondary)
                            if !currentProject.notes.isEmpty {
                                Text(currentProject.notes)
                                    .font(.system(size: 13))
                                    .foregroundColor(.bpInactive)
                            }
                            Text("Started: \(currentProject.startDate.formatted(.dateTime.month().day().year()))")
                                .font(.system(size: 12))
                                .foregroundColor(.bpInactive)
                        }
                        .padding(16)
                        .background(Color.bpCard)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))

                        // Rooms
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                SectionHeader(title: "Rooms / Zones", icon: "square.grid.2x2.fill", color: .bpBlue)
                                Spacer()
                                Button {
                                    showAddRoom = true
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.bpYellow)
                                        .font(.system(size: 22))
                                }
                            }

                            if currentProject.rooms.isEmpty {
                                Text("No rooms added yet.")
                                    .font(.system(size: 14))
                                    .foregroundColor(.bpInactive)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                            } else {
                                ForEach(currentProject.rooms) { room in
                                    RoomCard(room: room)
                                        .onTapGesture { selectedRoom = room }
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.bpCard)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))
                    }
                    .padding(16)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle(currentProject.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.bpYellow)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") { showEditProject = true }
                        .foregroundColor(.bpYellow)
                }
            }
            .sheet(isPresented: $showEditProject) {
                AddProjectView(editProject: currentProject) { updated in
                    currentProject = updated
                }
            }
            .sheet(isPresented: $showAddRoom) {
                AddRoomView(projectId: currentProject.id) { newRoom in
                    if let idx = appState.projects.firstIndex(where: { $0.id == currentProject.id }) {
                        appState.projects[idx].rooms.append(newRoom)
                        appState.saveProjects()
                        currentProject = appState.projects[idx]
                    }
                }
            }
        }
        .onReceive(appState.$projects) { projects in
            if let updated = projects.first(where: { $0.id == project.id }) {
                currentProject = updated
            }
        }
    }
}

struct RoomCard: View {
    let room: Room

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(room.status.color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: "square.split.2x1")
                    .font(.system(size: 18))
                    .foregroundColor(room.status.color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(room.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.bpTextPrimary)
                HStack(spacing: 8) {
                    Text("Floor \(room.floor)")
                        .font(.system(size: 12))
                        .foregroundColor(.bpInactive)
                    Text("•")
                        .foregroundColor(.bpInactive)
                    Text("\(room.area, specifier: "%.1f") m²")
                        .font(.system(size: 12))
                        .foregroundColor(.bpInactive)
                }
            }
            Spacer()
            StatusBadge(status: room.status.rawValue, color: room.status.color)
        }
        .padding(12)
        .background(Color.bpBackground)
        .cornerRadius(12)
    }
}

// MARK: - Add Project
struct AddProjectView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var editProject: Project?
    var onSave: ((Project) -> Void)?

    @State private var name = ""
    @State private var objectType = "Residential"
    @State private var address = ""
    @State private var startDate = Date()
    @State private var notes = ""
    @State private var showConfirmation = false
    @State private var saveScale: CGFloat = 1.0

    let objectTypes = ["Residential", "Commercial", "Industrial", "Office", "Retail", "Other"]

    init(editProject: Project? = nil, onSave: ((Project) -> Void)? = nil) {
        self.editProject = editProject
        self.onSave = onSave
        if let p = editProject {
            _name = State(initialValue: p.name)
            _objectType = State(initialValue: p.objectType)
            _address = State(initialValue: p.address)
            _startDate = State(initialValue: p.startDate)
            _notes = State(initialValue: p.notes)
        }
    }

    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        BPTextField(label: "Project Name", placeholder: "e.g. Apartment Renovation", text: $name)
                        BPPicker(label: "Object Type", selection: $objectType, options: objectTypes)
                        BPTextField(label: "Address / Label", placeholder: "123 Main St, Apt 4B", text: $address)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Start Date")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.bpInactive)
                                .tracking(0.5)
                            DatePicker("", selection: $startDate, displayedComponents: .date)
                                .datePickerStyle(CompactDatePickerStyle())
                                .colorScheme(.dark)
                                .padding(14)
                                .background(Color.bpCard)
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                        }
                        BPTextArea(label: "Notes", placeholder: "Additional notes...", text: $notes)

                        Button {
                            save()
                        } label: {
                            Text(editProject != nil ? "Update Project" : "Save Project")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Color(hex: "0F172A"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(isValid ? Color.bpYellow : Color.bpBorder)
                                .cornerRadius(16)
                        }
                        .disabled(!isValid)
                        .scaleEffect(saveScale)
                    }
                    .padding(16)
                    .padding(.bottom, 30)
                }

                if showConfirmation {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.bpGreen)
                            Text("Project saved!")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.bpTextPrimary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.bpCard)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.3), radius: 10)
                        .padding(.bottom, 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(), value: showConfirmation)
                }
            }
            .navigationTitle(editProject != nil ? "Edit Project" : "Add Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.bpYellow)
                }
            }
        }
    }

    private func save() {
        guard isValid else { return }
        withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) { saveScale = 0.95 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { saveScale = 1.0 }
        }

        if let existing = editProject {
            var updated = existing
            updated.name = name.trimmingCharacters(in: .whitespaces)
            updated.objectType = objectType
            updated.address = address
            updated.startDate = startDate
            updated.notes = notes
            updated.updatedAt = Date()
            appState.updateProject(updated)
            onSave?(updated)
        } else {
            let project = Project(id: UUID(), name: name.trimmingCharacters(in: .whitespaces), objectType: objectType, address: address, startDate: startDate, status: .active, notes: notes, rooms: [])
            appState.addProject(project)
        }

        withAnimation { showConfirmation = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            dismiss()
        }
    }
}

// MARK: - Add Room
struct AddRoomView: View {
    @Environment(\.dismiss) var dismiss
    let projectId: UUID
    let onSave: (Room) -> Void

    @State private var roomName = ""
    @State private var floor = 1
    @State private var area = ""
    @State private var notes = ""
    @State private var status: RoomStatus = .planned
    @State private var showConfirmation = false

    private var isValid: Bool { !roomName.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        BPTextField(label: "Room Name", placeholder: "e.g. Kitchen", text: $roomName)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Floor")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.bpInactive)
                            Stepper("Floor \(floor)", value: $floor, in: 1...50)
                                .foregroundColor(.bpTextPrimary)
                                .padding(14)
                                .background(Color.bpCard)
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                        }

                        BPTextField(label: "Area (m²)", placeholder: "e.g. 24.5", text: $area)
                            .keyboardType(.decimalPad)

                        BPPicker(label: "Status", selection: Binding(
                            get: { status.rawValue },
                            set: { status = RoomStatus(rawValue: $0) ?? .planned }
                        ), options: RoomStatus.allCases.map { $0.rawValue })

                        BPTextArea(label: "Notes", placeholder: "Additional notes...", text: $notes)

                        Button {
                            saveRoom()
                        } label: {
                            Text("Save Room")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Color(hex: "0F172A"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(isValid ? Color.bpYellow : Color.bpBorder)
                                .cornerRadius(16)
                        }
                        .disabled(!isValid)
                    }
                    .padding(16)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Add Room")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.bpYellow)
                }
            }
        }
    }

    private func saveRoom() {
        guard isValid else { return }
        let room = Room(
            id: UUID(),
            name: roomName.trimmingCharacters(in: .whitespaces),
            floor: floor,
            area: Double(area) ?? 0,
            status: status,
            notes: notes
        )
        onSave(room)
        dismiss()
    }
}
