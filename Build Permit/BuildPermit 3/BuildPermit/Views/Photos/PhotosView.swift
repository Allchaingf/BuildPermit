import SwiftUI

struct PhotosView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedCategory: PhotoCategory? = nil
    @State private var showAddPhoto = false

    private var filteredPhotos: [PhotoRecord] {
        if let cat = selectedCategory { return appState.photos.filter { $0.category == cat } }
        return appState.photos
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryPill(label: "All", icon: "photo.on.rectangle.angled", isSelected: selectedCategory == nil, color: .bpBlue) {
                                withAnimation { selectedCategory = nil }
                            }
                            ForEach(PhotoCategory.allCases, id: \.self) { cat in
                                CategoryPill(label: cat.rawValue, icon: cat.icon, isSelected: selectedCategory == cat, color: cat.color) {
                                    withAnimation { selectedCategory = selectedCategory == cat ? nil : cat }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)

                    if filteredPhotos.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "camera.badge.plus").font(.system(size: 44)).foregroundColor(.bpYellow)
                            Text("No photos yet").font(.system(size: 16, weight: .semibold)).foregroundColor(.bpTextPrimary)
                            Text("Document your renovation with before/after photos.").font(.system(size: 14)).foregroundColor(.bpInactive).multilineTextAlignment(.center).padding(.horizontal, 32)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                ForEach(filteredPhotos) { photo in PhotoThumbnail(photo: photo) }
                            }
                            .padding(.horizontal, 16).padding(.bottom, 120)
                        }
                    }
                }
                VStack {
                    Spacer()
                    Button { showAddPhoto = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "camera.fill").font(.system(size: 14, weight: .bold))
                            Text("Add Photo").font(.system(size: 14, weight: .bold))
                        }
                        .foregroundColor(Color(hex: "0F172A")).padding(.horizontal, 18).padding(.vertical, 12)
                        .background(Color.bpYellow).cornerRadius(20).shadow(color: Color.bpYellow.opacity(0.3), radius: 8)
                    }
                    .padding(.bottom, 90)
                }
            }
            .navigationTitle("Photos").navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAddPhoto) { AddPhotoView() }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct PhotoThumbnail: View {
    @EnvironmentObject var appState: AppState
    let photo: PhotoRecord
    @State private var showDeleteAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack {
                if let data = photo.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage).resizable().aspectRatio(contentMode: .fill).frame(height: 130).clipped()
                } else {
                    RoundedRectangle(cornerRadius: 12).fill(photo.category.color.opacity(0.15)).frame(height: 130)
                    Image(systemName: photo.category.icon).font(.system(size: 32)).foregroundColor(photo.category.color)
                }
            }
            .cornerRadius(12)
            HStack {
                Text(photo.category.rawValue).font(.system(size: 11, weight: .semibold)).foregroundColor(photo.category.color)
                Spacer()
                Button { showDeleteAlert = true } label: {
                    Image(systemName: "trash").font(.system(size: 11)).foregroundColor(.bpInactive)
                }
            }
            .padding(.horizontal, 4)
            Text(photo.date.formatted(.dateTime.month(.abbreviated).day())).font(.system(size: 10)).foregroundColor(.bpInactive).padding(.horizontal, 4)
        }
        .alert("Delete Photo?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) { appState.deletePhoto(photo.id) }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct AddPhotoView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var category: PhotoCategory = .progress
    @State private var notes = ""

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16).fill(Color.bpCard).frame(height: 200)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.bpBorder, lineWidth: 1))
                        VStack(spacing: 10) {
                            Image(systemName: "camera.fill").font(.system(size: 36)).foregroundColor(.bpYellow)
                            Text("Photo added without image").font(.system(size: 13)).foregroundColor(.bpInactive)
                            Text("(Camera access requires entitlement)").font(.system(size: 11)).foregroundColor(.bpInactive)
                        }
                    }
                    BPPicker(label: "Category", selection: Binding(
                        get: { category.rawValue },
                        set: { category = PhotoCategory(rawValue: $0) ?? .progress }
                    ), options: PhotoCategory.allCases.map { $0.rawValue })
                    BPTextArea(label: "Notes", placeholder: "Describe what this photo shows...", text: $notes)
                    Spacer()
                    Button {
                        let photo = PhotoRecord(id: UUID(), projectId: nil, roomId: nil, category: category, date: Date(), notes: notes, imageData: nil)
                        appState.addPhoto(photo); dismiss()
                    } label: {
                        Text("Save Photo Record").font(.system(size: 17, weight: .bold)).foregroundColor(Color(hex: "0F172A"))
                            .frame(maxWidth: .infinity).frame(height: 52).background(Color.bpYellow).cornerRadius(16)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Add Photo").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { dismiss() }.foregroundColor(.bpYellow) }
            }
        }
    }
}
