import AppKit
import Carbon
import Testing
import ClipboardCore
@testable import ClipShelf

struct ShelfToolsTests {
    @Test func rulePickerHandlesMultipleAppsAndLegacyNames() {
        let first = SourceApplication(name: "Notes", bundle: "com.apple.Notes")
        let other = SourceApplication(name: "Notes", bundle: "org.example.notes")
        let fallback = SourceApplication(name: "工具", bundle: "")
        var rule = BoardRule()
        rule.apps = "Safari，NOTES"
        rule.toggleSource(first)
        #expect(rule.sources == ["Safari"])
        rule.toggleSource(first)
        rule.toggleSource(other)
        rule.toggleSource(fallback)
        #expect(rule.sources == ["Safari", first.bundle, other.bundle, "工具"])
        rule.toggleSource(first)
        #expect(rule.sources == ["Safari", other.bundle, "工具"])
        #expect(fallback.matches("gj"))
        let cards = [first, other, fallback].map { app in
            Clip(kind: .text, text: app.id, sourceName: app.name, sourceBundle: app.bundle, items: [], identity: Data(app.id.utf8))
        }
        #expect(rule.matches(in: cards) == Array(cards.dropFirst()))
        rule.apps = ""
        #expect(rule.matches(in: cards) == cards)
        #expect(!rule.valid)
    }

