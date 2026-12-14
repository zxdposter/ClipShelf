import AppKit
import ClipboardCore

enum PasteTransform: String, Sendable {
    case upper = "转为大写", lower = "转为小写", trim = "移除首尾空白", singleLine = "移除换行"
    case sort = "按行排序", unique = "按行去重"
    case prettyJSON = "格式化 JSON", compactJSON = "压缩 JSON"
    case encodeURL = "URL 编码", decodeURL = "URL 解码"
    case encodeBase64 = "Base64 编码", decodeBase64 = "Base64 解码"
    case cleanURL = "移除链接追踪参数", host = "提取域名", markdown = "转为 Markdown 链接"
    case path = "完整路径", name = "文件名", directory = "所在目录"
    case rgb = "RGB", hsl = "HSL", hex = "HEX"
    case png = "转为 PNG", jpeg = "转为 JPEG", compress = "压缩为 JPEG", ocr = "提取图片文字"

    static func actions(for clip: Clip) -> [Self] {
        let files: [Self] = [.path, .name, .directory]
        switch clip.kind {
        case .text:
            return [.upper, .lower, .trim, .singleLine, .sort, .unique, .prettyJSON, .compactJSON,
                    .encodeURL, .decodeURL, .encodeBase64, .decodeBase64]
        case .link: return [.cleanURL, .host, .markdown, .encodeURL, .decodeURL]
        case .color: return [.rgb, .hsl, .hex]
        case .files: return files
        case .image: return [.ocr, .png, .jpeg, .compress] + (filePreviewURLs(clip).isEmpty ? [] : files)
        }
    }

    func convert(_ clip: Clip, recognizedText: String? = nil) throws -> Representation? {
        let text = clip.text
        let result: String?
        switch self {
        case .upper: result = text.uppercased()
        case .lower: result = text.lowercased()
        case .trim: result = text.trimmingCharacters(in: .whitespacesAndNewlines)
        case .singleLine: result = text.filter { !$0.isNewline }
        case .sort, .unique:
            let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
            var seen = Set<Substring>()
            result = (self == .sort ? lines.sorted() : lines.filter { seen.insert($0).inserted }).joined(separator: "\n")
        case .prettyJSON, .compactJSON:
            let object = try JSONSerialization.jsonObject(with: Data(text.utf8), options: .fragmentsAllowed)
            var options: JSONSerialization.WritingOptions = [.fragmentsAllowed, .withoutEscapingSlashes]
            if self == .prettyJSON { options.insert(.prettyPrinted) }
            result = String(decoding: try JSONSerialization.data(withJSONObject: object, options: options), as: UTF8.self)
        case .encodeURL:
            result = text.addingPercentEncoding(withAllowedCharacters: .alphanumerics.union(CharacterSet(charactersIn: "-._~")))
        case .decodeURL: result = text.removingPercentEncoding
        case .encodeBase64: result = Data(text.utf8).base64EncodedString()
        case .decodeBase64:
            result = Data(base64Encoded: text.filter { !$0.isWhitespace }).flatMap { String(data: $0, encoding: .utf8) }
        case .host: result = safeLinkURL(clip)?.host
        case .markdown:
            guard let url = safeLinkURL(clip), let host = url.host else { return nil }
            let label = (clip.title ?? host).replacingOccurrences(of: "]", with: "\\]")
            result = "[\(label)](<\(url.absoluteString)>)"
        case .cleanURL:
            guard let url = safeLinkURL(clip), var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }
            if let query = parts.percentEncodedQuery {
                // Keep signed values and duplicate keys byte-for-byte.
                let kept = query.split(separator: "&", omittingEmptySubsequences: false).filter { field in
                    let key = String(field.prefix { $0 != "=" })
                    let name = (key.removingPercentEncoding ?? key).lowercased()
                    return !name.hasPrefix("utm_") && !["fbclid", "gclid", "msclkid"].contains(name)
                }
                parts.percentEncodedQuery = kept.isEmpty ? nil : kept.joined(separator: "&")
            }
            result = parts.string
        case .path, .name, .directory:
            result = filePreviewURLs(clip).map { url in
                if self == .name { return url.lastPathComponent }
                return (self == .directory ? url.deletingLastPathComponent() : url).path
            }.joined(separator: "\n")
        case .rgb, .hsl, .hex:
            guard let value = hexColorValue(text) else { return nil }
            let color = ClipColor(value: value)
            result = self == .hex ? color.hex : color.codes[self == .rgb ? 0 : 1]
        case .png, .jpeg, .compress, .ocr:
            guard let data = clip.items.first?.first(where: { ["public.png", "public.tiff"].contains($0.type) })?.data else { return nil }
            if self == .ocr {
                result = try recognizedText ?? LocalImageOCR.recognize(data)
            } else if self == .png {
                return Representation(type: "public.png", data: try ImageEditing.normalizedPNG(data))
            } else {
                return Representation(type: "public.jpeg", data: try ImageEditing.jpeg(data, quality: self == .compress ? 0.5 : 0.9))
            }
        }
        guard let result, !result.isEmpty else { return nil }
        return Representation(type: NSPasteboard.PasteboardType.string.rawValue, data: Data(result.utf8))
    }
}
