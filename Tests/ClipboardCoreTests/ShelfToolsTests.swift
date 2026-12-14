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
}
