import AppKit
import SwiftUI
import ClipboardCore

// This executable never orders a window onscreen, activates an app, or uses the general pasteboard.
@MainActor final class ScreenshotDelegate: NSObject, NSApplicationDelegate {
    let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
    let temporary = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let domain = "local.clipshelf.docs.\(UUID().uuidString)"
    let board = NSPasteboard(name: .init("ClipShelf-docs-\(UUID().uuidString)"))
    var chinese = false
    var model: ClipboardModel!
    var imageClip: Clip!
    var colorClip: Clip!

    func applicationDidFinishLaunching(_ notification: Notification) {
        Task {
            do {
                try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                try await render(AppLanguage.initial(preferredLanguages: Locale.preferredLanguages))
                print("Rendered isolated screenshots without activating or displaying a window.")
                cleanup(); NSApp.terminate(nil)
            } catch {
                fputs("Screenshot generation failed: \(error)\n", stderr)
                cleanup(); exit(1)
            }
        }
    }
    func cleanup() {
        board.releaseGlobally()
        UserDefaults(suiteName: domain)?.removePersistentDomain(forName: domain)
        try? FileManager.default.removeItem(at: temporary)
    }
    func text(_ value: String, app: String, bundle: String) -> Clip {
        Clip(kind: textClipKind(value), text: value, sourceName: app, sourceBundle: bundle,
             items: [[Representation(type: "public.utf8-plain-text", data: Data(value.utf8))]], identity: Data(value.utf8))
    }
    func color(_ value: String) -> Clip {
        Clip(kind: .color, text: value, sourceName: "Safari", sourceBundle: "com.apple.Safari",
             items: [[Representation(type: "public.utf8-plain-text", data: Data(value.utf8))]], identity: Data(value.utf8))
    }
    func fixture() throws -> History {
        let artwork = NSImage(size: NSSize(width: 1000, height: 640), flipped: false) { rect in
            NSColor(srgbRed: 0.96, green: 0.94, blue: 0.88, alpha: 1).setFill(); rect.fill()
            NSColor(srgbRed: 0.18, green: 0.32, blue: 0.34, alpha: 1).setFill()
            NSBezierPath(roundedRect: NSRect(x: 50, y: 45, width: 900, height: 550), xRadius: 24, yRadius: 24).fill()
            let lines = ["中文搜索 · Chinese search", "设计灵感 / Design notes", "Keep good ideas close.", "LOCAL NOTES   /   2026"]
            for (index, line) in lines.enumerated() {
                (line as NSString).draw(at: NSPoint(x: 90, y: 470 - index * 105), withAttributes: [
                    .font: NSFont.systemFont(ofSize: index == 0 ? 46 : 35, weight: index == 0 ? .semibold : .regular),
                    .foregroundColor: NSColor.white
                ])
            }
            return true
        }
        guard let tiff = artwork.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
              let png = bitmap.representation(using: .png, properties: [:]) else { throw CocoaError(.fileReadCorruptFile) }
        imageClip = Clip(kind: .image, text: chinese ? "设计灵感.png" : "Design notes.png", sourceName: chinese ? "预览" : "Preview",
                         sourceBundle: "com.apple.Preview", items: [[Representation(type: "public.png", data: png)]], identity: png)
        let notes = text(chinese ? "周末计划\n\n✓ 找一家新的咖啡馆\n✓ 整理旅行照片\n✓ 留点时间给好点子" : "Weekend plans\n\n✓ Find a new coffee spot\n✓ Sort the travel photos\n✓ Make room for good ideas", app: chinese ? "备忘录" : "Notes", bundle: "com.apple.Notes")
        let travel = text(chinese ? "京都 · 周末指南\n\n沿河散步，找一家小店。\n书店、庭院和咖啡馆。" : "Kyoto · Weekend guide\n\nTake the scenic route.\nFind a bookshop and a quiet cafe.", app: "Safari", bundle: "com.apple.Safari")
        let reply = text(chinese ? "常用回复\n\n谢谢你的分享！\n期待一起讨论下一步。" : "A thoughtful reply\n\nThanks for sharing!\nLooking forward to the next step.", app: chinese ? "邮件" : "Mail", bundle: "com.apple.mail")
        let pinyin = text("中文搜索\n\n" + (chinese ? "输入中文、全拼或首字母，\n都能找到保存的内容。" : "Find Chinese text with\nfull pinyin or initials."), app: chinese ? "备忘录" : "Notes", bundle: "com.apple.Notes")
        colorClip = color("#3B82F6")
        var result = History(clips: [notes, colorClip, travel, imageClip, reply, pinyin], boards: [
            Pinboard(name: chinese ? "灵感" : "Ideas", color: 1), Pinboard(name: chinese ? "旅行" : "Travel", color: 2),
            Pinboard(name: chinese ? "常用回复" : "Replies", color: 3)
        ])
        for clip in [notes, imageClip!] { result.addToBoard(clipID: clip.id, boardID: result.boards[0].id) }
        result.addToBoard(clipID: travel.id, boardID: result.boards[1].id)
        result.addToBoard(clipID: reply.id, boardID: result.boards[2].id)
        return result
    }
    func shelf() -> some View {
        ShelfView(model: model, dismiss: {}, openSettings: {}, enableCapture: {}, paste: { _, _ in })
    }
    func travelShots() async throws {
        let travel = Pinboard(name: chinese ? "旅行" : "Travel", color: 2)
        var history = History(boards: [Pinboard(name: chinese ? "灵感" : "Ideas", color: 1), travel,
                                      Pinboard(name: chinese ? "常用回复" : "Replies", color: 3)])
        let guide = text("https://example.com/kyoto?day=2&utm_source=mail", app: "Safari", bundle: "com.apple.Safari")
        let meeting = text(chinese ? "集合地点\n\n上午 9:30\n京都站中央口，钟楼下见。" : "Meeting point\n\n9:30 AM\nUnder the clock at Kyoto Station, Central Exit.",
                           app: chinese ? "邮件" : "Mail", bundle: "com.apple.mail")
        let route = text(chinese ? "京都 · 第二天\n\n10:00  河边散步\n12:30  午餐\n14:00  逛旧书店" : "Kyoto · Day two\n\n10:00  Riverside walk\n12:30  Lunch\n14:00  Secondhand books",
                         app: chinese ? "备忘录" : "Notes", bundle: "com.apple.Notes")
        let cafe = text(chinese ? "鸭川边的咖啡馆\n\n营业至 18:00\n周二休息" : "Riverside café\n\nOpen until 6 PM\nClosed on Tuesdays",
                        app: "Safari", bundle: "com.apple.Safari")
        let date = DateComponents(year: 2026, month: 10, day: 17, hour: 9, minute: 12)
        guard let start = Calendar(identifier: .gregorian).date(from: date) else { throw CocoaError(.formatting) }
        for (index, sample) in [guide, meeting, guide, route, cafe].enumerated() {
            var clip = sample
            clip.copiedAt = start.addingTimeInterval(Double(index * 54))
            try history.insert(clip)
        }
        for clip in [guide, meeting, route] { history.addToBoard(clipID: clip.id, boardID: travel.id) }
        history.promote(id: guide.id, at: start.addingTimeInterval(300))
        model.history = history
        model.resetSelection()
        model.showCopyContext(guide)
        guard let context = model.copyContext else { throw CocoaError(.featureUnsupported) }
        try await shot("nearby-copies", ShelfToolPanel(model: model, accessory: .nearby(context), paste: { _, _ in }), width: 1312, height: 336)
        guard model.copyContext?.occurrences == [0, 2], model.copyContext?.index == 2 else { throw CocoaError(.featureUnsupported) }
        model.closeCopyContext()
        history.linkApp("com.apple.Safari", to: travel.id)
        model.history = history
        model.prepareForApp(bundleID: "com.apple.Safari", name: "Safari")
        guard model.selectedBoardID == travel.id else { throw CocoaError(.featureUnsupported) }
        try await shot("linked-collection", shelf(), width: 800, height: 336)
        model.prepareForApp(bundleID: nil, name: nil)
        let menu = PasteTransformMenu(guide)
        model.transformMenu = menu
        try await shot("transform", VStack(spacing: 4) {
            ShelfToolPanel(model: model, accessory: .transform(menu), paste: { _, _ in }).frame(width: 376, height: 254)
            shelf().frame(height: 336)
        }, width: 1056, height: 594)
        model.transformMenu = nil
    }
    func hasPendingImageAnalysis(in view: NSView) -> Bool {
        if let image = view as? LiveTextImageView {
            return !image.status.isHidden && image.status.stringValue == L("正在识别图片文字…")
        }
        return view.subviews.contains { hasPendingImageAnalysis(in: $0) }
    }
    func shot<V: View>(_ name: String, _ view: V, width: CGFloat = 1180, height: CGFloat = 310, dark: Bool = false) async throws {
        let appearance = NSAppearance(named: dark ? .darkAqua : .aqua)!
        NSApp.appearance = appearance
        let hosting = NSHostingView(rootView: view.environment(\.colorScheme, dark ? .dark : .light)
            .frame(width: width, height: height).background(ShelfDesign.canvas))
        hosting.sizingOptions = []
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: width, height: height), styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false; window.appearance = appearance
        window.contentView = hosting
        hosting.frame = NSRect(x: 0, y: 0, width: width, height: height)
        hosting.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(350))
        for _ in 0..<200 {
            if !hasPendingImageAnalysis(in: hosting) { break }
            try await Task.sleep(for: .milliseconds(100))
        }
        guard !hasPendingImageAnalysis(in: hosting) else { throw CocoaError(.featureUnsupported) }
        hosting.layoutSubtreeIfNeeded(); hosting.displayIfNeeded()
        guard let bitmap = hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds) else { throw CocoaError(.fileWriteUnknown) }
        hosting.cacheDisplay(in: hosting.bounds, to: bitmap)
        guard let jpeg = bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.9]) else { throw CocoaError(.fileWriteUnknown) }
        try jpeg.write(to: directory.appendingPathComponent("\(name)-\(chinese ? "zh" : "en").jpg"))
        print("Rendered \(name)-\(chinese ? "zh" : "en").jpg (\(bitmap.pixelsWide)×\(bitmap.pixelsHigh))")
        window.close()
    }
    func render(_ language: AppLanguage) async throws {
        chinese = language == .chinese
        AppLocalization.shared.language = language
        let defaults = UserDefaults(suiteName: domain)!
        let preferences = Preferences(defaults: defaults)
        preferences.language = language; preferences.linkPreviews = false
        preferences.appearance = .light
        let storage = temporary.appendingPathComponent("\(language.rawValue)/history.plist")
        model = ClipboardModel(pasteboard: board, storageURL: storage, preferences: preferences, searchIndex: MemorySearchIndex())
        await model.waitForHistory()
        guard !model.locked else { throw CocoaError(.fileReadUnknown) }
        model.history = try fixture(); model.resetSelection()
        await model.waitForImageText()
        guard model.imageTextError == nil else { throw CocoaError(.featureUnsupported) }
        try await shot("clipboard", shelf(), width: 1300, height: 336)
        let originalHistory = model.history
        for value in ["#F8FAFC", "#0F172A", "#FACC15", "#EA4336"] { try model.history.insert(color(value)) }
        model.searchShown = true; model.filter = .color; await model.waitForSearch()
        try await shot("color-cards", shelf(), width: 1320)
        try await shot("color-preview", ClipPreview(clip: colorClip, model: model, close: {}), width: 660, height: 450)
        model.history = originalHistory; model.clearSearch(); model.searchShown = false; model.resetSelection()
        preferences.appearance = .dark
        try await shot("clipboard-dark", shelf(), width: 1300, height: 336, dark: true)
        preferences.appearance = .light
        model.searchShown = true; model.query = "zhongwen"; await model.waitForSearch()
        try await shot("search-pinyin", shelf())
        model.query = "zw"; await model.waitForSearch()
        try await shot("search-initials", shelf())
        model.filter = .image; model.query = "中文"; await model.waitForSearch()
        guard !model.imageTextHighlights(for: imageClip).isEmpty else { throw CocoaError(.featureUnsupported) }
        try await shot("image-search", shelf())
        try await shot("image-preview", ClipPreview(clip: imageClip, model: model, close: {}), width: 1000, height: 678)
        model.clearSearch(); model.searchShown = true
        model.selectedSourceIDs = Set(model.sourceApps.prefix(3).map(\.id))
        try await shot("source-filters", shelf())
        model.clearSearch(); model.searchShown = false; model.selectedBoardID = model.history.boards[0].id; model.resetSelection()
        model.selection.selectAll(in: model.visible.map(\.id))
        try await shot("collections", shelf())
        model.selectedBoardID = nil; model.resetSelection(); model.updateQuickPasteModifier(.command)
        try await Task.sleep(for: .milliseconds(180))
        try await shot("quick-paste", shelf())
        model.updateQuickPasteModifier([])
        model.stackPasteAvailable = true; model.stackIDs = Array(model.history.clips.prefix(3).map(\.id)); model.startStack(includeSelection: false)
        try await shot("sequential-paste", StackView(model: model, openSettings: {}, finish: {}), width: 360, height: 440)
        try await shot("settings", SettingsView(model: model, preferences: preferences, changeShortcut: { _, _ in }, recordingChanged: { _ in }, enableCapture: {}), width: 820, height: 650)
        let keyboardState = SettingsState(); keyboardState.page = .shortcuts
        try await shot("settings-shortcuts", SettingsView(model: model, preferences: preferences, changeShortcut: { _, _ in }, recordingChanged: { _ in }, enableCapture: {}, state: keyboardState), width: 820, height: 650)
        model.finishStack()
        preferences.retention = .forever // Keep the fixed dates in the trip example.
        try await travelShots()
        guard await model.finishPendingStorage() else { throw CocoaError(.fileWriteUnknown) }
        model = nil
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    app.setActivationPolicy(.prohibited)
    let delegate = ScreenshotDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}
