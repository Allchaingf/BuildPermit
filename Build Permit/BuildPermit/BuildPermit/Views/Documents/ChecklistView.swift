import SwiftUI

struct ChecklistView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var showAddItem = false
    @State private var newItemTitle = ""
    @State private var newItemCategory: DocumentCategory = .permit

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Progress header
                    BPCard(padding: 20) {
                        VStack(spacing: 12) {
                            HStack {
                                Text("Document Checklist")
                                    .font(BPFont.heading(16))
                                    .foregroundColor(.textPrimary)
                                Spacer()
                                Text("\(Int(documentsVM.checklistProgress * 100))%")
                                    .font(BPFont.display(22))
                                    .foregroundColor(.accentY)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.separator).frame(height: 10)
                                    Capsule()
                                        .fill(LinearGradient(colors: [.accentY, .statusOk], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: geo.size.width * documentsVM.checklistProgress, height: 10)
                                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: documentsVM.checklistProgress)
                                }
                            }
                            .frame(height: 10)
                            Text("\(documentsVM.checklistItems.filter { $0.isChecked }.count) of \(documentsVM.checklistItems.count) items completed")
                                .font(BPFont.caption(13))
                                .foregroundColor(.textMuted)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 8)

                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 8) {
                            ForEach(documentsVM.checklistItems) { item in
                                ChecklistRowView(item: item)
                                    .padding(.horizontal, 16)
                            }
                            Color.clear.frame(height: 90)
                        }
                        .padding(.top, 8)
                    }
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: { showAddItem = true }) {
                            Image(systemName: "plus")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.bgPrimary)
                                .frame(width: 56, height: 56)
                                .background(Color.accentY)
                                .clipShape(Circle())
                                .shadow(color: Color.accentY.opacity(0.4), radius: 12)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Checklist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.accentY)
                }
            }
        }
        .sheet(isPresented: $showAddItem) {
            AddChecklistItemView()
        }
    }
}

struct ChecklistRowView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    let item: BPChecklistItem
    @State private var checkScale: CGFloat = 1.0

    var body: some View {
        HStack(spacing: 14) {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    checkScale = 1.3
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        checkScale = 1.0
                    }
                    documentsVM.toggleChecklistItem(item)
                }
            }) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(item.isChecked ? .statusOk : .textMuted)
                    .scaleEffect(checkScale)
            }
            .buttonStyle(PlainButtonStyle())

            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(BPFont.body(15))
                    .foregroundColor(item.isChecked ? .textMuted : .textPrimary)
                    .strikethrough(item.isChecked, color: .textMuted)
                Text(item.category.rawValue)
                    .font(BPFont.caption(11))
                    .foregroundColor(item.category.color)
            }

            Spacer()

            Button(action: { documentsVM.deleteChecklistItem(item) }) {
                Image(systemName: "trash")
                    .font(.system(size: 14))
                    .foregroundColor(.textMuted)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(14)
        .background(Color.cardBg)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(item.isChecked ? Color.statusOk.opacity(0.3) : Color.separator, lineWidth: 0.5)
        )
    }
}

struct AddChecklistItemView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var title = ""
    @State private var category: DocumentCategory = .permit

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                VStack(spacing: 20) {
                    BPTextField(label: "Item Title", text: $title, placeholder: "e.g. Electrical Permit Obtained")

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(BPFont.caption(12))
                            .foregroundColor(.textMuted)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(DocumentCategory.allCases, id: \.self) { cat in
                                Button(action: { category = cat }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: cat.icon)
                                            .font(.system(size: 13))
                                        Text(cat.rawValue)
                                            .font(BPFont.caption(13))
                                    }
                                    .foregroundColor(category == cat ? .bgPrimary : cat.color)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(category == cat ? cat.color : cat.color.opacity(0.1))
                                    .cornerRadius(10)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    BPPrimaryButton(title: "Add Item") {
                        guard !title.isEmpty else { return }
                        let item = BPChecklistItem(title: title, isChecked: false, category: category)
                        documentsVM.addChecklistItem(item)
                        presentationMode.wrappedValue.dismiss()
                    }
                    Spacer()
                }
                .padding(16)
            }
            .navigationTitle("Add Checklist Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.textMuted)
                }
            }
        }
    }
}
