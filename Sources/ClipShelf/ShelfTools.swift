import SwiftUI
import ClipboardCore

enum ShelfAccessory {
    case transform(PasteTransformMenu), nearby(CopyContext)

    func size(shelfWidth: CGFloat) -> CGSize {
        switch self {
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
        }
    }

}
