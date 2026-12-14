import SwiftUI
import ClipboardCore

@MainActor
final class CopyContext: ObservableObject {
    let anchorID: UUID
    @Published private(set) var entries: [Clip] = []
    @Published private(set) var index: Int?
    private(set) var occurrences: [Int] = []

    init(anchorID: UUID) { self.anchorID = anchorID }

    func load(_ history: History) async {
        let id = anchorID
        let (timeline, matches) = await Task.detached(priority: .userInitiated) {
            let timeline = history.copyTimeline()
            return (timeline, timeline.indices.filter { timeline[$0].id == id })
        }.value
        guard !Task.isCancelled else { return }
        entries = timeline
        occurrences = matches
        index = matches.last
    }

    var selected: Clip? { index.map { entries[$0] } }
    var earlier: Int? { occurrences.last { $0 < (index ?? 0) } }
    var later: Int? { occurrences.first { $0 > (index ?? 0) } }
    func select(_ position: Int?) {
        guard let position, entries.indices.contains(position) else { return }
        index = position
    }
    func move(_ step: Int) { if let index { select(index + step) } }
}

struct CopyContextView: View {
    @ObservedObject var context: CopyContext
    @ObservedObject var model: ClipboardModel
    let language: AppLanguage
    let paste: ([Clip], Bool) -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button { model.closeCopyContext() } label: {
                    Label(L("返回"), systemImage: "chevron.left")
                }.help(L("返回 (Esc)"))
                Text(L("前后复制记录")).fontWeight(.semibold)
                Text(L("较早 → 较晚")).foregroundStyle(.secondary)
                Spacer()
                if context.occurrences.count > 1 {
                    Button { context.select(context.earlier) } label: { Image(systemName: "chevron.left") }
                        .disabled(context.earlier == nil).accessibilityLabel(L("上一次复制原卡片"))
                    Text(L("原卡片复制过 %@ 次", context.occurrences.count))
                    Button { context.select(context.later) } label: { Image(systemName: "chevron.right") }
                        .disabled(context.later == nil).accessibilityLabel(L("下一次复制原卡片"))
                } else if context.entries.count == 1 {
                    Text(L("没有其他复制记录")).foregroundStyle(.secondary)
                }
            }.font(.system(size: 12)).padding(.horizontal, 24).frame(height: 44)
            if context.entries.isEmpty {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: ShelfCardLayout.spacing) {
                        // One card can occur more than once. Its UUID alone isn't a row identity.
                        ForEach(context.entries.indices, id: \.self) { position in card(at: position) }
                    }.padding(.horizontal, ShelfCardLayout.inset).padding(.bottom, 10)
                        .background(ShelfNavigationScroll(index: context.index, count: context.entries.count,
                                                          presentationID: context.anchorID, centered: true))
                }.scrollIndicators(.hidden)
            }
        }.task { if context.entries.isEmpty { await context.load(model.history) } }
    }

    private func card(at position: Int) -> some View {
        let clip = context.entries[position]
        let selected = context.index == position
        let original = clip.id == context.anchorID
        return VStack(spacing: 5) {
            HStack(spacing: 5) {
                if original { Image(systemName: "scope").accessibilityLabel(L("原卡片")) }
                Text(clip.copiedAt.formatted(date: .abbreviated, time: .standard))
            }.font(.system(size: 11, weight: original ? .semibold : .regular))
                .foregroundStyle(original ? Color.accentColor : .secondary)
            ClipCardFace(state: ClipCardFaceState(clip: clip, quickPasteNumber: nil, selected: selected,
                                                 model: model, language: language), model: model).equatable()
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { paste([clip], false) }
        .simultaneousGesture(TapGesture().onEnded { context.select(position) })
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { paste([clip], false) }
        .contextMenu {
            Button(L("粘贴到 %@", model.pasteTargetName)) { paste([clip], false) }
            Button(L("复制")) { model.copy(clip) }
            Button(L("预览")) { context.select(position); model.previewID = clip.id }
        }
        .popover(isPresented: Binding(get: { selected && model.previewID == clip.id }, set: {
            if !$0 && context.index == position && model.previewID == clip.id { model.closePreview() }
        }), arrowEdge: .bottom) {
            ClipPreview(clip: clip, model: model, close: model.closePreview)
                .background(PreviewPrivacy(visible: model.preferences.showInScreenSharing))
        }
    }
}
