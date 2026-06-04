import SwiftUI

// MARK: - Projects List
struct ProjectsView: View {
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @State private var showAdd = false
    @State private var selectedProject: BPProject?

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        if projectsVM.projects.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "folder.badge.plus")
                                    .font(.system(size: 52)).foregroundColor(.accentY)
                                Text("No projects yet")
                                    .font(BPFont.heading(18)).foregroundColor(.textPrimary)
                                Text("Create your first project to organize documents and permits.")
                                    .font(BPFont.body(14)).foregroundColor(.textMuted)
                                    .multilineTextAlignment(.center).padding(.horizontal, 32)
                            }
                            .padding(.top, 60)
                        } else {
                            ForEach(projectsVM.projects) { project in
                                ProjectCard(project: project)
                                    .onTapGesture { selectedProject = project }
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 120)
                }

                VStack {
                    Spacer()
                    BPPrimaryButton(title: "Create Project", icon: "plus") { showAdd = true }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 90)
                }
            }
            .navigationTitle("Projects").navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAdd) { AddProjectView() }
            .sheet(item: $selectedProject) { project in ProjectDetailView(project: project) }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Project Card
struct ProjectCard: View {
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @EnvironmentObject var documentsVM: DocumentsViewModel
    let project: BPProject
    @State private var showArchiveAlert = false

    var docCount: Int { documentsVM.documents(for: project.id).count }
    var roomCount: Int { projectsVM.rooms(for: project.id).count }

    var body: some View {
        BPCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(project.name)
                            .font(BPFont.heading(17)).foregroundColor(.textPrimary)
                        Text(project.objectType.rawValue)
                            .font(BPFont.caption(12)).foregroundColor(.textMuted)
                    }
                    Spacer()
                    StatusBadgeStr(label: project.status.rawValue, color: project.status.color)
                }

                if !project.address.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.circle.fill").font(.system(size: 12)).foregroundColor(.textMuted)
                        Text(project.address).font(BPFont.body(13)).foregroundColor(.textSecondary).lineLimit(1)
                    }
                }

                HStack(spacing: 16) {
                    Label("\(roomCount) rooms", systemImage: "square.grid.2x2")
                        .font(BPFont.body(12)).foregroundColor(.textSecondary)
                    Label("\(docCount) docs", systemImage: "doc.text")
                        .font(BPFont.body(12)).foregroundColor(.textSecondary)
                    Spacer()
                    Text(project.updatedAt.formatted(.relative(presentation: .named)))
                        .font(BPFont.caption(11)).foregroundColor(.textMuted)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3).fill(Color.separator).frame(height: 4)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(LinearGradient(colors: [.accentY, .accentO], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * project.progress, height: 4)
                    }
                }
                .frame(height: 4)

                if project.status != .archived {
                    Button {
                        showArchiveAlert = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "archivebox").font(.system(size: 12))
                            Text("Archive").font(BPFont.caption(12))
                        }
                        .foregroundColor(.textMuted)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.bgPrimary).cornerRadius(8)
                    }
                    .alert("Archive Project?", isPresented: $showArchiveAlert) {
                        Button("Archive", role: .destructive) {
                            withAnimation { projectsVM.archiveProject(project) }
                        }
                        Button("Cancel", role: .cancel) {}
                    }
                }
            }
        }
    }
}

// MARK: - Project Detail
struct ProjectDetailView: View {
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @Environment(\.dismiss) var dismiss
    let project: BPProject
    @State private var currentProject: BPProject
    @State private var showEditProject = false
    @State private var showAddRoom = false

    init(project: BPProject) {
        self.project = project
        _currentProject = State(initialValue: project)
    }

    var rooms: [BPRoom] { projectsVM.rooms(for: currentProject.id) }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        BPCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(currentProject.objectType.rawValue)
                                        .font(BPFont.heading(12)).foregroundColor(.accentY).tracking(1)
                                    Spacer()
                                    StatusBadgeStr(label: currentProject.status.rawValue, color: currentProject.status.color)
                                }
                                if !currentProject.address.isEmpty {
                                    Text(currentProject.address).font(BPFont.body(14)).foregroundColor(.textSecondary)
                                }
                                if !currentProject.notes.isEmpty {
                                    Text(currentProject.notes).font(BPFont.body(13)).foregroundColor(.textMuted)
                                }
                                Text("Started: \(currentProject.startDate.formatted(.dateTime.month().day().year()))")
                                    .font(BPFont.caption(12)).foregroundColor(.textMuted)
                            }
                        }
                        .padding(.horizontal, 16)

                        BPCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    SectionHeader(title: "Rooms / Zones", icon: "square.grid.2x2.fill", color: .accentB)
                                    Spacer()
                                    Button {
                                        showAddRoom = true
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .foregroundColor(.accentY).font(.system(size: 22))
                                    }
                                }
                                if rooms.isEmpty {
                                    Text("No rooms added yet.")
                                        .font(BPFont.body(14)).foregroundColor(.textMuted)
                                        .frame(maxWidth: .infinity).padding()
                                } else {
                                    ForEach(rooms) { room in RoomRow(room: room) }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.top, 8).padding(.bottom, 30)
                }
            }
            .navigationTitle(currentProject.name).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }.foregroundColor(.accentY)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") { showEditProject = true }.foregroundColor(.accentY)
                }
            }
            .sheet(isPresented: $showEditProject) {
                AddProjectView(editProject: currentProject) { updated in currentProject = updated }
            }
            .sheet(isPresented: $showAddRoom) {
                AddRoomView(projectId: currentProject.id)
            }
        }
        .onReceive(projectsVM.$projects) { projects in
            if let updated = projects.first(where: { $0.id == project.id }) { currentProject = updated }
        }
    }
}

