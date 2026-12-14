import SwiftUI
import ClipboardCore

// Command Line Tools ships the State wrapper but lacks the SwiftUI State macro plugin.
private typealias ToolState<Value> = SwiftUI.State<Value>

enum ShelfTool {
    case smart(Pinboard?), template(String), merge([Clip])
    static func canMerge(_ clips: [Clip]) -> Bool {
        clips.count > 1 && clips.allSatisfy { [.text, .link, .color].contains($0.kind) }
    }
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

struct MergeOptions {
    enum Format: String, CaseIterable {
        case plain = "普通文本", markdown = "Markdown", numbered = "编号列表", json = "JSON"
    }
    var format = Format.plain
    var separator = "\n"
    var custom = ""
    var unique = false
    var stripEmpty = false

    func render(_ cards: [String]) -> String {
        var seen = Set<String>()
        let parts = cards.compactMap { text -> String? in
            let value = stripEmpty ? text.components(separatedBy: .newlines).filter {
                !$0.trimmingCharacters(in: .whitespaces).isEmpty
            }.joined(separator: "\n") : text
            guard !value.isEmpty, !unique || seen.insert(value).inserted else { return nil }
            return value
        }
        switch format {
        case .plain: return parts.joined(separator: separator == "custom" ? custom : separator)
        case .markdown, .numbered:
            return parts.enumerated().map { index, text in
                let prefix = format == .markdown ? "- " : "\(index + 1). "
                return prefix + text.replacingOccurrences(of: "\n", with: "\n" + String(repeating: " ", count: prefix.count))
            }.joined(separator: "\n")
        case .json:
            guard let data = try? JSONEncoder().encode(parts) else { return "" }
            return String(decoding: data, as: UTF8.self)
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
            case .merge(let clips): MergeEditor(model: model, clips: clips)
            }
        }
        .padding(16).frame(maxWidth: 760, maxHeight: 276)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.16), radius: 10).padding(8)
    }
}

