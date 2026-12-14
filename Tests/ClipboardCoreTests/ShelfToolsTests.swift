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
}