struct RoomRow: View {
    let room: BPRoom

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.accentB.opacity(0.15)).frame(width: 40, height: 40)
                Image(systemName: "square.split.2x1")
                    .font(.system(size: 18)).foregroundColor(.accentB)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(room.name).font(BPFont.heading(14)).foregroundColor(.textPrimary)
                HStack(spacing: 8) {
                    Text("Floor \(room.floor)").font(BPFont.body(12)).foregroundColor(.textMuted)
                    Text("•").foregroundColor(.textMuted)
                    Text(String(format: "%.1f m²", room.area)).font(BPFont.body(12)).foregroundColor(.textMuted)
                }
            }
            Spacer()
            StatusBadgeStr(label: room.status.rawValue, color: room.status.color)
        }
        .padding(12).background(Color.bgPrimary).cornerRadius(12)
    }
}

// MARK: - Add Project
struct AddProjectView: View {
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @Environment(\.dismiss) var dismiss

    var editProject: BPProject?
    var onSave: ((BPProject) -> Void)?

    @State private var name = ""
    @State private var objectType: ObjectType = .apartment
    @State private var address = ""
    @State private var startDate = Date()
    @State private var notes = ""
    @State private var showConfirmation = false

    init(editProject: BPProject? = nil, onSave: ((BPProject) -> Void)? = nil) {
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
                Color.bgPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        BPTextField(label: "Project Name", text: $name, placeholder: "e.g. Apartment Renovation")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Object Type").font(BPFont.caption(12)).foregroundColor(.textMuted)
                            Picker("", selection: $objectType) {
                                ForEach(ObjectType.allCases, id: \.self) { t in Text(t.rawValue).tag(t) }
                            }
                            .pickerStyle(MenuPickerStyle()).accentColor(.accentY)
                            .padding(12).background(Color.bgSoft).cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.separator, lineWidth: 0.5))
                        }
                        BPTextField(label: "Address", text: $address, placeholder: "123 Main St")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Start Date").font(BPFont.caption(12)).foregroundColor(.textMuted)
                            DatePicker("", selection: $startDate, displayedComponents: .date)
                                .datePickerStyle(CompactDatePickerStyle()).colorScheme(.dark)
                                .padding(12).background(Color.bgSoft).cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.separator, lineWidth: 0.5))
                        }
                        BPTextEditor(label: "Notes", text: $notes)
                        BPPrimaryButton(title: editProject != nil ? "Update Project" : "Save Project") {
                            guard isValid else { return }
                            save()
                        }
                        .opacity(isValid ? 1 : 0.5)
                        .disabled(!isValid)
                    }
                    .padding(16).padding(.bottom, 30)
                }
                if showConfirmation {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusOk)
                            Text("Saved!").font(BPFont.heading(15)).foregroundColor(.textPrimary)
                        }
                        .padding(.horizontal, 20).padding(.vertical, 12)
                        .background(Color.cardBg).cornerRadius(20)
                        .padding(.bottom, 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle(editProject != nil ? "Edit Project" : "Add Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(.accentY)
                }
            }
        }
    }

    private func save() {
        if let existing = editProject {
            var updated = existing
            updated.name = name.trimmingCharacters(in: .whitespaces)
            updated.objectType = objectType; updated.address = address
            updated.startDate = startDate; updated.notes = notes
            projectsVM.updateProject(updated); onSave?(updated)
        } else {
            let project = BPProject(name: name.trimmingCharacters(in: .whitespaces),
                objectType: objectType, address: address, startDate: startDate, notes: notes)
            projectsVM.addProject(project)
        }
        withAnimation { showConfirmation = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
    }
}

// MARK: - Add Room
struct AddRoomView: View {
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @Environment(\.dismiss) var dismiss
    let projectId: UUID

    @State private var roomName = ""
    @State private var floor = "1"
    @State private var area = ""
    @State private var notes = ""
    @State private var status: ProjectStatus = .active

    private var isValid: Bool { !roomName.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        BPTextField(label: "Room Name", text: $roomName, placeholder: "e.g. Kitchen")
                        BPTextField(label: "Floor", text: $floor, placeholder: "1")
                        BPTextField(label: "Area (m²)", text: $area, placeholder: "24.5")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Status").font(BPFont.caption(12)).foregroundColor(.textMuted)
                            Picker("", selection: $status) {
                                ForEach(ProjectStatus.allCases, id: \.self) { s in Text(s.rawValue).tag(s) }
                            }
                            .pickerStyle(MenuPickerStyle()).accentColor(.accentY)
                            .padding(12).background(Color.bgSoft).cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.separator, lineWidth: 0.5))
                        }
                        BPTextEditor(label: "Notes", text: $notes)
                        BPPrimaryButton(title: "Save Room") {
                            guard isValid else { return }
                            let room = BPRoom(projectId: projectId, name: roomName.trimmingCharacters(in: .whitespaces),
                                floor: floor.isEmpty ? "1" : floor, area: Double(area) ?? 0,
                                notes: notes, status: status)
                            projectsVM.addRoom(room)
                            dismiss()
                        }
                        .opacity(isValid ? 1 : 0.5).disabled(!isValid)
                    }
                    .padding(16).padding(.bottom, 30)
                }
            }
            .navigationTitle("Add Room").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(.accentY)
                }
            }
        }
    }
}
