import SwiftUI

struct PagesShelfView: View {
    @EnvironmentObject private var environment: NimbusContext

    enum Tab: String, CaseIterable, Identifiable {
        case myLibrary = "My Library", search = "Search", categories = "Categories", notes = "Notes"
        var id: String { rawValue }
    }

    @State private var tab: Tab = .myLibrary
    @State private var books: [Book] = []
    @State private var statusFilter: ReadingStatus?

    var body: some View {
        VStack(spacing: 0) {
            tabBar
            Group {
                switch tab {
                case .myLibrary: myLibrary
                case .search: PagesSearchView()
                case .categories: categories
                case .notes: notes
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(SoftPalette.background)
        .navigationTitle("Library")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .onAppear(perform: reload)
    }

    private var tabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: CloudSpacing.xs) {
                ForEach(Tab.allCases) { item in
                    Button { tab = item } label: {
                        Text(item.rawValue)
                            .font(AiryTypography.captionMedium)
                            .padding(.horizontal, CloudSpacing.sm)
                            .padding(.vertical, CloudSpacing.xs)
                            .background(tab == item ? SoftPalette.primary : SoftPalette.surface)
                            .foregroundStyle(tab == item ? .black : SoftPalette.textSecondary)
                            .clipShape(Capsule())
                    }
                    .accessibilityLabel(item.rawValue)
                }
            }
            .padding(.horizontal, CloudSpacing.md)
            .padding(.vertical, CloudSpacing.sm)
        }
    }

    private var myLibrary: some View {
        Group {
            if books.isEmpty {
                MistyEmptyView(systemImage: SoftGlyphs.library, title: "No books saved", message: "Search OpenLibrary and save useful sports books.", actionTitle: "Search Books") { tab = .search }
            } else {
                ScrollView {
                    VStack(spacing: CloudSpacing.sm) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                chip("All", isOn: statusFilter == nil) { statusFilter = nil }
                                ForEach(ReadingStatus.allCases) { st in chip(st.displayName, isOn: statusFilter == st) { statusFilter = st } }
                            }
                        }
                        ForEach(books.filter { statusFilter == nil || $0.readingStatus == statusFilter }) { book in
                            NavigationLink { PagesDetailView(book: book) } label: { bookRow(book) }
                        }
                    }
                    .padding(CloudSpacing.md)
                }
            }
        }
    }

    private var categories: some View {
        let subjects = Dictionary(grouping: books.flatMap { $0.subjects }, by: { $0 }).map { ($0.key, $0.value.count) }.sorted { $0.1 > $1.1 }
        return ScrollView {
            VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                if subjects.isEmpty { Text("No categories yet").foregroundStyle(SoftPalette.textMuted).padding() }
                ForEach(subjects.prefix(40), id: \.0) { subject, count in
                    PuffCard { HStack { Text(subject).foregroundStyle(SoftPalette.textPrimary); Spacer(); Text("\(count)").foregroundStyle(SoftPalette.textMuted) } }
                }
            }
            .padding(CloudSpacing.md)
        }
    }

    private var notes: some View {
        let withNotes = books.filter { ($0.notes ?? "").isEmpty == false }
        return ScrollView {
            VStack(spacing: CloudSpacing.sm) {
                if withNotes.isEmpty { MistyEmptyView(systemImage: "note.text", title: "No notes", message: "Add notes to your saved books.") }
                ForEach(withNotes) { book in
                    NavigationLink { PagesDetailView(book: book) } label: {
                        PuffCard {
                            VStack(alignment: .leading) {
                                Text(book.title).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
                                Text(book.notes ?? "").font(AiryTypography.caption).foregroundStyle(SoftPalette.textSecondary).lineLimit(3)
                            }
                        }
                    }
                }
            }
            .padding(CloudSpacing.md)
        }
    }

    private func bookRow(_ book: Book) -> some View {
        PuffCard {
            HStack(spacing: CloudSpacing.sm) {
                SoftImageView(urlString: book.coverUrl, placeholderSymbol: "book.closed.fill").frame(width: 48, height: 64).clipShape(RoundedRectangle(cornerRadius: 6))
                VStack(alignment: .leading, spacing: 2) {
                    Text(book.title).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary).lineLimit(2)
                    Text(book.authorsText).font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted).lineLimit(1)
                    PuffTag(text: book.readingStatus.displayName, color: SoftPalette.secondary)
                }
                Spacer()
            }
        }
    }

    private func chip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(AiryTypography.captionMedium).padding(.horizontal, CloudSpacing.sm).padding(.vertical, CloudSpacing.xs)
                .background(isOn ? SoftPalette.primary : SoftPalette.surface).foregroundStyle(isOn ? .black : SoftPalette.textSecondary).clipShape(Capsule())
        }
    }

    private func reload() { books = (try? environment.bookRepository.fetchBooks()) ?? [] }
}
