import AppKit
import Testing
@testable import ClipShelf
import ClipboardCore

struct PasteTransformTests {
    private func clip(_ text: String) -> Clip {
        Clip(kind: textClipKind(text), text: text, sourceName: "Test", sourceBundle: "test",
             items: [[Representation(type: "public.utf8-plain-text", data: Data(text.utf8))]], identity: Data(text.utf8))
    }
    private func output(_ action: PasteTransform, _ text: String) throws -> String? {
        try action.convert(clip(text)).flatMap { String(data: $0.data, encoding: .utf8) }
    }
    @Test func textAndLinkConversions() throws {
        #expect(try output(.unique, "b\r\na\nb") == "b\na")
        #expect(try output(.sort, "b\na") == "a\nb")
        #expect(try output(.singleLine, "一\r\n二\n") == "一二")
        #expect(try output(.compactJSON, " { \"abc\" : [ 1 , 2 ] } ") == "{\"abc\":[1,2]}")
        #expect(throws: (any Error).self) { try output(.prettyJSON, "{oops") }
        #expect(try output(.decodeBase64, "???") == nil)
        let text = "你好 +/&"
        let encoded = try #require(try output(.encodeURL, text))
        #expect(encoded.hasSuffix("%20%2B%2F%26"))
        #expect(try output(.decodeURL, encoded) == text)
        let base64 = try #require(try output(.encodeBase64, text))
        #expect(try output(.decodeBase64, base64) == text)
        #expect(try output(.cleanURL, "https://example.com/?a=%2F&UTM_source=test&a=a+b&fbclid=x#x") == "https://example.com/?a=%2F&a=a+b#x")
        #expect(try output(.cleanURL, "https://example.com/?gclid=x") == "https://example.com/")
        #expect(try output(.rgb, "#ffffff") == "rgb(255, 255, 255)")
    }
    @Test func fileAndImageConversions() throws {
        let files = ["/tmp/文 件", "/tmp/f"].map {
            [Representation(type: "public.file-url", data: Data(URL(fileURLWithPath: $0).absoluteString.utf8))]
        }
        let file = Clip(kind: .files, text: "", sourceName: "", sourceBundle: "", items: files, identity: Data())
        let paths = try #require(try PasteTransform.path.convert(file))
        #expect(String(decoding: paths.data, as: UTF8.self) == "/tmp/文 件\n/tmp/f")
        let bitmap = try #require(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 3, pixelsHigh: 2, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
        let png = try #require(bitmap.representation(using: .png, properties: [:]))
        let image = Clip(kind: .image, text: "", sourceName: "", sourceBundle: "",
                         items: [[Representation(type: "public.png", data: png)]], identity: png)
        #expect(!PasteTransform.actions(for: image).contains(.path))
        let jpeg = try #require(try PasteTransform.compress.convert(image))
        #expect(jpeg.type == "public.jpeg")
        #expect(NSBitmapImageRep(data: jpeg.data)?.pixelsWide == 3)
        let text = try #require(try PasteTransform.ocr.convert(image, recognizedText: "Hello"))
        #expect(text.data == Data("Hello".utf8))
    }
    @Test @MainActor func transformPreservesHistoryAndSkipsCancelledOrInvalidResults() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let board = NSPasteboard(name: .init(UUID().uuidString))
        defer { board.releaseGlobally(); try? FileManager.default.removeItem(at: directory) }
        board.clearContents(); board.setString("prior", forType: .string)
        let model = ClipboardModel(pasteboard: board, storageURL: directory.appendingPathComponent("history.plist"),
                                   preferences: isolatedPreferences())
        await model.waitForHistory()
        let original = clip("Hello")
        model.history = History(clips: [original])
        let menu = PasteTransformMenu(original)
        menu.query = "JSON"
        menu.move(1)
        #expect(menu.selected == .compactJSON)
        menu.query = ""
        #expect(menu.selected == .upper)
        model.transformMenu = menu
        var pastes = 0
        model.onTransformedCopy = { pastes += 1 }
        await model.applyTransform(.compactJSON)?.value
        #expect(menu.error != nil)
        let task = model.applyTransform(.lower)
        model.transformMenu = nil
        await task?.value
        #expect(board.string(forType: .string) == "prior" && pastes == 0)
        model.transformMenu = PasteTransformMenu(original)
        await model.applyTransform(.upper)?.value
        #expect(board.string(forType: .string) == "HELLO" && pastes == 1)
        model.poll()
        #expect(model.history.clips == [original])
        #expect(model.transformMenu == nil)
    }
}
