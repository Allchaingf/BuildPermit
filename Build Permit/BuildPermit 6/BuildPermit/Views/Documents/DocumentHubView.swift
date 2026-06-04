import SwiftUI

struct DocumentHubView: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @EnvironmentObject var notificationsVM: NotificationsViewModel
    @State private var selectedCategory: DocumentCategory? = nil
    @State private var showAddDocument = false
    @State private var showChecklist = false
    @State private var searchText = ""
    @State private var selectedDoc: BPDocument? = nil

    var filteredDocs: [BPDocument] {
        var docs = documentsVM.documents
        if let cat = selectedCategory { docs = docs.filter { $0.category == cat } }
        if !searchText.isEmpty {
            docs = docs.filter { $0.title.localizedCaseInsensitiveContains(searchText) || $0.notes.localizedCaseInsensitiveContains(searchText) }
        }
        return docs
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Document Hub")
                                    .font(BPFont.display(24))
                                    .foregroundColor(.textPrimary)
                                Text("\(documentsVM.documents.count) documents stored")
                                    .font(BPFont.caption(13))
                                    .foregroundColor(.textMuted)
                            }
                            Spacer()
                            Button(action: { showChecklist = true }) {
                                Image(systemName: "checklist")
                                    .font(.system(size: 20))
                                    .foregroundColor(.accentY)
                                    .frame(width: 40, height: 40)
                                    .background(Color.cardBg)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal, 16)

                        // Search
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.textMuted)
                            TextField("Search documents...", text: $searchText)
                                .font(BPFont.body(15))
                                .foregroundColor(.textPrimary)
                        }
                        .padding(12)
                        .background(Color.cardBg)
                        .cornerRadius(12)
                        .padding(.horizontal, 16)

                        // Category filters
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                CategoryFilterChip(label: "All", icon: "square.grid.2x2", isSelected: selectedCategory == nil) {
                                    selectedCategory = nil
                                }
                                ForEach(DocumentCategory.allCases, id: \.self) { cat in
                                    CategoryFilterChip(label: cat.rawValue, icon: cat.icon, color: cat.color, isSelected: selectedCategory == cat) {
                                        selectedCategory = (selectedCategory == cat) ? nil : cat
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                    // Summary strip
                    if selectedCategory == nil {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                DocSummaryChip(count: documentsVM.permits.count, label: "Permits", color: .accentY)
                                DocSummaryChip(count: documentsVM.contracts.count, label: "Contracts", color: .accentB)
                                DocSummaryChip(count: documentsVM.warranties.count, label: "Warranties", color: .statusOk)
                                DocSummaryChip(count: documentsVM.receipts.count, label: "Receipts", color: .accentO)
                                DocSummaryChip(count: documentsVM.expiringSoon.count, label: "Expiring", color: .statusWarn)
                                DocSummaryChip(count: documentsVM.expired.count, label: "Expired", color: .statusErr)
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.bottom, 8)
                    }

                    // Document list
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 10) {
                            ForEach(filteredDocs) { doc in
                                DocumentRowCard(doc: doc)
                                    .padding(.horizontal, 16)
                                    .onTapGesture { selectedDoc = doc }
                            }
                            if filteredDocs.isEmpty {
                                EmptyDocumentsView()
                                    .padding(.top, 40)
                            }
                            Color.clear.frame(height: 90)
                        }
                        .padding(.top, 4)
                    }
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: { showAddDocument = true }) {
                            Image(systemName: "plus")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.bgPrimary)
                                .frame(width: 56, height: 56)
                                .background(Color.accentY)
                                .clipShape(Circle())
                                .shadow(color: Color.accentY.opacity(0.4), radius: 12)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 120)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .sheet(isPresented: $showAddDocument) {
            AddDocumentView()
        }
        .sheet(isPresented: $showChecklist) {
            ChecklistView()
        }
        .sheet(item: $selectedDoc) { doc in
            DocumentDetailView(doc: doc)
        }
    }
}

struct CategoryFilterChip: View {
    let label: String
    let icon: String
    var color: Color = .textMuted
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(label)
                    .font(BPFont.caption(13))
            }
            .foregroundColor(isSelected ? .bgPrimary : (color == .textMuted ? .textSecondary : color))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? Color.accentY : Color.cardBg)
            .cornerRadius(20)
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.clear : Color.separator, lineWidth: 0.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

struct DocSummaryChip: View {
    let count: Int
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Text("\(count)")
                .font(BPFont.display(16))
                .foregroundColor(color)
            Text(label)
                .font(BPFont.caption(12))
                .foregroundColor(.textMuted)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(color.opacity(0.1))
        .cornerRadius(10)
    }
}

struct DocumentRowCard: View {
    let doc: BPDocument
    @State private var pressed = false

    var body: some View {
        HStack(spacing: 14) {
            // Category icon
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(doc.category.color.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: doc.category.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(doc.category.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(doc.title)
                    .font(BPFont.heading(15))
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Text(doc.category.rawValue)
                        .font(BPFont.caption(11))
                        .foregroundColor(.textMuted)
                    if let expiry = doc.expiryDate {
                        Text("·")
                            .foregroundColor(.separator)
                        Text("Exp: \(expiry, style: .date)")
                            .font(BPFont.caption(11))
                            .foregroundColor(doc.computedStatus == .expired ? .statusErr : .textMuted)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                StatusBadge(status: doc.computedStatus)
                if !doc.value.isEmpty {
                    Text(doc.value)
                        .font(BPFont.mono(12))
                        .foregroundColor(.textMuted)
                }
            }
        }
        .padding(14)
        .background(Color.cardBg)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(doc.computedStatus == .expired ? Color.statusErr.opacity(0.3) :
                        doc.computedStatus == .expiringSoon ? Color.statusWarn.opacity(0.3) :
                        Color.separator, lineWidth: 0.5)
        )
        .scaleEffect(pressed ? 0.97 : 1.0)
        .pressEvents(onPress: { pressed = true }, onRelease: { pressed = false })
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: pressed)
    }
}

struct EmptyDocumentsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.badge.plus")
                .font(.system(size: 48))
                .foregroundColor(.textMuted)
            Text("No documents yet")
                .font(BPFont.heading(18))
                .foregroundColor(.textSecondary)
            Text("Add your first permit, contract\nor warranty to get started.")
                .font(BPFont.body(14))
                .foregroundColor(.textMuted)
                .multilineTextAlignment(.center)
        }
    }
}