extension SourceApplication {
    static func installedForRules() -> [SourceApplication] {
        let manager = FileManager.default
        let roots = manager.urls(for: .applicationDirectory, in: [.localDomainMask, .systemDomainMask, .userDomainMask])
        var result = [SourceApplication]()
        for root in roots + roots.map({ $0.appendingPathComponent("Utilities") }) {
            let urls = try? manager.contentsOfDirectory(at: root, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
            for url in urls ?? [] where url.pathExtension == "app" {
                guard let id = Bundle(url: url)?.bundleIdentifier, !id.isEmpty else { continue }
                let name = manager.displayName(atPath: url.path)
                result.append(SourceApplication(name: name.hasSuffix(".app") ? String(name.dropLast(4)) : name, bundle: id))
            }
        }
        return result.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    func matchesRuleSource(_ value: String) -> Bool {
        name.caseInsensitiveCompare(value) == .orderedSame || bundle.caseInsensitiveCompare(value) == .orderedSame
    }
}

extension BoardRule {
    mutating func toggleSource(_ app: SourceApplication) {
        var next = sources
        if next.contains(where: app.matchesRuleSource) {
            next.removeAll(where: app.matchesRuleSource)
        } else {
            next.append(app.bundle.isEmpty ? app.name : app.bundle)
        }
        apps = next.joined(separator: ", ")
    }
}

private struct RuleSourcePicker: View {
    let history: [SourceApplication]
    let installed: [SourceApplication]
    @Binding var rule: BoardRule
    let done: () -> Void
    @ToolState private var query = ""

    private var results: [SourceApplication] {
        var seen = Set<String>()
        let term = query.trimmingCharacters(in: .whitespaces)
        return (history + installed).filter {
            seen.insert($0.id.lowercased()).inserted &&
                (term.isEmpty || $0.matches(term) || $0.bundle.localizedStandardContains(term))
        }
    }

    var body: some View {
        let sources = rule.sources
        let apps = results
        HStack {
            Text(L("来源应用")).font(.headline)
            TextField(L("搜索应用名称或 Bundle ID"), text: $query)
            Button(L("不限来源")) { rule.apps = "" }.disabled(sources.isEmpty)
            Button(L("完成"), action: done).buttonStyle(.borderedProminent)
        }
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 4) {
                ForEach(apps) { app in
                    let selected = sources.contains(where: app.matchesRuleSource)
                    Button { rule.toggleSource(app) } label: {
                        HStack {
                            Image(nsImage: SourceAppearance.forApp(app.bundle, fallback: "app").icon)
                                .resizable().frame(width: 24, height: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(app.name).lineLimit(1)
                                if !app.bundle.isEmpty {
                                    Text(app.bundle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                }
                            }
                            Spacer()
                            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selected ? ShelfDesign.accent : Color.secondary.opacity(0.5))
                        }.padding(6).contentShape(Rectangle())
                            .background(selected ? ShelfDesign.accent.opacity(0.1) : Color.clear, in: RoundedRectangle(cornerRadius: 8))
                    }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            if apps.isEmpty { Text(L("没有找到匹配的内容")).foregroundStyle(.secondary) }
        }
        HStack {
            Text(L("已选 %@ 个来源应用", sources.count)).font(.caption)
            TextField(L("来源应用或 Bundle ID，多个用逗号分隔"), text: $rule.apps)
        }
    }
}

private struct RuleEditor: View {
    @ObservedObject var model: ClipboardModel
    let board: Pinboard?
    @ToolState private var name: String
    @ToolState private var rule: BoardRule
    @ToolState private var installed: [SourceApplication] = []

    init(model: ClipboardModel, board: Pinboard?) {
        self.model = model; self.board = board
        _name = State(initialValue: board?.name ?? "")
        _rule = State(initialValue: board?.rule ?? BoardRule())
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if model.choosingRuleSources {
                RuleSourcePicker(history: model.sourceApps, installed: installed, rule: $rule) { model.choosingRuleSources = false }
            } else {
                form
            }
        }.task {
            guard !model.demo else { return }
            let choices = await Task.detached(priority: .utility) { SourceApplication.installedForRules() }.value
            if !Task.isCancelled { installed = choices }
        }
    }
    @ViewBuilder private var form: some View {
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
        let apps = model.sourceApps + installed
        let names = rule.sources.map { value in apps.first { $0.matchesRuleSource(value) }?.name ?? value }
        Button { model.choosingRuleSources = true } label: {
            HStack {
                Label(L("选择来源应用…"), systemImage: "square.grid.2x2")
                Spacer()
                Text(names.isEmpty ? L("不限来源") : names.joined(separator: ", ")).lineLimit(1).foregroundStyle(.secondary)
                Image(systemName: "chevron.right").font(.caption)
            }.frame(maxWidth: .infinity)
        }.help(rule.apps.isEmpty ? L("不限来源") : rule.apps)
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

private struct MergeEditor: View {
    let model: ClipboardModel
    @ToolState var clips: [Clip]
    @ToolState private var options = MergeOptions()

    var body: some View {
        let result = options.render(clips.map(\.text))
        HStack {
            Text(L("合并粘贴")).font(.headline)
            Button(L("反转顺序")) { clips.reverse() }
            Toggle(L("去除重复项"), isOn: $options.unique)
            Toggle(L("移除空行"), isOn: $options.stripEmpty)
            Spacer()
            Picker(L("格式"), selection: $options.format) {
                ForEach(MergeOptions.Format.allCases, id: \.self) { Text(L($0.rawValue)).tag($0) }
            }.frame(width: 180)
        }
        HStack {
            VStack {
                List {
                    ForEach(clips) { clip in
                        HStack {
                            Image(systemName: "line.3.horizontal").foregroundStyle(.secondary)
                            Text(verbatim: clip.text).lineLimit(1)
                        }
                    }.onMove { clips.move(fromOffsets: $0, toOffset: $1) }
                }.listStyle(.plain)
                if options.format == .plain {
                    HStack {
                        Picker(L("分隔符"), selection: $options.separator) {
                            Text(L("换行")).tag("\n")
                            Text(L("空格")).tag(" ")
                            Text(L("逗号")).tag(",")
                            Text("Tab").tag("\t")
                            Text(L("自定义")).tag("custom")
                        }
                        if options.separator == "custom" { TextField(L("分隔符"), text: $options.custom) }
                    }
                }
            }
            PreviewText(text: result)
        }
        TextResult(model: model, text: result, save: result)
    }
}
