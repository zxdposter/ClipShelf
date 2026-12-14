import AppKit
import SwiftUI
import Testing
@testable import ClipShelf
import ClipboardCore

struct CopyContextTests {
    private func clip(_ text: String, _ seconds: Int, source: String = "Notes") -> Clip {
        let data = Data(text.utf8)
        return Clip(kind: .text, text: text, sourceName: source, sourceBundle: "app.\(source)",
                    items: [[Representation(type: "public.utf8-plain-text", data: data)]],
                    identity: data, copiedAt: Date(timeIntervalSince1970: Double(seconds)))
    }

    @Test func duplicateCopiesKeepTimeAndSourceAcrossPromotionAndReload() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("history.plist")
        let first = clip("A", 10), middle = clip("B", 20)
        var history = History(clips: [middle, first])
        try history.save(to: url)
        history = try History.load(from: url)
        history.promote(id: middle.id, at: Date(timeIntervalSince1970: 22))
        try history.insert(clip("A", 30, source: "Safari"))
        history.promote(id: first.id, at: Date(timeIntervalSince1970: 40))
        try history.save(to: url)
        let loaded = try History.load(from: url)
        #expect(loaded.clips.count == 2)
        let entries = loaded.copyTimeline()
        #expect(entries.map(\.id) == [first.id, middle.id, first.id])
        #expect(entries.map(\.sourceName) == ["Notes", "Notes", "Safari"])
        #expect(entries.map(\.sourceBundle) == ["app.Notes", "app.Notes", "app.Safari"])
        #expect(entries.map(\.copiedAt.timeIntervalSince1970) == [10, 20, 30])
    }

    @Test func editsDeletionUndoAndRetentionKeepOnlySurvivingCopies() throws {
        let original = clip("original", 1)
        var history = History(clips: [original])
        try history.insert(clip("edited", 2))
        try history.insert(clip("original", 3))
        try history.editText(id: original.id, text: "edited")
        #expect(history.copyTimeline().map(\.text) == ["edited", "edited", "edited"])
        let deletion = history.deletion(for: [original.id])
        history.remove(id: original.id)
        #expect(history.copyTimeline().isEmpty)
        let fresh = clip("edited", 4)
        try history.insert(fresh)
        try history.restore(deletion)
        #expect(history.copyTimeline().map(\.copiedAt.timeIntervalSince1970) == [1, 2, 3, 4])
        let cutoff = Date(timeIntervalSince1970: 3)
        #expect(history.needsPruning(before: cutoff))
        history.prune(before: cutoff)
        #expect(!history.needsPruning(before: cutoff))
        #expect(history.copyTimeline().map(\.copiedAt.timeIntervalSince1970) == [3, 4])
        history.addToBoard(clipID: fresh.id, boardID: try #require(history.boards.first?.id))
        history.prune(before: .distantFuture)
        #expect(history.copyTimeline().map(\.id) == [fresh.id])
        #expect(!history.needsPruning(before: .distantFuture))
        history.removeBoard(id: try #require(history.boards.first?.id))
        history.removeUnpinned()
        #expect(history.copyTimeline().isEmpty)
    }

    @Test @MainActor func contextFindsCopiesOutsideFilteredBoardAndReturnsToSelection() async throws {
        let model = ClipboardModel(demo: true, preferences: isolatedPreferences())
        let original = clip("needle", 1)
        var history = History(clips: [original])
        let boardID = try #require(history.boards.first?.id)
        history.addToBoard(clipID: original.id, boardID: boardID)
        try history.insert(clip("other", 2))
        try history.insert(clip("needle", 3))
        try history.insert(clip("next", 4))
        model.history = history
        model.selectBoard(boardID)
        model.query = "needle"
        await model.waitForSearch()
        model.showCopyContext(original)
        let context = try #require(model.copyContext)
        await context.load(model.history)
        #expect(context.occurrences == [0, 2])
        #expect(context.index == 2)
        context.select(context.earlier)
        #expect(context.index == 0 && context.earlier == nil)
        context.move(-1)
        #expect(context.index == 0)
        context.move(1)
        #expect(context.selected?.text == "other")
        context.select(context.later)
        context.move(1)
        #expect(context.selected?.text == "next")
        model.closeCopyContext()
        #expect(model.visibleIDs == [original.id])
        #expect(model.selectedID == original.id && model.query == "needle" && model.selectedBoardID == boardID)
        model.showCopyContext(original)
        model.clearUnpinned()
        #expect(model.copyContext == nil)
    }

    @Test @MainActor func contextScrollsToLatestOccurrenceOnOpen() async throws {
        let model = ClipboardModel(demo: true, preferences: isolatedPreferences())
        let cards = (0..<80).map { clip("card \($0)", $0) }
        model.history = History(clips: cards)
        model.showCopyContext(cards[65])
        let window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 1180, height: 336),
                              styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        let context = try #require(model.copyContext)
        let host = NSHostingView(rootView: ShelfToolPanel(model: model, accessory: .nearby(context), paste: { _, _ in }))
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        func scrolls(_ view: NSView) -> [NSScrollView] {
            (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrolls)
        }
        func atAnchor() -> Bool {
            scrolls(host).contains { $0.contentView.bounds.minX > 60 * ShelfCardLayout.width }
        }
        for _ in 0..<60 where !atAnchor() { try await Task.sleep(for: .milliseconds(50)) }
        #expect(model.copyContext?.index == 65)
        #expect(atAnchor())
    }
}
