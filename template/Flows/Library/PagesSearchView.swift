import SwiftUI

struct PagesSearchView: View {
    @EnvironmentObject private var environment: NimbusContext
    @EnvironmentObject private var network: NetworkMonitor
    @StateObject private var vm = PagesSearchViewModel()

    private let suggestions = ["strength training", "running", "endurance", "nutrition", "bodybuilding", "mobility", "sports psychology", "recovery", "exercise anatomy", "powerlifting", "weight loss", "fitness habits"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CloudSpacing.md) {
                searchField
                content
            }
            .padding(CloudSpacing.md)
        }
        .background(SoftPalette.background)
        .navigationTitle("Search Books")
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { vm.configure(service: environment.openLibraryService, repository: environment.bookRepository, networkMonitor: network) }
    }

    private var searchField: some View {
        HStack {
            Image(systemName: SoftGlyphs.search).foregroundStyle(SoftPalette.textMuted)
            TextField("Search sports books...", text: $vm.query)
                .foregroundStyle(SoftPalette.textPrimary).submitLabel(.search)
                .onChange(of: vm.query) { _, _ in vm.queryChanged() }
                .onSubmit { Task { await vm.search() } }
        }
        .padding().background(SoftPalette.surface).clipShape(RoundedRectangle(cornerRadius: PillRadius.md))
    }

    @ViewBuilder
    private var content: some View {
        switch vm.state {
        case .idle: suggestionsView
        case .loading: LoadingStateView(message: "Searching...")
        case .loaded(let docs): ForEach(docs) { bookRow($0) }
        case .empty: MistyEmptyView(systemImage: "magnifyingglass", title: "No books found", message: "Try another search term.")
        case .error(let m): ErrorStateView(title: "Search failed", message: m, retryTitle: "Retry") { Task { await vm.search() } }
        case .offline: MistyEmptyView(systemImage: SoftGlyphs.offline, title: "No Internet Connection", message: "You can still open My Library offline.")
        }
    }

    private var suggestionsView: some View {
        VStack(alignment: .leading, spacing: CloudSpacing.sm) {
            SectionHeader(title: "Suggestions")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: CloudSpacing.xs) {
                ForEach(suggestions, id: \.self) { s in
                    Button { vm.query = s; vm.queryChanged() } label: {
                        Text(s).font(AiryTypography.caption).frame(maxWidth: .infinity).padding(CloudSpacing.sm)
                            .background(SoftPalette.surface).foregroundStyle(SoftPalette.textSecondary).clipShape(RoundedRectangle(cornerRadius: PillRadius.sm))
                    }
                }
            }
        }
    }

    private func bookRow(_ dto: OpenLibraryBookDTO) -> some View {
        PuffCard {
            HStack(spacing: CloudSpacing.sm) {
                SoftImageView(urlString: dto.coverURL, placeholderSymbol: "book.closed.fill").frame(width: 48, height: 64).clipShape(RoundedRectangle(cornerRadius: 6))
                VStack(alignment: .leading, spacing: 2) {
                    Text(dto.title).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary).lineLimit(2)
                    Text(dto.authorsText).font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted).lineLimit(1)
                    if let year = dto.firstPublishYear { Text("\(String(year))").font(.caption2).foregroundStyle(SoftPalette.textMuted) }
                }
                Spacer()
                Button { vm.saveBook(dto) } label: { Image(systemName: "bookmark.circle.fill").font(.title2).foregroundStyle(SoftPalette.primary) }
                    .frame(width: 44, height: 44).accessibilityLabel("Save Book")
            }
        }
    }
}
