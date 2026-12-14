import SwiftUI
import ClipboardCore

// Command Line Tools ships the State wrapper but lacks the SwiftUI State macro plugin.
private typealias ToolState<Value> = SwiftUI.State<Value>

enum ShelfTool {
    case smart(Pinboard?)
}

enum ShelfAccessory {
    case tool(ShelfTool), transform(PasteTransformMenu), nearby(CopyContext)

    func size(shelfWidth: CGFloat) -> CGSize {
        switch self {
        case .tool: return CGSize(width: 776, height: 292)
        case .transform: return CGSize(width: 376, height: 254)
        case .nearby: return CGSize(width: shelfWidth, height: 336)
        }
    }
}

struct ShelfToolPanel: View {
    @ObservedObject var model: ClipboardModel
    let accessory: ShelfAccessory
    let paste: ([Clip], Bool) -> Void

    var body: some View {
        GeometryReader { proxy in
            let size = accessory.size(shelfWidth: proxy.size.width)
            if proxy.size.width < size.width || proxy.size.height < size.height {
                ScrollView([.horizontal, .vertical]) { content.frame(width: size.width, height: size.height) }
            } else {
                content.frame(width: proxy.size.width, height: proxy.size.height)
            }
        }.tint(ShelfDesign.accent)
    }

    @ViewBuilder private var content: some View {
        switch accessory {
        case .transform(let menu):
            PasteTransformPanel(menu: menu, apply: { model.applyTransform($0) }, dismiss: { model.transformMenu = nil })
        case .nearby(let context):
            CopyContextView(context: context, model: model, language: model.preferences.language, paste: paste)
                .background { ShelfGlassBackground() }.clipShape(RoundedRectangle(cornerRadius: 22))
        case .tool(let tool): editor(tool)
        }
    }

    private func editor(_ tool: ShelfTool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            switch tool {
            case .smart(let board): RuleEditor(model: model, board: board)
            }
        }
        .padding(16).frame(maxWidth: 760, maxHeight: 276)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.16), radius: 10).padding(8)
    }
}

private struct RuleEditor: View {
    let model: ClipboardModel
    let board: Pinboard?
    @ToolState private var name: String
    @ToolState private var rule: BoardRule

    init(model: ClipboardModel, board: Pinboard?) {
        self.model = model; self.board = board
        _name = State(initialValue: board?.name ?? "")
        _rule = State(initialValue: board?.rule ?? BoardRule())
    }
    var body: some View {
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        HStack {
            Text(L("智能收藏集")).font(.headline)
            TextField(L("名称"), text: $name)
            Picker(L("时间范围"), selection: $rule.days) {
                Text(L("不限时间")).tag(0)
                ForEach([1, 7, 30, 90, 365], id: \.self) { Text(L("最近 %@ 天", $0)).tag($0) }
            }.frame(width: 210)
        }
        HStack {
            ForEach(ClipKind.allCases, id: \.self) { kind in
                Toggle(kind.label, isOn: Binding(get: { rule.kinds.contains(kind) }, set: {
                    if $0 { rule.kinds.insert(kind) } else { rule.kinds.remove(kind) }
                })).toggleStyle(.button)
            }
            Text(L("不选则匹配所有类型")).font(.caption).foregroundStyle(.secondary)
        }
        TextField(L("来源应用或 Bundle ID，多个用逗号分隔"), text: $rule.apps)
        TextField(L("内容包含"), text: $rule.contains)
        Text(L("同时满足各项条件。结果随历史更新，不会自动固定。")).foregroundStyle(.secondary)
        HStack {
            Spacer()
            Button(L("取消")) { model.tool = nil }
            Button(L("保存")) { model.saveRule(board, name: title, rule: rule) }
                .buttonStyle(.borderedProminent).disabled(title.isEmpty || title.count > 80 || !rule.valid)
        }
    }
}
