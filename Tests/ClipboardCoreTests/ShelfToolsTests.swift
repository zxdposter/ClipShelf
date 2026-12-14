import AppKit
import Carbon
import Testing
import ClipboardCore
@testable import ClipShelf

struct ShelfToolsTests {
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
