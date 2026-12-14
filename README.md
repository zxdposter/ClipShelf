<div align="center">

# ClipShelf

**Keep what you copy. Find it when you need it.**

[English](README.md) · [简体中文](README.zh-CN.md)

A clipboard manager for Mac, with searchable history, collections, and a card-based interface.

**No account required. No subscription.**

</div>

## Download

[**Download for Apple silicon**](https://github.com/zxdposter/ClipShelf/releases/download/v0.14.1/ClipShelf-0.14.1-macOS-arm64.dmg) · [**Download for Intel**](https://github.com/zxdposter/ClipShelf/releases/download/v0.14.1/ClipShelf-0.14.1-macOS-x86_64.dmg) · [ZIP downloads and release notes](https://github.com/zxdposter/ClipShelf/releases/tag/v0.14.1)

**0.14.1** requires **macOS 14 or later** and supports **Apple silicon and Intel** Macs with separate downloads. Homebrew automatically chooses the matching architecture. Open the DMG and drag ClipShelf into Applications. Intel cross-compilation and signature checks pass; Intel hardware testing is still pending.

This release has not been notarized by Apple. If macOS blocks opening it, review the download and allow it in **System Settings → Privacy & Security → Open Anyway**.

### If macOS blocks opening ClipShelf

After moving ClipShelf to Applications, try **System Settings → Privacy & Security → Open Anyway**. If macOS still reports that the app is damaged or cannot be opened, and you trust the download, open Terminal and run:

```sh
xattr -dr com.apple.quarantine /Applications/ClipShelf.app
```

This removes the download quarantine attribute from ClipShelf and its contents. Open ClipShelf again afterward. If you installed it elsewhere, replace the path with its actual location. Only run this for a copy you trust; it does not notarize the app.

### Install with Homebrew

```sh
brew install --cask zxdposter/tap/clipshelf
```

If Homebrew asks for explicit trust, run `brew trust --cask zxdposter/tap/clipshelf`, then repeat the installation command. If you already installed ClipShelf manually, quit it and move the existing app out of Applications before installing with Brew. Keep your clipboard history and settings in place.


![ClipShelf clipboard history with sample notes, travel ideas, and artwork](docs/images/clipboard-en.jpg)

## Your clipboard, within reach

Copy text, links, images, or files, then bring up ClipShelf to find them again. Browse clear, readable cards without leaving your current task behind.

- **Color cards and previews** — standalone six-digit HEX values appear as solid-color cards with centered HEX labels. Press Space for a larger swatch with selectable `rgb(...)`, `hsl(...)`, and `hsb(...)` code that can be selected and copied with Command-C or the context menu. Text contrast adjusts to the color; copying preserves the original value.
- **Clipboard history** — keep recent copies together instead of losing the previous one.
- **No duplicate clutter** — copying the same content brings its existing card back to the front.
- **Show Nearby Copies** — right-click a card to see what you copied before and after it across all history. Start at its latest copy, then use the top-right arrows to jump between copies of the same card. Browse with ← →, preview with Space, paste with Return, and press Esc to return to your search or collection. Repeats store only time and source, using the current card content. Pasting from the shelf adds no new entry. Each retained card keeps its latest copy while older repeats follow your retention period. Older versions only saved one timestamp per card.
- **Search and filter** — find content, saved titles, or app names; search Chinese with full pinyin or initials (for example, `zhongwen` or `zw` for 中文), and narrow results by content type.
- **Search text in images** — on-device Apple OCR recognizes Chinese and English in the background, including existing image history. Search recognized text in Chinese, full pinyin, or initials, with matching words highlighted in image cards and enlarged previews. Single image files are recognized as images, including previously misclassified history. Results are cached; recognition yields while typing, composing Chinese, or navigating cards.
- **Filter by source app** — choose one or more apps from the filter menu or inline suggestions. Removable app tokens combine with keywords and content types; when they overflow, a count badge shows the full list on hover and individual removal on click. Use ↑↓ and Return to choose a suggestion; otherwise Return focuses results, a second Return pastes, and Tab / Shift-Tab selects the next / previous card.
- **File locations** — files, folders, and image files with an original file URL show their full paths in previews, with a Show in Finder button. Long paths and multiple locations can be scrolled and selected for copying.
- **Keep the formatting** — see formatted text, images, and file thumbnails right on the cards.
- **Preview with Space** — take a closer look at text, images, or files before pasting. Select Chinese or English text directly inside an image preview and copy it with **⌘C** or the context menu; **⌘A** selects all recognized text. Link previews open the actual webpage in a scrollable, temporary WebKit session, with back/forward navigation and a manual option to open your browser. The page loads only when you open its preview; browser logins are not shared.
- **Recognize the source** — app icons and colored card footers show where each item came from.

### Color cards and previews

Copy a standalone six-digit HEX color to see a full-color card. Filter by Color to browse saved swatches; press **Space** for a larger preview. Select the HEX value or the single-line `rgb(...)`, `hsl(...)`, and `hsb(...)` code and copy with **⌘C** or the context menu.

![Color cards with light and dark swatches and the Color filter](docs/images/color-cards-en.jpg)

![Color preview with selectable HEX and single-line RGB, HSL, and HSB code](docs/images/color-preview-en.jpg)

### Chinese, full pinyin, or initials

Find Chinese content without switching input methods: `zhongwen` and `zw` both match 中文. The same matching works for recognized image text.

![Searching Chinese clipboard content with full pinyin](docs/images/search-pinyin-en.jpg)

![Searching Chinese clipboard content with pinyin initials](docs/images/search-initials-en.jpg)

### Find words inside images

OCR runs locally in the background for new and existing images. Search results highlight the matching words directly on the image; press **Space** to inspect the same highlights in a larger preview.

![On-device OCR search highlighting Chinese words in an image card](docs/images/image-search-en.jpg)

![Enlarged image preview with the matching OCR text highlighted](docs/images/image-preview-en.jpg)

### Combine source apps and search

Select multiple source apps, then add keywords or a content-type filter. App tokens collapse into a compact count when they would take too much space; hover to see the full list, or click to remove sources individually.

![Multiple source apps combined into a compact filter count](docs/images/source-filters-en.jpg)

## Save your favorites in collections

Create collections for ideas, travel plans, reusable replies, or anything worth keeping. Give each collection a name and color, then drag cards into it.

Open ClipShelf from an app, right-click a collection tab and choose **Link to** that app. The collection opens automatically next time. Multiple apps can share one collection, and each app can link to one collection. Right-click the tab with the link icon to unlink it. Other apps use your last manual selection.

Select several cards to organize them together. Drop cards onto **+ Collections** to create a collection as you go. Delete an unwanted card directly, and undo an accidental deletion with **⌘Z**.

![Multiple selected cards saved in the Ideas collection](docs/images/collections-en.jpg)

## Paste with fewer steps

- **Quick Paste:** with the shelf open, press **⌘1–9** to paste a numbered card. Hold **⌘** alone to reveal the numbers; modifier combinations keep hints hidden, including while releasing the keys. The same rule applies if you choose another modifier. By default, numbering starts at the leftmost card that is more than half visible. Turn off **Number from Visible Cards** in Keyboard Shortcuts to number from the start of the list.
- **Sequential Paste:** press **⇧⌘C** to start, then press it again to finish. Collect several items, then press **⌘V** in your destination app to paste them one at a time. Reverse the order or remove an item from the queue whenever needed.
- **Collection removal:** Delete inside a collection only removes its membership there; history and other collections keep the card. Undo restores the membership. Delete from clipboard history still removes the card everywhere.
- **Plain text:** paste without formatting when that is what you need.
- **Transform and Paste** — select a card and press **⌘K** or use its context menu. Type to filter, use ↑↓ to choose, Return to apply, or Esc to cancel. Change case, sort or deduplicate lines, format JSON, encode or decode URL and Base64 text, strip tracking parameters, get file paths, convert colors or images, or extract image text. Your paste destination setting applies and the original stays in history.
- **Multiple selections:** copy, paste, organize, or delete several cards together.

Hold the configured modifier alone to reveal numbers and card times. Numbering can follow the visible cards instead of the start of the history.

![Numbered visible cards and timestamps while holding Command](docs/images/quick-paste-en.jpg)

![Keyboard settings including numbering from visible cards and the configurable paste modifier](docs/images/settings-shortcuts-en.jpg)

Build a queue, change its order, and paste each item into your destination app. Press the sequential shortcut again to finish.

![Sequential clipboard queue containing sample text and a color](docs/images/sequential-paste-en.jpg)

## Make it yours

Choose **English** or **中文**, set your own shortcuts, and decide how long to keep your history. Pick whether a card pastes into your current app or simply returns to the clipboard.

The interface combines a frosted-glass shelf, readable cards, and source-app colors. Open and dismiss it with a shortcut whenever you need it.

![General settings showing language, appearance, and the card gradient background option](docs/images/settings-en.jpg)

In **Settings → General**, turn on **Card Gradient Background** to tint regular cards by source app. It is off by default; color swatches always keep their actual color.

## Dark mode

Open **Settings → General → Appearance** and choose **Light**, **Dark**, or **System**.
You can also click the appearance icon to the left of **…** on the shelf to cycle through **System → Light → Dark**.

- **Light:** bright panels and white cards.
- **Dark:** dark cards, panels, and settings for a dimmer workspace, with source-app colors still visible.
- **System:** follow your Mac’s current appearance, including automatic changes.

Changes take effect immediately and your choice is remembered after restarting. Formatted text stays readable in dark mode while keeping its fonts and styling.

![ClipShelf dark clipboard with sample content](docs/images/clipboard-dark-en.jpg)

## Keyboard shortcuts

| Action | Shortcut |
| --- | --- |
| Show or hide ClipShelf | **⇧⌘V** |
| Start / End Sequential Paste | **⇧⌘C** |
| Search | **⌘F**, or start typing |
| Select the next / previous card | **Tab / ⇧Tab**, or **→ / ←** |
| Toggle a card in your selection | **⌘-click** |
| Select a range | **⇧-click** |
| Select all cards in the current view | **⌘A** |
| Preview the selected card | **Space** |
| Paste the selected card | **Return** or double-click |
| Quick Paste | **⌘1–9** |
| Transform and Paste | **⌘K** |
| Copy without pasting | **⌘C** |
| Undo a card deletion | **⌘Z** |
| Create a collection | **⇧⌘N** |
| Open settings | **⌘,** |
| Close search or hide the shelf | **Esc** |

Activation shortcuts and paste modifiers can be customized in Settings. Text fields keep their usual editing shortcuts.

## Terminal commands: `fcp` and `cpx`

ClipShelf bundles two commands. Both work without launching the graphical app, leave the original files unchanged, and use English for help, success messages, and errors.

| Command | Clipboard contents | Example |
| --- | --- | --- |
| `fcp [--] FILE...` | File references; supports multiple files and folders | `fcp ./report.pdf ./assets` |
| `cpx [--] FILE` | The entire text of one file, preserving line breaks | `cpx ./notes.txt` |

### Set up the commands

After installing this version in Applications, link both commands into a directory on your `PATH` (for example, `~/.local/bin`):

```sh
mkdir -p "$HOME/.local/bin"
ln -s /Applications/ClipShelf.app/Contents/MacOS/fcp "$HOME/.local/bin/fcp"
ln -s /Applications/ClipShelf.app/Contents/MacOS/cpx "$HOME/.local/bin/cpx"
```

If `~/.local/bin` is not on your `PATH`, add `export PATH="$HOME/.local/bin:$PATH"` to `~/.zshrc` and open a new Terminal window. If either command already exists, inspect it before replacing it. If the app is installed elsewhere, adjust the source paths above. Moving or removing the app breaks these links.

### Copy files with `fcp`

```sh
fcp ./report.pdf
fcp "./design draft.png" ./assets
fcp -- -filename.txt
fcp --help
```

Paste into Finder with **⌘V**. `fcp` copies file references rather than file contents or path text. Keep the original files available until you paste. Success prints `Files copied to the clipboard.`

### Copy file text with `cpx`

```sh
cpx ./notes.txt
cpx "./meeting notes.md"
cpx -- -filename.txt
cpx --help
```

Paste into an editor or another text field with **⌘V**. `cpx` reads the full file without truncation and uses the system's text encoding detection, with no UTF-8-only check. It takes one file per invocation and rejects folders. Success prints `File text copied to the clipboard.`

Both commands check and read their inputs before changing the clipboard. Invalid paths or a text read failure leave the clipboard unchanged and return a nonzero exit code. Use `--` before paths beginning with `-`.

Both commands are included in version 0.13.0 and later. Homebrew installs their command links automatically. For a source build, replace `/Applications/ClipShelf.app` above with the path to your built app.

## Build from source

With the macOS Command Line Tools and the [release signing identity](signing/README.md) installed:

```sh
./build.sh dist
lipo -archs dist/ClipShelf.app/Contents/MacOS/ClipShelf
```

The script builds both `arm64` and `x86_64`, combines them into one Universal app, checks both architectures, and signs the result. Use `./build.sh dist arm64` or `./build.sh dist x86_64` for a single architecture. It can cross-compile the Intel slice on an Apple silicon Mac. Both architectures require macOS 14 or later. Intel hardware testing is still pending; image text selection checks system support at runtime.

## You choose what to keep

- Keep your clipboard history on your Mac, without cloud sync.
- History expires only by your chosen retention period, with no item count, individual size, or total size limit; cards in collections do not expire. Changes are saved incrementally in background SQLite transactions, and the original archive is backed up during migration.
- Large clipboard originals live in `history.plist.data` and use read-only file mappings for on-demand access. Cards use background thumbnails with a 32 MiB cache cost limit; original PNG, TIFF, and other pasteboard formats are preserved. Existing SQLite history upgrades transactionally on first open and rolls back on failure; older app versions cannot read the upgraded database. Quit the app and copy the entire `~/Library/Application Support/ClipShelf` directory when backing up or moving history, rather than copying `history.plist` alone. The first upgrade needs additional disk space, and free pages in the original database are not automatically compacted.
- Pause collection whenever you want.
- Exclude apps you do not want to save content from.
- Skip marked confidential or temporary content.
- Choose whether ClipShelf appears during screen sharing.
- Allow AI tools to use saved clips only after you approve access.

Direct pasting needs your permission in macOS settings. You can also copy a card and paste it yourself with **⌘V**.

---

*All screenshots show isolated sample content, never personal clipboard history.*

Screenshot generation is reproducible and runs offscreen without activating windows or reading the system clipboard. See [the screenshot renderer](docs/screenshots/README.md).