    @Test @MainActor func panelShortcutsRoundTripAndRespectExistingBindings() throws {
        let suite = "ClipShelf.keys." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        for action in ShortcutAction.allCases {
            #expect(preferences.shortcutError(action.defaultBinding, for: action) == nil)
        }
        let binding = ShortcutAction.template.defaultBinding
        #expect(preferences.shortcutError(binding, for: .merge) != nil)
        preferences.setBinding(binding, for: .nextBoard)
        #expect(preferences.binding(for: .template) == nil)
        let custom = KeyBinding(keyCode: UInt32(kVK_ANSI_B), modifiers: UInt32(cmdKey), key: "B")
        preferences.setBinding(custom, for: .template)
        preferences.setBinding(nil, for: .merge)
        let restored = Preferences(defaults: defaults)
        #expect(restored.binding(for: .merge) == nil)
        #expect(restored.binding(for: .template) == custom)
        let event = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: .command, timestamp: 0,
            windowNumber: 0, context: nil, characters: "b", charactersIgnoringModifiers: "b", isARepeat: false, keyCode: UInt16(kVK_ANSI_B)))
        #expect(restored.panelAction(for: event) == .template)
        #expect(restored.shortcutError(KeyBinding(keyCode: 8, modifiers: UInt32(cmdKey), key: "C"), for: .merge) != nil)
        for action in ShortcutAction.allCases { restored.setBinding(action.defaultBinding, for: action) }
        #expect(restored.panelAction(for: event) == nil)
        #expect(restored.binding(for: .merge) == ShortcutAction.merge.defaultBinding)
    }

    @Test func panelsStayAboveShelfOnSmallAndOffsetScreens() {
        for screen in [NSRect(x: -1440, y: 90, width: 1440, height: 900), NSRect(x: 0, y: 0, width: 720, height: 600)] {
            let shelf = ShelfGeometry.shown(in: screen)
            let visible = screen.insetBy(dx: 16, dy: 28)
            for size in [CGSize(width: 776, height: 292), CGSize(width: 376, height: 254), CGSize(width: shelf.width, height: 336)] {
                let frame = ShelfGeometry.tool(above: shelf, visible: visible, size: size)
                #expect(frame.minY > shelf.maxY)
                #expect(visible.contains(frame))
                #expect(frame.height > 0)
            }
        }
    }

    @Test @MainActor func panelActionsUseCurrentSelection() throws {
        let model = ClipboardModel(demo: true, preferences: isolatedPreferences())
        let clips = ["one", "two"].map { Clip(kind: .text, text: $0, sourceName: "Notes", sourceBundle: "notes", items: [], identity: Data($0.utf8)) }
        model.history = History(clips: clips)
        model.resetSelection()
        model.performPanelAction(.merge)
        #expect(model.tool == nil)
        model.performPanelAction(.template)
        guard case .template("one") = model.tool else { Issue.record("Wrong template source"); return }
        model.selection.selectAll(in: model.visibleIDs)
        model.performPanelAction(.merge)
        guard case .merge(let chosen) = model.tool else { Issue.record("Missing merge"); return }
        #expect(chosen == clips)
        model.performPanelAction(.smartBoard)
        guard case .smart(nil) = model.tool else { Issue.record("Missing rule editor"); return }
        model.choosingRuleSources = true
        model.tool = nil
        #expect(!model.choosingRuleSources)
    }

    @Test func templateSubstitutionIsSinglePass() {
        let template = PasteTemplate(source: "{{date}} {{ 项目 }} {{项目}} {{clipboard}} {{uuid}}")
        #expect(template.keys == ["date", "项目", "clipboard", "uuid"])
        let result = template.render(["date": "2026", "项目": "A", "clipboard": "{{date}}"])
        #expect(result == "2026 A A {{date}} {{uuid}}")
    }

    @Test func mergePreservesOrderAndEscapesJSON() throws {
        var options = MergeOptions()
        options.separator = "custom"; options.custom = " / "
        options.unique = true; options.stripEmpty = true
        let input = ["b", "a\n \nc", "b", "\n"]
        #expect(options.render(input) == "b / a\nc")
        options.format = .numbered
        #expect(options.render(input) == "1. b\n2. a\n   c")
        options.format = .markdown
        #expect(options.render(input) == "- b\n- a\n  c")
        options.format = .json
        let values = ["a\"b", "中文\nx", "\\"]
        let decoded = try JSONDecoder().decode([String].self, from: Data(options.render(values).utf8))
        #expect(decoded == values)
    }

    @Test func smartMembershipIsDynamicAndDoesNotPinOrExposeRules() throws {
        let clip = Clip(kind: .text, text: "Demo", sourceName: "Notes", sourceBundle: "notes", items: [], identity: Data("Demo".utf8))
        var history = History(clips: [clip], boards: [])
        var rule = BoardRule()
        #expect(throws: HistoryError.self) { try history.saveSmartBoard(id: nil, name: "Demo", rule: rule) }
        rule.apps = "Notes, OtherApp"
        let id = try history.saveSmartBoard(id: nil, name: "Demo", rule: rule)
        history.addToBoard(clipID: clip.id, boardID: id)
        #expect(history.boards.first?.clipIDs.isEmpty == true)
        let request: [String: Any] = ["id": 1, "method": "tools/call", "params": ["name": "list_pinboards", "arguments": [String: Any]()]]
        let reply = try #require(MCPService.response(request, history: history, authorized: true))
        let json = String(decoding: try JSONSerialization.data(withJSONObject: reply), as: UTF8.self)
        #expect(json.contains(clip.id.uuidString))
        #expect(!json.contains("OtherApp"))
        history.prune(before: clip.copiedAt.addingTimeInterval(1))
        #expect(history.clips.isEmpty)
    }

    @Test @MainActor func smartBoardAndGeneratedTextUseIsolatedStorage() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let url = directory.appendingPathComponent("history.plist")
        let pasteboard = NSPasteboard(name: .init(UUID().uuidString))
        defer { pasteboard.releaseGlobally(); try? FileManager.default.removeItem(at: directory) }
        let model = ClipboardModel(pasteboard: pasteboard, storageURL: url, preferences: isolatedPreferences())
        await model.waitForHistory()
        let board = try #require(model.history.boards.first)
        model.selectBoard(board.id)
        model.outputText("My {{project}}", save: true)
        let original = try #require(model.visible.first)
        #expect(model.history.boards.first?.clipIDs == [original.id])
        var rule = BoardRule()
        rule.apps = "Notes， clipshelf"; rule.contains = "MY"; rule.kinds = [.text, .link]; rule.days = 7
        #expect(rule.matches(in: [original], now: original.copiedAt.addingTimeInterval(8 * 86400)).isEmpty)
        var promoted = History(clips: [original])
        let later = original.copiedAt.addingTimeInterval(9 * 86400)
        promoted.promote(id: original.id, at: later)
        #expect(rule.matches(in: promoted.clips, now: later).isEmpty)
        model.saveRule(nil, name: "Projects", rule: rule)
        let id = try #require(model.selectedBoardID)
        model.prepareForApp(bundleID: "com.apple.Safari", name: "Safari")
        let smart = try #require(model.history.boards.last)
        model.toggleAppLink(to: smart)
        #expect(model.visibleIDs == [original.id])
        #expect(model.history.boards.last?.clipIDs.isEmpty == true)
        #expect(!model.drop(["clip:" + original.id.uuidString], on: smart))
        rule.apps = "Safari"
        model.saveRule(smart, name: "Projects", rule: rule)
        #expect(model.visible.isEmpty)
        rule.apps = "ClipShelf"
        model.saveRule(smart, name: "Projects", rule: rule)
        #expect(model.visibleIDs == [original.id])
        model.remove(original)
        #expect(model.history.clips.count == 1)
        model.outputText("My second", save: true)
        model.selectBoard(id)
        #expect(model.visible.count == 2)
        model.outputText("third", save: true)
        model.selectBoard(id)
        #expect(model.visible.count == 2)
        var pasted = false
        model.onTransformedCopy = { pasted = true }
        model.outputText("My result", paste: true)
        #expect(pasted)
        #expect(model.templateClipboard() == "My result")
        #expect(model.history.clips.count == 3)
        pasteboard.clearContents()
        let item = NSPasteboardItem()
        item.setString("private", forType: .string)
        item.setString("1", forType: .init("org.nspasteboard.ConcealedType"))
        pasteboard.writeObjects([item])
        #expect(model.templateClipboard() == nil)
        let completed = await model.finishPendingStorage()
        #expect(completed)
        let restored = try History.load(from: url)
        #expect(restored.boards.last?.rule == rule)
        #expect(restored.boards.last?.linkedApps == ["com.apple.Safari"])
    }
}
