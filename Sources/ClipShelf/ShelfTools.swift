import SwiftUI
import ClipboardCore

// Command Line Tools ships the State wrapper but lacks the SwiftUI State macro plugin.
private typealias ToolState<Value> = SwiftUI.State<Value>

enum ShelfTool {
    case smart(Pinboard?), template(String)
}

struct PasteTemplate {
    let source: String
    private static let token = #/\{\{([^{}\r\n]+)\}\}/#
    static let builtins = ["date", "time", "uuid", "clipboard"]
    var keys: [String] {
        var seen = Set<String>()
        return source.matches(of: Self.token).compactMap {
            let key = String($0.1).trimmingCharacters(in: .whitespaces)
            return !key.isEmpty && seen.insert(key).inserted ? key : nil
        }
    }
    func render(_ values: [String: String]) -> String {
        source.replacing(Self.token) { match in
            values[String(match.1).trimmingCharacters(in: .whitespaces)] ?? String(match.0)
        }
    }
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
            case .template(let text): TemplateEditor(model: model, source: text)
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

private struct TextResult: View {
    let model: ClipboardModel
    let text: String
    let save: String
    var body: some View {
        HStack {
            Button(L("取消")) { model.tool = nil }
            Spacer()
            Button(L("保存为卡片")) { model.outputText(save, save: true) }.disabled(save.isEmpty || model.locked)
            Button(L("复制结果")) { model.outputText(text) }.disabled(text.isEmpty)
            Button(L("粘贴")) { model.outputText(text, paste: true) }.buttonStyle(.borderedProminent).disabled(text.isEmpty)
        }
    }
}

private struct PreviewText: View {
    let text: String
    var body: some View {
        ScrollView {
            Text(verbatim: text).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding(8)
        }.background(.background, in: RoundedRectangle(cornerRadius: 6)).accessibilityLabel(L("预览"))
    }
}

private struct TemplateEditor: View {
    let model: ClipboardModel
    @ToolState var source: String
    @ToolState private var values = ["date": Date().formatted(date: .numeric, time: .omitted),
                                 "time": Date().formatted(date: .omitted, time: .shortened),
                                 "uuid": UUID().uuidString]
    @ToolState private var unavailable = false

    var body: some View {
        let template = PasteTemplate(source: source)
        let keys = template.keys
        let fields = keys.filter { !PasteTemplate.builtins.contains($0) }
        let result = template.render(values)
        HStack {
            Text(L("粘贴模板")).font(.headline)
            ForEach(PasteTemplate.builtins, id: \.self) { key in
                Button("{{" + key + "}}") { source += "{{" + key + "}}" }
            }
            Text(L("用 {{字段名}} 添加输入框")).font(.caption)
        }
        HStack {
            TextEditor(text: $source).accessibilityLabel(L("粘贴模板"))
            if !fields.isEmpty || keys.contains("clipboard") {
                ScrollView {
                    VStack(alignment: .leading) {
                        if keys.contains("clipboard") {
                            Button(L("填入剪贴板文字")) {
                                values["clipboard"] = model.templateClipboard()
                                unavailable = values["clipboard"] == nil
                            }
                            if unavailable { Text(L("没有可用的剪贴板文字")).font(.caption) }
                        }
                        ForEach(fields, id: \.self) { key in
                            TextField(key, text: Binding(get: { values[key] ?? "" }, set: { values[key] = $0 }))
                        }
                    }
                }.frame(width: 175)
            }
            PreviewText(text: result)
        }
        Text(L("保存保留占位符，复制或粘贴使用预览结果。")).font(.caption).foregroundStyle(.secondary)
        TextResult(model: model, text: keys.contains(where: { values[$0]?.isEmpty != false }) ? "" : result, save: source)
    }
}
