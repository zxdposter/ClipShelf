import ClipboardCore
import SwiftUI

@MainActor
final class PasteTransformMenu: ObservableObject {
    let clip: Clip
    private let actions: [PasteTransform]
    @Published var query = "" { didSet { index = 0; error = nil } }
    @Published private(set) var index = 0
    @Published var working = false
    @Published var error: String?

    init(_ clip: Clip) {
        self.clip = clip
        actions = PasteTransform.actions(for: clip)
    }
    var matches: [PasteTransform] {
        query.isEmpty ? actions : actions.filter { L($0.rawValue).localizedStandardContains(query) }
    }
    var selected: PasteTransform? { matches.dropFirst(index).first }
    func move(_ delta: Int) {
        index = max(0, min(index + delta, matches.count - 1))
        error = nil
    }
}

struct PasteTransformPanel: View {
    @ObservedObject var menu: PasteTransformMenu
    let apply: (PasteTransform) -> Void
    let dismiss: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(L("搜索转换操作"), text: $menu.query).textFieldStyle(.plain).focused($focused)
                    .disabled(menu.working)
                if menu.working { ProgressView().controlSize(.small) }
                Button(action: dismiss) { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
                    .buttonStyle(.plain).accessibilityLabel(L("取消"))
            }.padding(6)
            Divider()
            if let error = menu.error { Text(error).font(.callout).foregroundStyle(.red) }
            ScrollViewReader { reader in
                ScrollView {
                    VStack(spacing: 2) {
                        if menu.matches.isEmpty {
                            Text(L("没有找到匹配的内容")).foregroundStyle(.secondary).padding()
                        }
                        ForEach(menu.matches, id: \.self) { action in
                            let selected = action == menu.selected
                            Button { apply(action) } label: {
                                HStack {
                                    Text(L(action.rawValue))
                                    Spacer()
                                    if selected { Image(systemName: "return").foregroundStyle(.secondary) }
                                }.padding(.horizontal, 10).frame(height: 28).contentShape(Rectangle())
                            }.buttonStyle(.plain).disabled(menu.working)
                                .background(selected ? ShelfDesign.selection.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 6))
                                .accessibilityAddTraits(selected ? .isSelected : []).id(action)
                        }
                    }
                }.onChange(of: menu.selected) { _, action in if let action { reader.scrollTo(action) } }
            }
        }
        .padding(10).frame(width: 360, height: 238)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(ShelfDesign.line))
        .shadow(color: .black.opacity(0.18), radius: 14, y: 4)
        .onAppear { focused = true }
    }
}
